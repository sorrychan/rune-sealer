/// 게임 상태와 입력. 렌더링(GamePainter)과 위젯(GameScreen)은 이 클래스만 본다.
///
/// 시뮬레이션은 고정 타임스텝(1/60초)으로 돌리고, 렌더는 Ticker마다 한 번.
/// 규칙 판정은 전부 World에 있고, 여기서는 연출 상태와 남은 탭/끊기 수만 관리한다.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/generator.dart';
import '../core/level.dart';
import '../core/world.dart';
import '../levels/campaign.dart';
import '../levels/hand_levels.dart';
import 'particle_pool.dart';
import 'sfx.dart';

enum PlayState { play, win, fail }

/// 게임 위에 덮이는 메뉴. none이면 판을 플레이 중.
enum MenuPage { none, title, chapters }

class NodeVis {
  double flash = 0, vflash = 0, vring = 0, wob = 0, cursed = 0;
  final int glyph;
  NodeVis(this.glyph);
}

class EdgeVis {
  double cutT = 0, vpulse = 0;
  double cx = 0, cy = 0;
}

class GameController extends ChangeNotifier implements WorldFx {
  static const double step = 1 / 60;
  static const double speed = 1.1; // 정규화 거리 / 초
  static const double hintDelay = 3.0;

  final GlowAtlas atlas;
  final ParticlePool particles = ParticlePool();
  SharedPreferences? _prefs;

  GameController(this.atlas);

  // ── 레이아웃 (픽셀) ──
  double width = 0, height = 0, boardSize = 0, ox = 0, oy = 0;
  double get runeRadius => math.max(20, boardSize * 0.06);

  /// 탭 판정 반경. 보이는 룬 크기와 별개로 잡는다 (기존 1.5배 → 1.2배 키운 1.8배).
  /// 최소 24 → 판정 지름 48dp 보장. 원이 겹쳐도 nodeAt이 가장 가까운 룬 하나만 고른다.
  static const hitScale = 1.8;
  double get hitRadius => math.max(24, runeRadius * hitScale);

  /// `flutter run --dart-define=SHOW_HIT=true` 로 판정 원을 화면에 표시.
  static const showHitAreas = bool.fromEnvironment('SHOW_HIT');

  void setSize(double w, double h) {
    if (w == width && h == height) return;
    width = w;
    height = h;
    boardSize = math.min(w, h * 0.7) * 0.9;
    ox = (w - boardSize) / 2;
    oy = (h - boardSize) / 2 + h * 0.02;
  }

  /// 정규화 좌표 → 픽셀
  double px(double nx) => ox + nx * boardSize;
  double py(double ny) => oy + ny * boardSize;

  // ── 진행 ──
  int levelIdx = 0;
  List<String> seen = [];
  final Map<int, Level> _genCache = {};

  late Level level;
  late World world;
  late List<NodeVis> vis;
  late List<EdgeVis> edgeVis;
  int taps = 0, cuts = 0, maxTaps = 0, maxCuts = 0;
  PlayState state = PlayState.play;
  double stateT = 0, idleT = 0, clock = 0, time = 0;
  int chainStep = 0;
  double shakeT = 0, hudShakeTap = 0, hudShakeCut = 0, winRing = 0, failFlash = 0, levelFade = 0;
  bool _lastFailed = false;
  double _acc = 0;

  bool get isTutorial => level.isTutorial;

  // ── 타이틀 · 챕터 선택 ──
  // 첫 실행은 메뉴 없이 곧장 첫 판(콜드 오픈). '룬과 연쇄' 3판을 끝내면 타이틀이 처음 나오고,
  // 그 뒤로는 앱을 켤 때마다 타이틀에서 시작한다.
  MenuPage menu = MenuPage.none;
  bool titleSeen = false;
  int maxIdx = 0; // 도달한 가장 먼 판
  bool get menuOpen => menu != MenuPage.none;

  /// 콜드 오픈이 끝나는 자리: 첫 개념('tap') 튜토리얼 다음 판.
  static final int coldOpenEnd = campaign.indexWhere((s) => s.level.lesson != 'tap');

  bool get _coldOpenFirst => !titleSeen && levelIdx == 0 && !seen.contains('tap');

  bool chapterUnlocked(int chapterId) => chapterRange(chapterId).$1 <= maxIdx;

  /// 챕터에서 깬 판 수.
  int chapterCleared(int chapterId) {
    final (a, b) = chapterRange(chapterId);
    return (maxIdx - a).clamp(0, b - a).toInt();
  }

  void openMenu(MenuPage page) {
    menu = page;
    if (page == MenuPage.title && !titleSeen) {
      titleSeen = true;
      _prefs?.setBool('titleSeen', true);
    }
    notifyListeners();
  }

  void closeMenu() {
    menu = MenuPage.none;
    idleT = 0;
    Sfx.ui();
    notifyListeners();
  }

  /// 챕터 선택: 진행 중인 챕터면 이어서, 이미 끝낸 챕터면 처음부터.
  void enterChapter(int chapterId) {
    if (!chapterUnlocked(chapterId)) {
      Sfx.denied();
      return;
    }
    final (a, b) = chapterRange(chapterId);
    load(maxIdx >= a && maxIdx < b ? maxIdx : a);
    closeMenu();
  }

  /// 캠페인 안이면 현재 자리, 캠페인을 넘어선 데일리 구간이면 null.
  StageRef? get stage => levelIdx < campaign.length ? campaign[levelIdx] : null;
  Hint? get hint => level.hint;

  // ── 설명 카드 ──
  final List<String> cardQueue = [];
  int cardTotal = 0;
  bool _cardMarkSeen = false;
  bool get cardOpen => cardQueue.isNotEmpty;
  String? get currentCard => cardQueue.isEmpty ? null : cardQueue.first;
  int get cardIndex => cardTotal - cardQueue.length + 1;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    levelIdx = _prefs!.getInt('stage') ?? 0; // 'level'은 챕터 개편 전 21단계 기준이라 버린다
    seen = _prefs!.getStringList('seen') ?? [];
    titleSeen = _prefs!.getBool('titleSeen') ?? false;
    maxIdx = _prefs!.getInt('maxStage') ?? levelIdx;
    load(levelIdx);
    if (titleSeen) menu = MenuPage.title;
  }

  String get _dayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  Level levelAt(int i) {
    if (i < campaign.length) return campaign[i].level;
    final k = i - campaign.length;
    return _genCache.putIfAbsent(k, () {
      for (var v = 0; v < 20; v++) {
        final g = generateLevel('$_dayKey#$k/$v', k);
        if (g != null) return g;
      }
      return handLevels.last;
    });
  }

  void load(int i) {
    levelIdx = math.max(0, i);
    _prefs?.setInt('stage', levelIdx);
    if (levelIdx > maxIdx) {
      maxIdx = levelIdx;
      _prefs?.setInt('maxStage', maxIdx);
    }
    level = levelAt(levelIdx);
    world = World(level, this);
    vis = List.generate(level.nodes.length, (k) => NodeVis(k % 4));
    edgeVis = List.generate(level.edges.length, (_) => EdgeVis());
    taps = maxTaps = level.taps;
    cuts = maxCuts = level.cuts;
    state = PlayState.play;
    stateT = 0;
    // 튜토리얼에서 실패한 직후에는 길잡이를 바로 보여준다 (차감 없음)
    idleT = (isTutorial && _lastFailed) ? hintDelay - 0.4 : 0;
    // 콜드 오픈 첫 판: 설명 없이 길잡이만 바로 보여 첫 터치를 유도한다. 카드는 다음 판에서 뜬다.
    final coldFirst = _coldOpenFirst;
    if (coldFirst) idleT = hintDelay;
    _lastFailed = false;
    clock = 0;
    world.now = 0;
    chainStep = 0;
    winRing = 0;
    levelFade = 1;
    particles.clear();
    final fresh = mechanicsOf(level).where((m) => !seen.contains(m)).toList();
    if (fresh.isNotEmpty && !coldFirst) openCard(fresh, markSeen: true);
    notifyListeners();
  }

  void openCard(List<String> list, {required bool markSeen}) {
    cardQueue
      ..clear()
      ..addAll(list);
    cardTotal = list.length;
    _cardMarkSeen = markSeen;
    notifyListeners();
  }

  void closeCardStep() {
    if (cardQueue.isEmpty) return;
    final m = cardQueue.removeAt(0);
    if (_cardMarkSeen && !seen.contains(m)) {
      seen.add(m);
      _prefs?.setStringList('seen', seen);
    }
    if (cardQueue.isEmpty) idleT = 0;
    Sfx.ui();
    notifyListeners();
  }

  /// 클리어 연출이 끝난 뒤. 콜드 오픈이 끝났거나 챕터를 마쳤으면 메뉴를 거쳐 간다.
  void _afterWin() {
    final finishedChapter = stage?.phase == Phase.finale;
    final next = levelIdx + 1;
    load(next);
    if (!titleSeen && next == coldOpenEnd) {
      openMenu(MenuPage.title);
    } else if (finishedChapter) {
      openMenu(MenuPage.chapters);
    }
  }

  void showHelp() => openCard(mechanicsOf(level), markSeen: false);
  void restart() => load(levelIdx);
  void prev() => load(levelIdx - 1);
  void next() => load(levelIdx + 1);

  // ── 입력 ──
  int nodeAt(double x, double y) {
    var best = -1;
    var bd = hitRadius;
    for (var i = 0; i < level.nodes.length; i++) {
      final n = level.nodes[i];
      final dx = px(n.x) - x, dy = py(n.y) - y;
      final dd = math.sqrt(dx * dx + dy * dy);
      if (dd < bd) {
        bd = dd;
        best = i;
      }
    }
    return best;
  }

  /// 탭 (드래그 없이 손을 뗐을 때)
  void tapAt(double x, double y) {
    if (cardOpen || menuOpen || state != PlayState.play) return;
    final i = nodeAt(x, y);
    if (i < 0) return;
    final t = level.nodes[i].type;
    idleT = 0;
    if (t == RuneType.deflect) {
      vis[i].wob = 1;
    } else if (t == RuneType.seal && world.broken[i]) {
      // 이미 깨진 룬
    } else if (t == RuneType.seal && taps <= 0) {
      hudShakeTap = 0.4;
      vis[i].wob = 1;
      Sfx.denied();
    } else {
      if (t == RuneType.seal) {
        taps--;
        chainStep = 0;
      }
      world.now = clock;
      world.tap(i);
    }
  }

  /// 드래그 중 이전 점 → 현재 점 선분으로 선 끊기 시도
  void slash(double x0, double y0, double x1, double y1) {
    if (menuOpen || cardOpen || state != PlayState.play) return;
    for (var k = 0; k < level.edges.length; k++) {
      if (world.cut[k]) continue;
      final ed = level.edges[k];
      final ax = px(level.nodes[ed.a].x), ay = py(level.nodes[ed.a].y);
      final bx = px(level.nodes[ed.b].x), by = py(level.nodes[ed.b].y);
      final t = segCross(ax, ay, bx, by, x0, y0, x1, y1);
      if (t == null) continue;
      if (cuts <= 0) {
        if (hudShakeCut <= 0) {
          hudShakeCut = 0.4;
          Sfx.denied();
        }
        continue;
      }
      world.cutEdge(k);
      cuts--;
      idleT = 0;
      final ev = edgeVis[k];
      ev.cutT = 1;
      ev.cx = ax + (bx - ax) * t;
      ev.cy = ay + (by - ay) * t;
      particles.emit(ev.cx, ev.cy, 8, GlowColor.cyan, boardSize * 0.12, runeRadius * 0.24, 0.45);
      Sfx.cut();
    }
  }

  // ── 연출 훅 (World → 화면) ──
  @override
  void onBreak(int i) {
    final n = level.nodes[i];
    vis[i].flash = 1;
    particles.emit(px(n.x), py(n.y), 20, GlowColor.gold, boardSize * 0.32, runeRadius * 0.32, 0.7);
    Sfx.chain(chainStep);
    chainStep++;
  }

  @override
  void onRing(int i) {
    final n = level.nodes[i];
    vis[i].flash = 0.7;
    vis[i].wob = 1;
    particles.emit(px(n.x), py(n.y), 8, GlowColor.gold, boardSize * 0.2, runeRadius * 0.26, 0.45);
    Sfx.ring();
  }

  @override
  void onReseal(int i) {
    final n = level.nodes[i];
    vis[i].vflash = 1;
    vis[i].wob = 1;
    vis[i].vring = 1;
    particles.emit(px(n.x), py(n.y), 10, GlowColor.violet, boardSize * 0.18, runeRadius * 0.28, 0.5);
    Sfx.reseal();
  }

  @override
  void onAbsorb(int i) {
    final n = level.nodes[i];
    vis[i].flash = 1;
    particles.emit(px(n.x), py(n.y), 10, GlowColor.red, boardSize * 0.14, runeRadius * 0.28, 0.5);
    Sfx.absorb();
  }

  @override
  void onDeflect(int i) {
    final n = level.nodes[i];
    vis[i].flash = 1;
    for (final k in world.inc[i]) {
      if (!world.cut[k]) edgeVis[k].vpulse = 1;
    }
    particles.emit(px(n.x), py(n.y), 12, GlowColor.violet, boardSize * 0.2, runeRadius * 0.28, 0.5);
    Sfx.deflect();
  }

  @override
  void onFail(int i) {
    if (state != PlayState.play) return;
    state = PlayState.fail;
    stateT = 0;
    failFlash = 1;
    shakeT = 0.3;
    _lastFailed = true;
    if (i >= 0) {
      vis[i].cursed = 1;
      final n = level.nodes[i];
      particles.emit(px(n.x), py(n.y), 26, GlowColor.red, boardSize * 0.35, runeRadius * 0.36, 0.8);
    }
    Sfx.fail();
  }

  void _win() {
    state = PlayState.win;
    stateT = 0;
    winRing = 0.001;
    particles.emit(width / 2, oy + boardSize / 2, 30, GlowColor.gold, boardSize * 0.5, runeRadius * 0.35, 1.0);
    Sfx.win();
  }

  // ── 업데이트 ──
  /// Ticker에서 프레임 경과 시간을 넘긴다.
  void advance(double elapsed) {
    _acc += math.min(0.1, elapsed);
    while (_acc >= step) {
      _update(step);
      _acc -= step;
    }
    notifyListeners();
  }

  void _update(double dt) {
    time += dt;
    levelFade = math.max(0, levelFade - dt * 2.5);
    shakeT = math.max(0, shakeT - dt);
    hudShakeTap = math.max(0, hudShakeTap - dt);
    hudShakeCut = math.max(0, hudShakeCut - dt);
    failFlash = math.max(0, failFlash - dt * 2);
    for (final v in vis) {
      v.flash = math.max(0, v.flash - dt * 2.5);
      v.vflash = math.max(0, v.vflash - dt * 2);
      v.wob = math.max(0, v.wob - dt * 3);
      v.cursed = math.max(0, v.cursed - dt);
      v.vring = math.max(0, v.vring - dt * 1.4);
    }
    for (final ev in edgeVis) {
      ev.cutT = math.max(0, ev.cutT - dt * 1.6);
      ev.vpulse = math.max(0, ev.vpulse - dt * 1.2);
    }
    if (cardOpen || menuOpen) {
      particles.update(dt);
      return;
    }
    idleT += dt;

    if (state == PlayState.play) {
      clock += dt * speed;
      world.step(clock);
      // 이동 중인 힘의 옅은 꼬리 (2프레임에 1개)
      if ((time * 60).floor().isEven) {
        for (final q in world.queue) {
          final k = math.min(1.0, (clock - q.start) / world.len[q.edge]);
          final na = level.nodes[q.from], nb = level.nodes[q.to];
          final x = px(na.x + (nb.x - na.x) * k), y = py(na.y + (nb.y - na.y) * k);
          particles.emit(x, y, 1, q.curse ? GlowColor.violet : GlowColor.gold, 8, runeRadius * 0.2, 0.3);
        }
      }
    }
    if (state == PlayState.play) {
      if (world.solved) {
        _win();
      } else if (taps == 0 && world.queue.isEmpty) {
        stateT += dt;
        if (stateT > 0.8) onFail(-1);
      } else {
        stateT = 0;
      }
    } else {
      stateT += dt;
      if (state == PlayState.win) {
        winRing += dt;
        if (stateT > 1.7) _afterWin();
      } else if (state == PlayState.fail && stateT > 1.0) {
        load(levelIdx);
      }
    }
    particles.update(dt);
  }
}
