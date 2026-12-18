/// 게임 상태와 입력 (V2: 끌어서 준비하고, 길게 눌러 해방한다). 렌더링(GamePainter)과 위젯(GameScreen)은 이 클래스만 본다.
///
/// 한 판은 준비 → 해방 → 판정. 준비 동작(끊기·잇기·껍데기·정화 구슬)은 예산 안에서 두고, 모두 해방 전에 되돌릴 수 있다.
/// 기원 룬을 [GameController.holdSeconds] 동안 누르고 있으면 해방된다. 실패하면 준비해 둔 상태로 돌아가 다시 해방할 수 있다
/// (시도 = 해방 횟수). 시뮬레이션은 고정 타임스텝(1/60초), 렌더는 Ticker마다 한 번. 규칙 판정은 전부 World(core/v2)에 있다.
library;

import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import '../app/progress_store.dart';
import '../core/v2/grade.dart';
import '../core/v2/hint.dart';
import '../core/v2/level.dart';
import '../core/v2/world.dart';
import '../levels/campaign.dart';
import '../levels/daily.dart';
import '../levels/mechanics.dart';
import 'particle_pool.dart';
import 'rune_look.dart' show Look;
import 'sfx.dart';

enum PlayState { play, win, fail }

class NodeVis {
  double flash = 0, vflash = 0, vring = 0, wob = 0, cursed = 0, press = 0, core = 0;

  /// 봉인 룬이 깨진 순간 1 → 0 ([Look.sealFlashSec]), 통로가 전달한 순간 1 → 0 ([Look.conduitLitSec]).
  double lit = 0, relay = 0;
  final int glyph;
  NodeVis(this.glyph);

  void clear() => flash = vflash = vring = wob = cursed = press = core = lit = relay = 0;
}

class LineVis {
  double cutT = 0, vpulse = 0, purT = 0, linkT = 0, failT = 0;
  double cx = 0, cy = 0;

  void clear() => cutT = vpulse = purT = linkT = failT = 0;
}

class GameController extends ChangeNotifier implements WorldFx {
  static const double step = 1 / 60;
  static const double speed = 1.1; // 정규화 거리 / 초
  static const double hintDelay = 3.0;

  /// 기원 룬을 이만큼 누르고 있으면 해방된다.
  static const double holdSeconds = 0.5;

  final GlowAtlas atlas;
  final ParticlePool particles = ParticlePool();
  final ProgressStore store;

  GameController(this.atlas, this.store);

  // ── 화면 전환 요청 (GameScreen이 채운다) ──
  /// 콜드 오픈(첫 실행의 첫 판들)이 끝났다 → 타이틀로.
  VoidCallback? onColdOpenEnd;

  /// 본편의 마지막 판 또는 심화 해독 한 판을 풀었다 → 그 유물의 회로(스테이지 선택)로.
  /// 오늘의 봉인의 마지막 판을 풀었을 때도 부른다 → 타이틀로.
  void Function(int chapterId)? onChapterEnd;

  /// 시도를 다 써서 판이 닫혔다 → 회로로 돌아가며 안내.
  VoidCallback? onStageLocked;

  /// 뒷면(침식)이 처음 열렸다. 이어 가던 판을 끊고 유물 선택 화면에서 열리는 모습을 보여 준다.
  VoidCallback? onErodeReveal;

  /// 이 판의 남은 시도 (무제한이면 -1)와 최대 시도.
  int attemptsLeft = -1, attemptsMax = 0;

  /// 남은 시도 눈금을 보여 주는 남은 시간(초).
  double attemptShowT = 0;

  /// 이 판에서 깰 수 있는 봉인 룬의 최대치. 등급 판(심화 해독)이 아니면 0 (오늘의 봉인도 0).
  int gradeMax = 0;

  /// 지금 깨져 있는 봉인 룬 수 (HUD 눈금). 연쇄 중에 굴절로 다시 봉인되면 줄어든다.
  int get sealsBroken => world.brokenSeals;

  // ── 레이아웃 (픽셀) ──
  double width = 0, height = 0, boardSize = 0, ox = 0, oy = 0;
  double get runeRadius => math.max(20, boardSize * 0.06);

  /// 터치 판정 반경. 최소 24 → 판정 지름 48dp 보장. 원이 겹쳐도 nodeAt이 가장 가까운 룬 하나만 고른다.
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

  double px(double nx) => ox + nx * boardSize;
  double py(double ny) => oy + ny * boardSize;
  Offset pos(int i) => Offset(px(level.nodes[i].x), py(level.nodes[i].y));

  // ── 진행 ──
  int levelIdx = 0;
  late Level level;
  late World world;
  late List<NodeVis> vis;
  late List<LineVis> lineVis;

  /// 남은 예산과 판의 예산.
  int cuts = 0, links = 0, shells = 0, maxCuts = 0, maxLinks = 0, maxShells = 0;
  PlayState state = PlayState.play;
  double stateT = 0, idleT = 0, clock = 0, time = 0;
  int chainStep = 0;
  double shakeT = 0, hudShakeCut = 0, hudShakeLink = 0, hudShakeShell = 0, winRing = 0, failFlash = 0, levelFade = 0;
  bool _lastFailed = false;
  double _acc = 0;

  /// 해방했는가 (연쇄 중이거나 판정 대기).
  bool get released => world.released;

  /// 준비 중(해방 전)이고 입력을 받을 수 있는가.
  bool get preparing => state == PlayState.play && !world.released && !cardOpen;

  /// 연쇄가 멎고 핵이 덜 찬 채 기다린 시간 (잠깐 보여 준 뒤 실패로).
  double _settleT = 0;

  // ── 길게 누르기(해방) ──
  /// 누르고 있는 기원 룬 (-1이면 없음)과 차오른 정도 0~1.
  int holdNode = -1;
  double holdT = 0;
  double _pressTick = 0;

  // ── 끌기 ──
  /// 끌고 있는 껍데기의 화면 위치 (null이면 없음). [shellFrom]: -1 수호 룬에서, i면 룬 i에서 집어 든 것.
  Offset? shellDrag;
  int shellFrom = -1;

  /// 점선을 따라 끌고 있는 출발 룬 (-1이면 없음)과 손가락 위치.
  int linkFrom = -1;
  Offset? linkPos;

  /// 끌고 있는 정화 룬 (-1이면 없음). [orbSlot] 0은 출발점(놓으면 거둠), j는 경로 j-1번째 룬.
  int orbDrag = -1;
  int orbSlot = 0;
  double orbShown = 0;

  /// 방금 푼 판이 완벽인가: 등급 판에서 3단계 힌트 없이 봉인 룬을 최대치([gradeMax])만큼 깼다. 등급 판이 아니면 늘 false.
  /// 3단계 힌트를 봤는지는 저장소가 판별로 기억한다 (나갔다 들어와도 남고, 그 판을 풀면 지워진다). 실패한 해방은 완벽과 무관하다.
  bool winPerfect = false;

  // ── 힌트 ──
  // 도입 판은 가만히 있으면 길잡이가 저절로 뜬다. 그 밖의 판은 힌트 버튼을 눌러야 하고,
  // 누를 때마다 한 단계씩 구체적이 된다: 1 행동의 종류 → 2 정답이 속한 대칭 자리들 → 3 정확한 한 수.
  static const int maxHintLevel = 3;
  int hintLevel = 0;
  Move? hintMove;
  bool hintBusy = false;
  HintStatus? hintNotice;
  double _hintNoticeT = 0;

  /// 막힌 상태에서 힌트를 눌렀을 때: 되돌리면 다시 풀 수 있는 준비 동작 (보드에서 짚어 준다). 수를 두면 지운다.
  Move? hintUndo;
  int _hintToken = 0;
  Move? _guide; // 도입 판의 길잡이 (준비 상태가 바뀌면 다시 구한다)
  bool _guideStale = true;

  /// 고리 한 겹이 깨진 적 있는 룬. 이 룬이 깨지면 마지막 겹이다.
  final Set<int> _ringHit = {};

  bool get canHint => !isTutorial && preparing && !hintBusy;

  /// 첫 실행의 콜드 오픈 중인가.
  bool coldOpen = false;
  bool _exited = false;

  bool get isTutorial => level.isTutorial;

  /// 콜드 오픈이 끝나는 자리.
  static int get coldOpenEnd => coldOpenCount;

  bool get _coldOpenFirst => coldOpen && levelIdx == 0;

  /// 오늘의 봉인을 하는 중이면 그날의 판들, 아니면 null. 이때 [levelIdx]는 이 목록 안의 자리다.
  List<StageRef>? _daily;
  int _dailyDay = 0;

  bool get isDaily => _daily != null;

  /// 지금 하고 있는 목록: 캠페인 전체 또는 오늘의 봉인.
  List<StageRef> get stages => _daily ?? campaign;

  StageRef get stage => stages[levelIdx];

  // ── 설명 카드 ──
  final List<String> cardQueue = [];
  int cardTotal = 0;
  bool _cardMarkSeen = false;
  bool get cardOpen => cardQueue.isNotEmpty;
  String? get currentCard => cardQueue.isEmpty ? null : cardQueue.first;
  int get cardIndex => cardTotal - cardQueue.length + 1;

  /// 화면에서 판에 들어올 때 부른다.
  void start(int i, {bool coldOpen = false}) {
    this.coldOpen = coldOpen;
    _daily = null;
    _enter(i);
  }

  /// 오늘의 봉인에 들어간다: 오늘 아직 안 푼 첫 판부터 (다 풀었으면 처음부터 다시).
  void startDaily({DateTime? now}) {
    coldOpen = false;
    _dailyDay = dailyDayOf(now ?? DateTime.now());
    final run = _daily = dailyRun(_dailyDay);
    final done = store.dailyCleared(_dailyDay);
    _enter(done < run.length ? done : 0);
  }

  void _enter(int i) {
    _exited = false;
    _lastFailed = false;
    load(i);
  }

  void load(int i) {
    levelIdx = i.clamp(0, stages.length - 1).toInt();
    if (!isDaily) store.setLastStage(levelIdx);
    level = stage.level;
    world = World(level, this);
    // 오늘의 봉인은 유물이 없는 판이다 (연쇄음은 파일의 음 그대로)
    Sfx.setTheme(relic: isDaily ? 0 : stage.chapter.id, erode: stage.face == Face.erode);
    vis = List.generate(level.nodes.length, (k) => NodeVis(k % 4));
    lineVis = List.generate(level.lineCount, (_) => LineVis());
    cuts = maxCuts = level.cuts;
    links = maxLinks = level.links;
    shells = maxShells = level.shells;
    attemptsMax = ProgressStore.attemptsMax(stage);
    attemptsLeft = store.attemptsLeft(stage);
    attemptShowT = attemptsMax > 0 && attemptsLeft < attemptsMax ? 2.5 : 0;
    gradeMax = isDaily ? 0 : stage.gradeMax;
    _resetGestures();
    _clearHint();
    _ringHit.clear();
    hintNotice = null;
    state = PlayState.play;
    stateT = 0;
    _settleT = 0;
    // 도입 판에서 실패한 직후에는 길잡이를 바로 보여준다
    idleT = (isTutorial && _lastFailed) ? hintDelay - 0.4 : 0;
    final coldFirst = _coldOpenFirst;
    if (coldFirst) idleT = hintDelay; // 콜드 오픈 첫 판: 설명 없이 길잡이만 바로
    _lastFailed = false;
    clock = 0;
    chainStep = 0;
    winRing = 0;
    levelFade = 1;
    particles.clear();
    _sayT = 0;
    cardQueue.clear();
    // 설명 카드는 저절로 열리지 않는다. 아직 안 본 규칙이 있는 판에서는 물음표 버튼이 맥동하고(freshRules),
    // 누르면 그 판의 규칙을 시연으로 본다. 콜드 오픈 세 판은 길잡이와 한 줄 안내(caption)만으로 가르치므로 본 것으로 친다.
    if (coldOpen) mechanicsOf(level).forEach(store.markSeen);
    if (stage.face == Face.erode) store.markSeen(ProgressStore.seenErodeFirst);
    notifyListeners();
  }

  /// 실패한 해방 뒤: 연쇄만 되돌리고 준비해 둔 것(끊은 선·이은 선·껍데기·구슬)은 그대로 둔다.
  void _rearm() {
    final old = world;
    world = World(level, this);
    for (var k = 0; k < old.baseLines; k++) {
      if (old.cut[k]) world.cutEdge(k);
    }
    for (var j = 0; j < level.slots.length; j++) {
      if (!old.off[old.baseLines + j]) world.link(j);
    }
    for (var i = 0; i < level.nodes.length; i++) {
      for (var s = 0; s < old.shell[i]; s++) {
        world.addShell(i);
      }
      if (old.drop[i] >= 0) world.setDrop(i, old.drop[i]);
    }
    // 연쇄가 남긴 번쩍임도 지운다: 새 World와 함께 모든 룬·선이 해방 전 모습으로 돌아온다
    for (final v in vis) {
      v.clear();
    }
    for (final ev in lineVis) {
      ev.clear();
    }
    _ringHit.clear();
    _resetGestures();
    _clearHint();
    state = PlayState.play;
    stateT = 0;
    _settleT = 0;
    clock = 0;
    chainStep = 0;
    idleT = isTutorial ? hintDelay - 0.4 : 0;
    notifyListeners();
  }

  void _resetGestures() {
    holdNode = -1;
    holdT = 0;
    shellDrag = null;
    shellFrom = -1;
    linkFrom = -1;
    linkPos = null;
    orbDrag = -1;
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

  /// 클리어 연출이 끝난 뒤: 다음 판 또는 다른 화면으로. 기록은 풀린 순간([_win])에 이미 했다.
  void _afterWin() {
    final st = stage;
    if (isDaily) {
      // 오늘의 봉인: 세 판을 이어서 풀고, 마지막 판 뒤에 타이틀로 돌아간다
      final cb = onChapterEnd;
      if (levelIdx + 1 < stages.length || cb == null) {
        load((levelIdx + 1) % stages.length);
      } else {
        _exited = true;
        cb(st.chapter.id);
      }
      return;
    }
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
    if (next < campaign.length) load(next);
  }

  /// 물음표 버튼·HUD 길게 누르기: 이 판의 규칙을 시연 카드로. 닫으면 본 것으로 기록한다.
  void showHelp() => openCard(mechanicsOf(level), markSeen: true);

  /// 이 판에 있는데 아직 시연을 안 본 규칙. 비어 있지 않으면 물음표가 맥동한다.
  List<String> get freshRules => mechanicsOf(level).where((m) => !store.hasSeen(m)).toList();

  // ── 한 줄 안내 ──
  // 카드 대신 화면 아래에 잠깐 뜨는 한 줄. 처음 겪은 일(저주에 닿아 실패 등)을 바로 뒤에 한 번 짚고,
  // 도입 판에서는 길잡이가 가리키는 동작을 함께 적는다. 한 번에 한 줄만 보인다.
  static const _guideCaption = {
    MoveKind.release: '기원 룬을 길게 누르세요',
    MoveKind.cut: '선을 가로질러 그어 끊으세요',
    MoveKind.link: '점선을 따라 룬에서 룬으로 끌어 이으세요',
    MoveKind.shell: '수호 룬의 껍데기를 끌어 룬에 씌우세요',
    MoveKind.launch: '정화 구슬을 끌어 길 위의 룬에 놓으세요',
  };
  String? _say;
  double _sayT = 0;

  /// 처음 겪은 일을 한 번만 짚는다. 도입 판이면 안내가 떠 있는 동안 길잡이는 기다린다.
  void _sayOnce(String id, String text) {
    if (store.hasSeen('say-$id')) return;
    store.markSeen('say-$id');
    _say = text;
    _sayT = 2.8;
  }

  /// 지금 화면 아래에 보일 한 줄 (없으면 null).
  String? get caption {
    if (_sayT > 0) return _say;
    if (!isTutorial) return null;
    final v = hintView;
    return v == null ? null : _guideCaption[v.move.kind];
  }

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

  /// 손가락이 닿은 순간: 룬이 살짝 눌린다 (감각 계획 2단계). 누르는 것 자체로는 아무 일도 없다.
  void touchDown(double x, double y) {
    if (cardOpen || state != PlayState.play) return;
    final i = nodeAt(x, y);
    if (i >= 0) vis[i].press = 1;
  }

  /// 탭 (드래그 없이 손을 뗐을 때). V2에서 탭은 동작이 아니다 — 룬이 살짝 흔들릴 뿐.
  void tapAt(double x, double y) {
    if (cardOpen || state != PlayState.play) return;
    final i = nodeAt(x, y);
    if (i < 0) return;
    idleT = 0;
    vis[i].wob = 1;
  }

  // 길게 누르기 → 해방
  /// 포인터가 해방 전 기원 룬 위에서 내려왔으면 누르기를 시작하고 true.
  bool beginHold(double x, double y) {
    if (!preparing) return false;
    final i = nodeAt(x, y);
    if (i < 0 || !level.nodes[i].isSource) return false;
    holdNode = i;
    holdT = 0;
    _pressTick = 0;
    idleT = 0;
    Sfx.play(SfxEvent.press);
    return true;
  }

  void cancelHold() {
    if (holdNode < 0) return;
    holdNode = -1;
    holdT = 0;
  }

  void _release() {
    final s = holdNode;
    holdNode = -1;
    holdT = 0;
    if (!preparing) return;
    _clearHint();
    idleT = 0;
    clock = 0;
    chainStep = 0;
    _settleT = 0;
    world.release();
    if (s >= 0) {
      vis[s].flash = 1;
      particles.emit(px(level.nodes[s].x), py(level.nodes[s].y), 24, GlowColor.gold, boardSize * 0.3, runeRadius * 0.34, 0.7);
    }
    Sfx.play(SfxEvent.release);
    notifyListeners();
  }

  /// 드래그 중 이전 점 → 현재 점 선분으로 선 끊기 시도 (해방 전만).
  /// 긋기: 살아 있는 선을 가로지르면 끊고, 끊긴 자리를 다시 가로지르면 잇는다(해방 전에는 되돌릴 수 있다).
  void slash(double x0, double y0, double x1, double y1) {
    if (!preparing) return;
    for (var k = 0; k < level.edges.length; k++) {
      final ed = level.edges[k];
      final ax = px(level.nodes[ed.a].x), ay = py(level.nodes[ed.a].y);
      final bx = px(level.nodes[ed.b].x), by = py(level.nodes[ed.b].y);
      final t = segCross(ax, ay, bx, by, x0, y0, x1, y1);
      if (t == null) continue;
      if (world.cut[k]) {
        if (!world.restoreEdge(k)) continue;
        cuts++;
        _moved();
        final ev = lineVis[k];
        ev.cutT = 0;
        ev.linkT = 1;
        particles.emit(ax + (bx - ax) * t, ay + (by - ay) * t, 6, GlowColor.cyan, boardSize * 0.1, runeRadius * 0.2, 0.4);
        Sfx.play(SfxEvent.link);
        continue;
      }
      if (world.cursed[k]) {
        // 붉은 선은 끊을 수 없다
        if (hudShakeCut <= 0) {
          lineVis[k].purT = 0.6;
          Sfx.play(SfxEvent.denied);
          hudShakeCut = 0.4;
        }
        continue;
      }
      if (cuts <= 0) {
        if (hudShakeCut <= 0) {
          hudShakeCut = 0.4;
          Sfx.play(SfxEvent.denied);
        }
        continue;
      }
      if (!world.cutEdge(k)) continue;
      cuts--;
      _moved();
      final ev = lineVis[k];
      ev.cutT = 1;
      ev.cx = ax + (bx - ax) * t;
      ev.cy = ay + (by - ay) * t;
      particles.emit(ev.cx, ev.cy, 8, GlowColor.cyan, boardSize * 0.12, runeRadius * 0.24, 0.45);
      Sfx.play(SfxEvent.cut);
    }
  }

  // 룬에서 시작한 끌기: 점선 잇기 / 이은 선 되돌리기 / 씌운 껍데기 옮기기
  /// 룬 [i]에 점선 자리(이었든 안 이었든)가 닿아 있는가.
  bool hasSlot(int i) => level.slots.any((s) => s.touches(i));

  /// 룬 [a]와 [b] 사이의 점선 자리 번호 (없으면 -1).
  int slotBetween(int a, int b) {
    for (var j = 0; j < level.slots.length; j++) {
      final s = level.slots[j];
      if ((s.a == a && s.b == b) || (s.a == b && s.b == a)) return j;
    }
    return -1;
  }

  /// 포인터가 점선이 닿은 룬이나 껍데기를 쓴 룬 위에서 내려왔으면 끌기를 시작하고 true (이 제스처는 선 끊기가 아니다).
  bool beginRuneDrag(double x, double y) {
    if (!preparing) return false;
    final i = nodeAt(x, y);
    if (i < 0) return false;
    final o = level.nodes[i];
    if (o.isWarden || o.isPurifier) return false;
    final slot = hasSlot(i), shelled = world.shell[i] > 0;
    if (!slot && !shelled) return false;
    idleT = 0;
    if (slot) {
      linkFrom = i;
      linkPos = Offset(x, y);
    }
    if (shelled) {
      shellFrom = i;
      shellDrag = Offset(x, y);
      Sfx.play(SfxEvent.shellPick);
    }
    return true;
  }

  void moveRuneDrag(double x, double y) {
    if (linkFrom >= 0) linkPos = Offset(x, y);
    if (shellDrag != null) shellDrag = Offset(x, y);
  }

  void endRuneDrag(double x, double y) {
    final from = linkFrom >= 0 ? linkFrom : shellFrom;
    final wasLink = linkFrom >= 0, wasShell = shellDrag != null && shellFrom >= 0;
    cancelRuneDrag();
    if (!preparing || from < 0) return;
    final t = nodeAt(x, y);
    if (t == from) return; // 제자리에 놓음
    final j = t >= 0 ? slotBetween(from, t) : -1;
    if (wasLink && j >= 0) {
      _toggleLink(j);
      return;
    }
    if (wasShell) _moveShell(from, t);
  }

  void cancelRuneDrag() {
    linkFrom = -1;
    linkPos = null;
    shellDrag = null;
    shellFrom = -1;
  }

  void _toggleLink(int j) {
    final k = world.baseLines + j;
    if (world.off[k]) {
      if (links <= 0) {
        hudShakeLink = 0.4;
        Sfx.play(SfxEvent.denied);
        return;
      }
      world.link(j);
      links--;
      lineVis[k].linkT = 1;
      final s = level.slots[j];
      final m = (pos(s.a) + pos(s.b)) / 2;
      particles.emit(m.dx, m.dy, 10, GlowColor.cyan, boardSize * 0.14, runeRadius * 0.24, 0.45);
    } else {
      world.unlink(j);
      links++;
      lineVis[k].linkT = 0;
    }
    _moved();
    Sfx.play(SfxEvent.link);
  }

  /// 룬 [from]의 껍데기 한 겹을 [to]로 옮긴다. [to]가 수호 룬이거나 빈 곳·씌울 수 없는 곳이면 수호 룬으로 돌려놓는다.
  void _moveShell(int from, int to) {
    if (!world.removeShell(from)) return;
    if (to >= 0 && !level.nodes[to].isWarden && world.addShell(to)) {
      vis[to].flash = 0.8;
      particles.emit(px(level.nodes[to].x), py(level.nodes[to].y), 10, GlowColor.silver, boardSize * 0.16, runeRadius * 0.26, 0.5);
      Sfx.play(SfxEvent.shellPlace);
    } else {
      shells++;
      Sfx.play(SfxEvent.shellPick);
    }
    _moved();
  }

  // 수호 룬에서 껍데기 끌기
  /// 포인터가 수호 룬 위에서 내려왔으면 true (이 제스처는 선 끊기가 아니다).
  bool beginShellDrag(double x, double y) {
    if (!preparing) return false;
    final i = nodeAt(x, y);
    if (i < 0 || !level.nodes[i].isWarden) return false;
    idleT = 0;
    if (shells <= 0) {
      hudShakeShell = 0.4;
      vis[i].wob = 1;
      Sfx.play(SfxEvent.denied);
    } else {
      shellFrom = -1;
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
    if (!preparing) return;
    final i = nodeAt(x, y);
    if (i < 0 || level.nodes[i].isWarden) return;
    if (!world.addShell(i)) {
      vis[i].wob = 1;
      Sfx.play(SfxEvent.denied);
      return;
    }
    shells--;
    _moved();
    vis[i].flash = 0.8;
    particles.emit(px(level.nodes[i].x), py(level.nodes[i].y), 10, GlowColor.silver, boardSize * 0.16, runeRadius * 0.26, 0.5);
    Sfx.play(SfxEvent.shellPlace);
  }

  void cancelShellDrag() {
    shellDrag = null;
    shellFrom = -1;
  }

  // 정화 룬 구슬 끌기
  /// 포인터가 정화 룬 위에서 내려왔으면 true. 구슬을 경로 위 칸에 놓아 두면 해방 순간 거기서 터진다.
  bool beginOrbDrag(double x, double y) {
    if (!preparing) return false;
    final i = nodeAt(x, y);
    if (i < 0 || !level.nodes[i].isPurifier || level.nodes[i].path.isEmpty) return false;
    idleT = 0;
    orbDrag = i;
    orbSlot = world.drop[i] + 1;
    orbShown = orbSlot.toDouble();
    return true;
  }

  /// 구슬 경로의 칸들: 출발점(정화 룬) 다음에 경로의 룬들.
  List<Offset> orbStops(int p) => [pos(p), for (final q in level.nodes[p].path) pos(q)];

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

  /// 놓은 칸에 구슬을 둔다 (출발점이면 거둔다).
  void endOrbDrag(double x, double y) {
    if (orbDrag < 0) return;
    moveOrbDrag(x, y);
    final p = orbDrag;
    orbDrag = -1;
    if (!preparing) return;
    if (world.drop[p] == orbSlot - 1) return;
    if (world.setDrop(p, orbSlot - 1)) {
      _moved();
      if (orbSlot > 0) Sfx.play(SfxEvent.shellPlace);
    }
  }

  void cancelOrbDrag() => orbDrag = -1;

  /// 그려지는 구슬의 화면 위치: 끌고 있으면 손가락을 따라가는 칸, 아니면 놓아 둔 칸 (없으면 null).
  Offset? orbPosOf(int p) {
    final stops = orbStops(p);
    if (orbDrag == p) {
      final j = math.min(stops.length - 2, orbShown.floor());
      return Offset.lerp(stops[j], stops[j + 1], orbShown - j);
    }
    final d = world.drop[p];
    return d >= 0 ? stops[d + 1] : null;
  }

  /// 구슬이 [p]의 [slot]칸(0은 출발점)에 있을 때 해방하면 터질 룬 (없으면 -1).
  int burstAt(int p, int slot) => slot <= 0 ? -1 : world.burstNode(p, slot - 1);

  /// 준비 동작을 하나 두었다: 힌트를 지우고 길잡이를 다시 구한다.
  void _moved() {
    _clearHint();
    idleT = 0;
    notifyListeners();
  }

  void _clearHint() {
    hintLevel = 0;
    hintMove = null;
    hintUndo = null;
    _hintToken++; // 계산 중이던 힌트는 버린다
    hintBusy = false;
    _guideStale = true;
  }

  HintQuery _query() => HintQuery(world: world, cuts: cuts, links: links, shells: shells);

  /// 힌트 버튼. 처음 누르면 다음 한 수를 구하고(1단계 표시), 다시 누를 때마다 더 구체적으로 보여준다.
  Future<void> requestHint() async {
    if (!canHint) return;
    if (hintMove != null) {
      if (hintLevel < maxHintLevel) hintLevel++;
      if (hintLevel >= maxHintLevel && !isDaily) store.markExactHint(stage); // 정확한 한 수를 본 판은 풀 때까지 완벽이 아니다
      idleT = 0;
      Sfx.play(SfxEvent.hint);
      notifyListeners();
      return;
    }
    final q = _query();
    final token = ++_hintToken;
    // 저장된 풀이를 그대로 따라갈 수 있으면 즉시 끝난다. 아니면 다시 풀어야 하므로 격리에서 돌린다.
    final r = followPlan(q);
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
    store.addHintUse(stage.key);
    if (result.status == HintStatus.move) {
      hintMove = result.move;
      hintLevel = 1;
      Sfx.play(SfxEvent.hint);
    } else {
      hintNotice = result.status;
      hintUndo = result.undo;
      _hintNoticeT = 4;
      Sfx.play(SfxEvent.denied);
    }
    idleT = 0;
    notifyListeners();
  }

  /// 화면에 그릴 길잡이. 도입 판은 가만히 있으면 저절로(정확한 한 수), 그 밖은 요청한 힌트의 단계대로.
  ({int level, Move move})? get hintView {
    if (!preparing || shellDrag != null || linkFrom >= 0 || orbDrag >= 0 || holdNode >= 0) return null;
    if (isTutorial) {
      if (idleT < hintDelay) return null;
      if (_guideStale) {
        // 도입 판은 작아서 바로 풀린다
        final r = findHint(_query());
        _guide = r.status == HintStatus.move ? r.move : null;
        _guideStale = false;
      }
      final m = _guide;
      return m == null ? null : (level: maxHintLevel, move: m);
    }
    final m = hintMove;
    return m == null || hintLevel == 0 ? null : (level: hintLevel, move: m);
  }

  /// 2단계 힌트가 가리키는 자리들: 정답과 대칭으로 겹치는 룬(또는 선·점선 자리) 가운데 지금 둘 수 있는 것.
  /// 끊기는 선 번호, 잇기는 점선 자리 번호, 껍데기·정화·해방은 룬 번호. 대칭 정보가 없는 판(도입)은 정답과 그 이웃으로 대신한다.
  List<int> hintGroup(Move m) {
    final baked = stage.baked;
    switch (m.kind) {
      case MoveKind.cut:
      case MoveKind.link:
        final orb = baked?.lineOrbit;
        final target = m.kind == MoveKind.cut ? m.index : world.baseLines + m.index;
        bool touches(int k, int t) =>
            world.lineA[k] == world.lineA[t] || world.lineB[k] == world.lineB[t] || world.lineA[k] == world.lineB[t] || world.lineB[k] == world.lineA[t];
        final out = <int>[];
        for (var k = 0; k < level.lineCount; k++) {
          final isSlot = world.isSlot(k);
          if (m.kind == MoveKind.cut ? (isSlot || world.cut[k] || world.cursed[k]) : (!isSlot || !world.off[k])) continue;
          final same = orb != null ? orb[k] == orb[target] : (k == target || touches(k, target));
          if (same) out.add(isSlot ? k - world.baseLines : k);
        }
        return out;
      case MoveKind.release:
        return [m.index];
      case MoveKind.shell:
      case MoveKind.launch:
        final orb = baked?.nodeOrbit;
        final out = <int>[];
        for (var i = 0; i < level.nodes.length; i++) {
          final n = level.nodes[i];
          if (m.kind == MoveKind.launch ? !n.isPurifier : (n.isInert || n.isCore || n.isSource)) continue;
          final same = orb != null ? orb[i] == orb[m.index] : (i == m.index || world.inc[i].any((k) => world.otherEnd(k, i) == m.index));
          if (same) out.add(i);
        }
        return out;
    }
  }

  // ── 연출 훅 (World → 화면) ──
  @override
  void onRelease(int i) {}

  @override
  void onPurify(int p, int at, List<int> lines, List<int> nodes) {
    final n = level.nodes[at];
    vis[at].flash = 1;
    particles.emit(px(n.x), py(n.y), 22, GlowColor.mint, boardSize * 0.3, runeRadius * 0.34, 0.7);
    for (final k in lines) {
      lineVis[k].purT = 1;
    }
    for (final i in nodes) {
      vis[i].flash = 1;
      vis[i].wob = 1;
      final o = level.nodes[i];
      particles.emit(px(o.x), py(o.y), 8, GlowColor.mint, boardSize * 0.14, runeRadius * 0.26, 0.5);
    }
    Sfx.play(SfxEvent.purifierBurst);
    if (lines.isNotEmpty || nodes.isNotEmpty) Sfx.play(SfxEvent.purified, haptic: false);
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
    vis[i].lit = 1;
    particles.emit(px(n.x), py(n.y), 20, GlowColor.gold, boardSize * 0.32, runeRadius * 0.32, 0.7);
    Sfx.chainBreak(chainStep, ringed: _ringHit.remove(i));
    chainStep++;
  }

  @override
  void onRelay(int i) {
    vis[i].relay = 1;
    Sfx.play(SfxEvent.chainStep, step: chainStep, haptic: false);
    chainStep++;
  }

  @override
  void onCore(int i, int got) {
    vis[i].flash = 1;
    vis[i].core = 1;
    final n = level.nodes[i];
    particles.emit(px(n.x), py(n.y), 16, GlowColor.gold, boardSize * 0.22, runeRadius * 0.3, 0.6);
    Sfx.play(SfxEvent.coreFill, step: got - 1);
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
      if (world.isLive(k)) lineVis[k].vpulse = 1;
    }
    particles.emit(px(n.x), py(n.y), 12, GlowColor.violet, boardSize * 0.2, runeRadius * 0.28, 0.5);
    Sfx.play(SfxEvent.deflect);
  }

  @override
  void onFail(int node, int line) => _failRun(node, line);

  /// 해방 실패: 저주·붉은 선에 닿았거나(node/line), 연쇄가 멎었는데 핵이 덜 찼다(둘 다 -1).
  void _failRun(int node, int line) {
    if (state != PlayState.play) return;
    state = PlayState.fail;
    stateT = 0;
    failFlash = 1;
    shakeT = 0.3;
    _lastFailed = true;
    _resetGestures();
    // 시도 소모. 도입 판은 무제한.
    if (attemptsMax > 0) {
      store.recordFail(stage);
      attemptsLeft = store.attemptsLeft(stage);
      attemptShowT = 3.0;
    }
    if (node >= 0) {
      vis[node].cursed = 1;
      final n = level.nodes[node];
      particles.emit(px(n.x), py(n.y), 26, GlowColor.red, boardSize * 0.35, runeRadius * 0.36, 0.8);
    }
    if (line >= 0) lineVis[line].failT = 1;
    if (node < 0 && line < 0) vis[level.core].cursed = 1; // 핵이 덜 참
    if (node >= 0) {
      _sayOnce('curse', '붉은 룬에 힘이 닿으면 실패합니다');
    } else if (line >= 0) {
      _sayOnce('red-line', '붉은 선에 힘이 닿으면 실패합니다');
    } else {
      _sayOnce('short', '핵의 칸을 모두 채워야 풀립니다');
    }
    Sfx.play(SfxEvent.fail);
  }

  void _win() {
    winPerfect = isFullClear(gradeMax: gradeMax, brokenSeals: world.brokenSeals, sawExactHint: store.sawExactHint(stage));
    // 기록은 풀린 순간에 한다 (연출 중에 다시 하기·나가기를 해도 남는다)
    if (isDaily) {
      store.markDailyCleared(_dailyDay, levelIdx);
    } else {
      store.markCleared(stage, perfect: winPerfect);
    }
    state = PlayState.win;
    stateT = 0;
    winRing = 0.001;
    particles.emit(width / 2, oy + boardSize / 2, 30, GlowColor.gold, boardSize * 0.5, runeRadius * 0.35, 1.0);
    Sfx.play(SfxEvent.clear);
    if (winPerfect) Sfx.play(SfxEvent.perfect);
  }

  // ── 업데이트 ──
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
    hudShakeCut = math.max(0, hudShakeCut - dt);
    hudShakeLink = math.max(0, hudShakeLink - dt);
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
      v.press = math.max(0, v.press - dt * 8);
      v.core = math.max(0, v.core - dt * 2);
      v.lit = math.max(0, v.lit - dt / Look.sealFlashSec);
      v.relay = math.max(0, v.relay - dt / Look.conduitLitSec);
    }
    if (orbDrag >= 0) orbShown += (orbSlot - orbShown) * (1 - math.exp(-dt / 0.025));
    for (final ev in lineVis) {
      ev.purT = math.max(0, ev.purT - dt * 1.2);
      ev.cutT = math.max(0, ev.cutT - dt * 1.6);
      ev.vpulse = math.max(0, ev.vpulse - dt * 1.2);
      ev.linkT = math.max(0, ev.linkT - dt * 2);
      ev.failT = math.max(0, ev.failT - dt * 0.8);
    }
    if (cardOpen) {
      particles.update(dt);
      return;
    }
    idleT += dt;
    if (_sayT > 0) {
      _sayT -= dt;
      if (isTutorial) idleT = math.min(idleT, hintDelay - 0.4); // 안내를 읽는 동안 길잡이는 기다린다
    }

    // 길게 누르기: 원이 차오르는 동안 약하게 반복해 누르는 소리·진동
    if (holdNode >= 0) {
      holdT += dt / holdSeconds;
      vis[holdNode].press = 1;
      _pressTick += dt;
      if (_pressTick > 0.12) {
        _pressTick = 0;
        Sfx.play(SfxEvent.press);
      }
      if (holdT >= 1) _release();
    }

    if (state == PlayState.play && world.released) {
      clock += dt * speed;
      world.step(clock);
      // 이동 중인 힘의 옅은 꼬리 (2프레임에 1개)
      if ((time * 60).floor().isEven) {
        for (final q in world.queue) {
          final k = math.min(1.0, (clock - q.start) / q.duration);
          final na = level.nodes[q.from], nb = level.nodes[q.to];
          final x = px(na.x + (nb.x - na.x) * k), y = py(na.y + (nb.y - na.y) * k);
          particles.emit(x, y, 1, q.violet ? GlowColor.violet : GlowColor.gold, 8, runeRadius * 0.2, 0.3);
        }
      }
      if (state == PlayState.play && world.queue.isEmpty) {
        if (world.solved) {
          _win();
        } else {
          _settleT += dt;
          if (_settleT > 0.8) _failRun(-1, -1);
        }
      }
    } else if (state != PlayState.play) {
      stateT += dt;
      if (state == PlayState.win) {
        winRing += dt;
        if (stateT > 1.7) _afterWin();
      } else if (state == PlayState.fail && stateT > 1.2) {
        if (attemptsMax > 0 && attemptsLeft <= 0) {
          // 시도를 다 썼다: 판이 잠시 닫히고 회로로 돌아간다
          final cb = onStageLocked;
          if (cb != null) {
            _exited = true;
            cb();
            return;
          }
          load(levelIdx);
        } else {
          _rearm();
        }
      }
    }
    particles.update(dt);
  }
}

/// 선분 교차. 교차하면 첫 선분 위 매개변수 t(0~1), 아니면 null.
double? segCross(double ax, double ay, double bx, double by, double cx, double cy, double dx, double dy) {
  final d = (bx - ax) * (dy - cy) - (by - ay) * (dx - cx);
  if (d.abs() < 1e-9) return null;
  final t = ((cx - ax) * (dy - cy) - (cy - ay) * (dx - cx)) / d;
  final u = ((cx - ax) * (by - ay) - (cy - ay) * (bx - ax)) / d;
  return (t > 0 && t < 1 && u > 0 && u < 1) ? t : null;
}
