/// 게임 상태와 입력. 렌더링(GamePainter)과 위젯(GameScreen)은 이 클래스만 본다.
///
/// 시뮬레이션은 고정 타임스텝(1/60초)으로 돌리고, 렌더는 Ticker마다 한 번.
/// 규칙 판정은 전부 World에 있고, 여기서는 연출 상태와 남은 탭/끊기 수만 관리한다.
library;

import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import '../app/progress_store.dart';
import '../core/v1/hint.dart';
import '../core/v1/generator.dart';
import '../core/v1/level.dart';
import '../core/v1/world.dart';
import '../levels/campaign.dart';
import '../levels/hand_levels.dart';
import 'particle_pool.dart';
import 'sfx.dart';

enum PlayState { play, win, fail }

class NodeVis {
  double flash = 0, vflash = 0, vring = 0, wob = 0, cursed = 0;
  final int glyph;
  NodeVis(this.glyph);
}

class EdgeVis {
  double cutT = 0, vpulse = 0, purT = 0;
  double cx = 0, cy = 0;
}

class GameController extends ChangeNotifier implements WorldFx {
  static const double step = 1 / 60;
  static const double speed = 1.1; // 정규화 거리 / 초
  static const double hintDelay = 3.0;

  final GlowAtlas atlas;
  final ParticlePool particles = ParticlePool();
  final ProgressStore store;

  GameController(this.atlas, this.store);

  // ── 화면 전환 요청 (GameScreen이 채운다) ──
  /// 콜드 오픈(첫 실행의 '룬과 연쇄' 3판)이 끝났다 → 타이틀로.
  VoidCallback? onColdOpenEnd;

  /// 본편의 마지막 판 또는 심화 해독 한 판을 풀었다 → 그 유물의 회로(스테이지 선택)로.
  void Function(int chapterId)? onChapterEnd;

  /// 시도를 다 써서 판이 닫혔다 → 회로로 돌아가며 안내.
  VoidCallback? onStageLocked;

  /// 뒷면(침식)이 처음 열렸다. 이어 가던 판을 끊고 유물 선택 화면에서 열리는 모습을 보여 준다.
  VoidCallback? onErodeReveal;

  /// 이 판의 남은 시도 (무제한이면 -1)와 최대 시도.
  int attemptsLeft = -1, attemptsMax = 0;

  /// 남은 시도 눈금을 보여 주는 남은 시간(초). 실패 직후와 (시도를 이미 쓴 판에) 들어올 때만 잠깐 보인다.
  double attemptShowT = 0;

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
  final Map<int, Level> _genCache = {};

  late Level level;
  late World world;
  late List<NodeVis> vis;
  late List<EdgeVis> edgeVis;
  int taps = 0, cuts = 0, shells = 0, maxTaps = 0, maxCuts = 0, maxShells = 0;
  PlayState state = PlayState.play;
  double stateT = 0, idleT = 0, clock = 0, time = 0;
  int chainStep = 0;
  double shakeT = 0, hudShakeTap = 0, hudShakeCut = 0, hudShakeShell = 0, winRing = 0, failFlash = 0, levelFade = 0;
  bool _lastFailed = false;
  double _acc = 0;

  /// 끌고 있는 보호막 껍데기의 화면 위치. null이면 끌고 있지 않다.
  Offset? shellDrag;

  /// 끌고 있는 정화 룬. -1이면 끌고 있지 않다.
  int orbDrag = -1;

  /// 구슬이 붙은 칸. 0은 출발점(놓으면 취소), j는 경로의 j-1번째 룬(놓으면 거기서 터진다).
  int orbSlot = 0;

  /// 그려지는 구슬 위치(칸 단위). [orbSlot]을 경로를 따라 부드럽게 따라간다.
  double orbShown = 0;

  /// 이 판에 들어온 뒤 3단계 힌트(정확한 한 수)를 보지 않았는가. 다시 하기·실패로는 지워지지 않는다.
  bool _noExactHint = true;

  /// 최소 탭 수. 게임에서 주는 탭은 여기에 [tapSlack]을 더한 [maxTaps]이고, 이만큼으로 풀면 완벽이다.
  int parTaps = 0;

  /// 방금 푼 판이 완벽 해독인가 (클리어 연출과 기록에 쓴다).
  bool winPerfect = false;

  // ── 힌트 ──
  // 도입(튜토리얼) 판은 잠시 가만히 있으면 길잡이가 저절로 뜬다. 그 밖의 판은 힌트 버튼을 눌러야 하고,
  // 누를 때마다 한 단계씩 구체적이 된다: 1 행동의 종류 → 2 정답이 속한 대칭 자리들 → 3 정확한 한 수.
  static const int maxHintLevel = 3;
  int hintLevel = 0;
  Move? hintMove;
  bool hintBusy = false;

  /// 힌트 결과 안내 (더 풀 수 없음 / 계산 못 함). null이면 안내 없음.
  HintStatus? hintNotice;
  double _hintNoticeT = 0;
  int _hintToken = 0;
  final List<int> _doneTaps = [], _doneShells = [], _doneLaunches = [];

  /// 고리 한 겹이 깨진 적 있는 룬. 이 룬이 깨지면 마지막 겹이다(굴절이 씌운 고리 포함).
  final Set<int> _ringHit = {};

  /// 힘이 아직 이동 중이면 힌트를 계산할 수 없다 (결과가 정해지지 않았다).
  bool get canHint => !isTutorial && state == PlayState.play && !cardOpen && !hintBusy && world.queue.isEmpty;

  /// 첫 실행의 콜드 오픈 중인가.
  bool coldOpen = false;

  /// 화면 전환을 요청한 뒤. 화면이 닫히는 동안 같은 요청이 반복되지 않게 시뮬레이션을 멈춘다.
  bool _exited = false;

  bool get isTutorial => level.isTutorial;

  /// 콜드 오픈이 끝나는 자리: 첫 개념('tap') 튜토리얼 다음 판.
  static final int coldOpenEnd = campaign.indexWhere((s) => s.level.lesson != 'tap');

  bool get _coldOpenFirst => coldOpen && levelIdx == 0 && !store.hasSeen('tap');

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

  /// 화면에서 판에 들어올 때 부른다.
  void start(int i, {bool coldOpen = false}) {
    this.coldOpen = coldOpen;
    _exited = false;
    _noExactHint = true;
    _lastFailed = false;
    load(i);
  }

  /// 데일리(캠페인 뒤 끝없는 생성 판)의 첫 자리.
  static int get dailyStart => campaign.length;

  void load(int i) {
    levelIdx = math.max(0, i);
    store.setLastStage(levelIdx);
    level = levelAt(levelIdx);
    world = World(level, this);
    Sfx.setTheme(relic: stage?.chapter.id ?? 0, erode: stage?.face == Face.erode);
    vis = List.generate(level.nodes.length, (k) => NodeVis(k % 4));
    edgeVis = List.generate(level.edges.length, (_) => EdgeVis());
    parTaps = level.taps;
    taps = maxTaps = parTaps + tapSlack(stage?.phase);
    cuts = maxCuts = level.cuts;
    shells = maxShells = level.shells;
    final st0 = stage;
    attemptsMax = st0 == null ? 0 : ProgressStore.attemptsMax(st0);
    attemptsLeft = st0 == null ? -1 : store.attemptsLeft(st0);
    attemptShowT = attemptsMax > 0 && attemptsLeft < attemptsMax ? 2.5 : 0;
    shellDrag = null;
    orbDrag = -1;
    _clearHint();
    _doneTaps.clear();
    _doneShells.clear();
    _doneLaunches.clear();
    _ringHit.clear();
    hintNotice = null;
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
    final fresh = mechanicsOf(level).where((m) => !store.hasSeen(m)).toList();
    // 첫 뒷면 판: VII에서 배운 붉은 선·정화 룬 규칙을 한 번 다시 보여 준다 (같은 문양에 이 규칙이 섞였다는 신호).
    if (stage?.face == Face.erode && !store.hasSeen(ProgressStore.seenErodeFirst)) {
      store.markSeen(ProgressStore.seenErodeFirst);
      if (!fresh.contains('purify')) fresh.add('purify');
    }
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
    if (_cardMarkSeen) store.markSeen(m);
    if (cardQueue.isEmpty) idleT = 0;
    Sfx.play(SfxEvent.ui);
    notifyListeners();
  }

  /// 클리어 연출이 끝난 뒤: 기록하고 다음 판 또는 다른 화면으로.
  void _afterWin() {
    final st = stage;
    _noExactHint = true; // 다음 판은 새로 시작한다
    if (st == null) {
      load(levelIdx + 1); // 데일리: 계속 이어진다
      return;
    }
    store.markCleared(st, perfect: winPerfect);
    if (store.erodeRevealPending.isNotEmpty) {
      final cb = onErodeReveal;
      if (cb != null) {
        _exited = true;
        cb();
        return;
      }
    }
    final next = levelIdx + 1;
    if (coldOpen && next == coldOpenEnd) {
      coldOpen = false;
      store.markTitleSeen();
      final cb = onColdOpenEnd;
      if (cb != null) {
        _exited = true;
        cb();
        return;
      }
    }
    // 심화 해독은 곁가지라 한 판 풀 때마다 회로로 돌아간다. 본편은 끝까지 이어 가다가 마지막 판에서 돌아간다.
    final mainContinues =
        st.phase.isMain && next < campaign.length && campaign[next].chapter.id == st.chapter.id && campaign[next].face == st.face && campaign[next].phase.isMain;
    if (!mainContinues) {
      final cb = onChapterEnd;
      if (cb != null) {
        _exited = true;
        cb(st.chapter.id);
        return;
      }
    }
    load(next);
  }

  void showHelp() => openCard(mechanicsOf(level), markSeen: false);

  void restart() {
    load(levelIdx);
  }

  /// 개발용: 해금과 무관하게 앞뒤 판으로.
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
    if (cardOpen || state != PlayState.play) return;
    final i = nodeAt(x, y);
    if (i < 0) return;
    final t = world.typeOf(i); // 정화된 저주는 봉인 룬
    idleT = 0;
    if (t == RuneType.purifier || t == RuneType.deflect || t == RuneType.warden) {
      // 정화 룬은 끌어서 쓴다 (beginOrbDrag)
      vis[i].wob = 1;
    } else if (t == RuneType.seal && world.broken[i]) {
      // 이미 깨진 룬
    } else if (t == RuneType.seal && taps <= 0) {
      hudShakeTap = 0.4;
      vis[i].wob = 1;
      Sfx.play(SfxEvent.denied);
    } else {
      if (t == RuneType.seal) {
        taps--;
        chainStep = 0;
      }
      world.now = clock;
      if (world.tap(i) && t == RuneType.seal) _doneTaps.add(i);
      _clearHint();
    }
  }

  /// 드래그 중 이전 점 → 현재 점 선분으로 선 끊기 시도
  void slash(double x0, double y0, double x1, double y1) {
    if (cardOpen || state != PlayState.play) return;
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
          Sfx.play(SfxEvent.denied);
        }
        continue;
      }
      if (!world.cutEdge(k)) {
        // 붉은 선은 끊을 수 없다
        if (hudShakeCut <= 0) {
          edgeVis[k].purT = 0.6;
          Sfx.play(SfxEvent.denied);
          hudShakeCut = 0.4;
        }
        continue;
      }
      cuts--;
      _clearHint();
      idleT = 0;
      final ev = edgeVis[k];
      ev.cutT = 1;
      ev.cx = ax + (bx - ax) * t;
      ev.cy = ay + (by - ay) * t;
      particles.emit(ev.cx, ev.cy, 8, GlowColor.cyan, boardSize * 0.12, runeRadius * 0.24, 0.45);
      Sfx.play(SfxEvent.cut);
    }
  }

  // ── 정화 룬 구슬 끌기 ──
  /// 포인터가 아직 쓰지 않은 정화 룬 위에서 내려왔으면 true (이 제스처는 선 끊기가 아니다).
  /// 힘이 흐르는 동안에는 보낼 수 없다. 솔버처럼 정화는 힘이 멎은 상태에서만 일어난다.
  bool beginOrbDrag(double x, double y) {
    if (cardOpen || state != PlayState.play) return false;
    final i = nodeAt(x, y);
    if (i < 0 || !level.nodes[i].isPurifier || world.spent[i]) return false;
    idleT = 0;
    if (world.queue.isNotEmpty) {
      vis[i].wob = 1;
      Sfx.play(SfxEvent.denied);
    } else {
      orbDrag = i;
      orbSlot = 0;
      orbShown = 0;
    }
    return true;
  }

  /// 구슬 경로의 칸들: 출발점(정화 룬) 다음에 경로의 룬들.
  List<Offset> orbStops(int p) => [
        Offset(px(level.nodes[p].x), py(level.nodes[p].y)),
        for (final q in level.nodes[p].path) Offset(px(level.nodes[q].x), py(level.nodes[q].y)),
      ];

  /// 구슬을 손가락에서 가장 가까운 경로 위 칸에 붙인다.
  void moveOrbDrag(double x, double y) {
    if (orbDrag < 0) return;
    final stops = orbStops(orbDrag);
    final f = Offset(x, y);
    var bd = double.infinity;
    var slot = orbSlot;
    for (var j = 0; j + 1 < stops.length; j++) {
      final a = stops[j], ab = stops[j + 1] - a;
      final t = (((f - a).dx * ab.dx + (f - a).dy * ab.dy) / ab.distanceSquared).clamp(0.0, 1.0);
      final d = (a + ab * t - f).distance;
      if (d < bd) {
        bd = d;
        slot = t < 0.5 ? j : j + 1;
      }
    }
    if (slot != orbSlot) {
      orbSlot = slot;
      Sfx.play(SfxEvent.purifierWalk);
    }
  }

  /// 놓은 칸에서 바로 터진다. 출발점이면 취소.
  void endOrbDrag(double x, double y) {
    if (orbDrag < 0) return;
    moveOrbDrag(x, y);
    final p = orbDrag;
    orbDrag = -1;
    if (cardOpen || state != PlayState.play || orbSlot == 0) return;
    if (world.purifyAt(p, orbSlot - 1)) {
      _clearHint();
      idleT = 0;
    }
  }

  void cancelOrbDrag() => orbDrag = -1;

  /// 그려지는 구슬의 화면 위치. 끌고 있지 않으면 null.
  Offset? get orbPos {
    if (orbDrag < 0) return null;
    final stops = orbStops(orbDrag);
    final j = math.min(stops.length - 2, orbShown.floor());
    return Offset.lerp(stops[j], stops[j + 1], orbShown - j);
  }

  // ── 보호막 껍데기 끌기 ──
  /// 포인터가 수호 룬 위에서 내려왔으면 true (이 제스처는 선 끊기가 아니다).
  bool beginShellDrag(double x, double y) {
    if (cardOpen || state != PlayState.play) return false;
    final i = nodeAt(x, y);
    if (i < 0 || !level.nodes[i].isWarden) return false;
    idleT = 0;
    if (shells <= 0) {
      hudShakeShell = 0.4;
      vis[i].wob = 1;
      Sfx.play(SfxEvent.denied);
    } else {
      shellDrag = Offset(x, y);
      Sfx.play(SfxEvent.shellPick);
    }
    return true;
  }

  void moveShellDrag(double x, double y) {
    if (shellDrag != null) shellDrag = Offset(x, y);
  }

  void endShellDrag(double x, double y) {
    if (shellDrag == null) return;
    shellDrag = null;
    if (cardOpen || state != PlayState.play) return;
    final i = nodeAt(x, y);
    if (i < 0 || level.nodes[i].isWarden) return;
    if (!world.addShell(i)) {
      vis[i].wob = 1;
      Sfx.play(SfxEvent.denied);
      return;
    }
    shells--;
    _doneShells.add(i);
    _clearHint();
    idleT = 0;
    vis[i].flash = 0.8;
    final n = level.nodes[i];
    particles.emit(px(n.x), py(n.y), 10, GlowColor.silver, boardSize * 0.16, runeRadius * 0.26, 0.5);
    Sfx.play(SfxEvent.shellPlace);
  }

  void cancelShellDrag() => shellDrag = null;

  void _clearHint() {
    hintLevel = 0;
    hintMove = null;
    _hintToken++; // 계산 중이던 힌트는 버린다
    hintBusy = false;
  }

  /// 힌트 버튼. 처음 누르면 다음 한 수를 구하고(1단계 표시), 다시 누를 때마다 더 구체적으로 보여준다.
  Future<void> requestHint() async {
    if (!canHint) return;
    if (hintMove != null) {
      if (hintLevel < maxHintLevel) hintLevel++;
      if (hintLevel >= maxHintLevel) _noExactHint = false; // 정확한 한 수를 본 판은 완벽이 아니다
      idleT = 0;
      Sfx.play(SfxEvent.hint);
      notifyListeners();
      return;
    }
    final q = HintQuery(world: world, taps: taps, cuts: cuts, shells: shells, doneTaps: List.of(_doneTaps), doneShells: List.of(_doneShells), doneLaunches: List.of(_doneLaunches));
    final token = ++_hintToken;
    // 저장된 풀이를 그대로 따라갈 수 있으면 즉시 끝난다. 아니면 다시 풀어야 하므로 격리에서 돌린다.
    var r = followPlan(q);
    HintResult result;
    if (r != null) {
      result = HintResult(HintStatus.move, r, true);
    } else {
      hintBusy = true;
      notifyListeners();
      try {
        result = await compute(findHint, q);
      } catch (_) {
        result = const HintResult(HintStatus.unknown);
      }
      if (token != _hintToken) return; // 그 사이 판이 바뀌었거나 수를 뒀다
      hintBusy = false;
    }
    final st = stage;
    if (st != null) store.addHintUse(st.key);
    if (result.status == HintStatus.move) {
      hintMove = result.move;
      hintLevel = 1;
      Sfx.play(SfxEvent.hint);
    } else {
      hintNotice = result.status;
      _hintNoticeT = 4;
      Sfx.play(SfxEvent.denied);
    }
    idleT = 0;
    notifyListeners();
  }

  /// 화면에 그릴 길잡이. 도입 판은 가만히 있으면 저절로(정확한 한 수), 그 밖은 요청한 힌트의 단계대로.
  ({int level, Move move})? get hintView {
    if (state != PlayState.play || shellDrag != null) return null;
    if (isTutorial) {
      if (idleT < hintDelay) return null;
      final h = level.hint;
      if (h == null) return null;
      if (h.launch != null && !world.spent[h.launch!] && world.walkTarget[h.launch!] < 0) {
        final planned = level.plan?.launches ?? const [];
        var at = level.nodes[h.launch!].path.length - 1;
        for (var j = 0; j + 1 < planned.length; j += 2) {
          if (planned[j] == h.launch) at = planned[j + 1];
        }
        return (level: maxHintLevel, move: Move(MoveKind.launch, h.launch!, at));
      }
      if (h.shell != null && shells > 0) return (level: maxHintLevel, move: Move(MoveKind.shell, h.shell!));
      if (h.cut != null && cuts > 0 && !world.cut[h.cut!]) return (level: maxHintLevel, move: Move(MoveKind.cut, h.cut!));
      if (h.tap != null && taps > 0 && !world.broken[h.tap!]) return (level: maxHintLevel, move: Move(MoveKind.tap, h.tap!));
      return null;
    }
    final m = hintMove;
    return m == null || hintLevel == 0 ? null : (level: hintLevel, move: m);
  }

  /// 2단계 힌트가 가리키는 자리들: 정답과 대칭으로 겹치는 룬(또는 선) 가운데 지금 둘 수 있는 것.
  /// 대칭 정보가 없는 판(도입·데일리)은 정답과 그 이웃으로 대신한다.
  List<int> hintGroup(Move m) {
    final baked = stage?.baked;
    if (m.kind == MoveKind.cut) {
      final orb = baked?.edgeOrbit;
      final out = <int>[];
      for (var k = 0; k < level.edges.length; k++) {
        if (world.cut[k]) continue;
        final same = orb != null ? orb[k] == orb[m.index] : (level.edges[k].touches(level.edges[m.index].a) || level.edges[k].touches(level.edges[m.index].b));
        if (same) out.add(k);
      }
      return out;
    }
    final orb = baked?.nodeOrbit;
    final out = <int>[];
    for (var i = 0; i < level.nodes.length; i++) {
      final n = level.nodes[i];
      if (m.kind == MoveKind.launch) {
        if (!n.isPurifier || world.spent[i]) continue;
      } else {
        if (n.isInert) continue;
        if (m.kind == MoveKind.tap && (!world.isSealAt(i) || world.broken[i])) continue;
      }
      final same = orb != null ? orb[i] == orb[m.index] : (i == m.index || level.edges.any((ed) => ed.touches(i) && ed.touches(m.index)));
      if (same) out.add(i);
    }
    return out;
  }

  // ── 연출 훅 (World → 화면) ──
  @override
  void onPurify(int p, int at, List<int> edges, List<int> nodes) {
    final path = level.nodes[p].path;
    final i = path.indexOf(at);
    _doneLaunches.addAll([p, i < 0 ? path.length - 1 : i]);
    final n = level.nodes[at];
    vis[at].flash = 1;
    particles.emit(px(n.x), py(n.y), 22, GlowColor.mint, boardSize * 0.3, runeRadius * 0.34, 0.7);
    for (final k in edges) {
      edgeVis[k].purT = 1;
    }
    for (final i in nodes) {
      vis[i].flash = 1;
      vis[i].wob = 1;
      final o = level.nodes[i];
      particles.emit(px(o.x), py(o.y), 8, GlowColor.mint, boardSize * 0.14, runeRadius * 0.26, 0.5);
    }
    Sfx.play(SfxEvent.purifierBurst);
    if (edges.isNotEmpty || nodes.isNotEmpty) Sfx.play(SfxEvent.purified, haptic: false);
  }

  @override
  void onShellAbsorb(int i) {
    final n = level.nodes[i];
    vis[i].flash = 1;
    vis[i].wob = 1;
    particles.emit(px(n.x), py(n.y), 12, GlowColor.silver, boardSize * 0.18, runeRadius * 0.28, 0.5);
    Sfx.play(SfxEvent.shellAbsorb);
  }

  @override
  void onBreak(int i) {
    final n = level.nodes[i];
    vis[i].flash = 1;
    particles.emit(px(n.x), py(n.y), 20, GlowColor.gold, boardSize * 0.32, runeRadius * 0.32, 0.7);
    Sfx.chainBreak(chainStep, ringed: _ringHit.remove(i));
    chainStep++;
  }

  @override
  void onRing(int i) {
    final n = level.nodes[i];
    vis[i].flash = 0.7;
    vis[i].wob = 1;
    particles.emit(px(n.x), py(n.y), 8, GlowColor.gold, boardSize * 0.2, runeRadius * 0.26, 0.45);
    _ringHit.add(i);
    Sfx.play(SfxEvent.ringCrack);
  }

  @override
  void onReseal(int i) {
    final n = level.nodes[i];
    vis[i].vflash = 1;
    vis[i].wob = 1;
    vis[i].vring = 1;
    particles.emit(px(n.x), py(n.y), 10, GlowColor.violet, boardSize * 0.18, runeRadius * 0.28, 0.5);
    Sfx.play(SfxEvent.reseal);
  }

  @override
  void onAbsorb(int i) {
    final n = level.nodes[i];
    vis[i].flash = 1;
    particles.emit(px(n.x), py(n.y), 10, GlowColor.red, boardSize * 0.14, runeRadius * 0.28, 0.5);
    Sfx.play(SfxEvent.shieldAbsorb);
  }

  @override
  void onDeflect(int i) {
    final n = level.nodes[i];
    vis[i].flash = 1;
    for (final k in world.inc[i]) {
      if (!world.cut[k]) edgeVis[k].vpulse = 1;
    }
    particles.emit(px(n.x), py(n.y), 12, GlowColor.violet, boardSize * 0.2, runeRadius * 0.28, 0.5);
    Sfx.play(SfxEvent.deflect);
  }

  @override
  void onFail(int i) {
    if (state != PlayState.play) return;
    state = PlayState.fail;
    stateT = 0;
    failFlash = 1;
    shakeT = 0.3;
    _lastFailed = true;
    shellDrag = null;
    orbDrag = -1;
    // 시도 소모. 도입 판은 무제한, 데일리는 아직 기록하지 않는다.
    final st = stage;
    if (st != null && attemptsMax > 0) {
      store.recordFail(st);
      attemptsLeft = store.attemptsLeft(st);
      attemptShowT = 3.0;
    }
    if (i >= 0) {
      vis[i].cursed = 1;
      final n = level.nodes[i];
      particles.emit(px(n.x), py(n.y), 26, GlowColor.red, boardSize * 0.35, runeRadius * 0.36, 0.8);
    }
    Sfx.play(SfxEvent.fail);
  }

  void _win() {
    winPerfect = _noExactHint && maxTaps - taps <= parTaps;
    state = PlayState.win;
    stateT = 0;
    winRing = 0.001;
    particles.emit(width / 2, oy + boardSize / 2, 30, GlowColor.gold, boardSize * 0.5, runeRadius * 0.35, 1.0);
    Sfx.play(SfxEvent.clear);
    if (winPerfect) Sfx.play(SfxEvent.perfect);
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
    if (_exited) return;
    levelFade = math.max(0, levelFade - dt * 2.5);
    shakeT = math.max(0, shakeT - dt);
    hudShakeTap = math.max(0, hudShakeTap - dt);
    hudShakeCut = math.max(0, hudShakeCut - dt);
    hudShakeShell = math.max(0, hudShakeShell - dt);
    if (_hintNoticeT > 0) {
      _hintNoticeT -= dt;
      if (_hintNoticeT <= 0) hintNotice = null;
    }
    failFlash = math.max(0, failFlash - dt * 2);
    attemptShowT = math.max(0, attemptShowT - dt);
    for (final v in vis) {
      v.flash = math.max(0, v.flash - dt * 2.5);
      v.vflash = math.max(0, v.vflash - dt * 2);
      v.wob = math.max(0, v.wob - dt * 3);
      v.cursed = math.max(0, v.cursed - dt);
      v.vring = math.max(0, v.vring - dt * 1.4);
    }
    // 구슬은 붙은 칸을 경로를 따라 70ms 남짓에 따라잡는다
    if (orbDrag >= 0) orbShown += (orbSlot - orbShown) * (1 - math.exp(-dt / 0.025));
    for (final ev in edgeVis) {
      ev.purT = math.max(0, ev.purT - dt * 1.2);
      ev.cutT = math.max(0, ev.cutT - dt * 1.6);
      ev.vpulse = math.max(0, ev.vpulse - dt * 1.2);
    }
    if (cardOpen) {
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
          final k = math.min(1.0, (clock - q.start) / q.duration);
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
        if (attemptsMax > 0 && attemptsLeft <= 0) {
          // 시도를 다 썼다: 판이 잠시 닫히고 회로로 돌아간다
          final cb = onStageLocked;
          if (cb != null) {
            _exited = true;
            cb();
            return;
          }
        }
        load(levelIdx);
      }
    }
    particles.update(dt);
  }
}
