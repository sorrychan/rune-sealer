/// V2 규칙 엔진. 게임 화면·솔버·힌트가 같은 코드를 쓰므로 "보이는 결과 = 검증된 결과"가 보장된다.
///
/// 판 하나는 두 단계다. ① 준비: 끊기·잇기·껍데기·정화 자리(모두 해방 전에는 되돌릴 수 있다, 끊기만 즉시 확정).
/// ② 해방([release]): 정화 폭발 → 기원에서 힘 출발 → 연쇄 → 멎으면 판정.
/// 시간 단위는 정규화 거리(선 길이)와 같다. 같은 규칙이 tools/levelgen2/rs2.py(Python)와 solver2.c(C)에도 있다.
/// 여기를 바꾸면 둘도 같이 바꿀 것.
library;

import 'dart:math' as math;

import 'level.dart';

/// 힘 하나가 선 위를 이동하는 이벤트.
class EnergyEvent {
  final double t; // 도착 시각
  final double start; // 출발 시각
  final int from, to; // 노드
  final int line; // 선 인덱스 (점선 자리는 edges.length + j)
  final bool violet; // 굴절된 보라색 힘인가
  final int seq; // 동시 도착 시 순서 고정용

  const EnergyEvent({required this.t, required this.start, required this.from, required this.to, required this.line, required this.violet, required this.seq});

  double get duration => t - start;
}

/// 화면 연출 훅. 솔버는 null을 넘긴다.
abstract class WorldFx {
  /// 기원 룬 [i]가 해방됐다.
  void onRelease(int i);
  void onBreak(int i);
  void onRing(int i);

  /// 통로 [i]가 힘을 전달했다.
  void onRelay(int i);

  /// 핵이 힘을 하나 받았다 (지금까지 [got]).
  void onCore(int i, int got);
  void onReseal(int i);
  void onAbsorb(int i);
  void onDeflect(int i);
  void onShellAbsorb(int i);

  /// 정화 룬 [p]가 룬 [at]에서 터져 [lines]의 붉은 선과 [nodes]의 저주를 정화했다.
  void onPurify(int p, int at, List<int> lines, List<int> nodes);

  /// 실패. [node]는 힘이 닿은 저주 룬(없으면 -1), [line]은 힘이 지난 붉은 선(없으면 -1).
  void onFail(int node, int line);
}

class World {
  final Level level;
  final WorldFx? fx;

  /// 처음 선 수. 이보다 큰 선 인덱스는 점선 자리다.
  final int baseLines;

  late final List<int> lineA, lineB;
  late final List<bool> lineDirected;
  late final List<double> len;
  late final List<List<int>> inc;

  late final List<int> hp;
  late final List<bool> broken;

  /// 통로가 이번 연쇄에서 이미 전달했는가.
  late final List<bool> relayed;

  /// shield: 남은 방패 수 / deflect: 남은 굴절 횟수 / 그 외 0
  late final List<int> sh;

  /// 룬마다 씌워진 껍데기 수. 한 겹이 (보라색이 아닌) 힘을 한 번 흡수한다.
  late final List<int> shell;

  late final List<bool> cut;

  /// 아직 잇지 않은 점선 자리.
  late final List<bool> off;

  /// 붉은 선인가 (정화되면 false).
  late final List<bool> cursed;

  /// 정화된 저주 룬은 봉인 룬으로 취급한다.
  late final List<bool> purified;

  /// 정화 룬의 구슬이 놓인 경로 순번 (-1이면 놓지 않음). 해방 순간 그 자리에서 터진다.
  late final List<int> drop;

  /// 이미 터진 정화 룬.
  late final List<bool> spent;

  final List<EnergyEvent> queue = [];
  int _seq = 0;
  double now = 0;
  bool released = false;
  bool failed = false;

  /// 핵이 받은 힘.
  int got = 0;

  /// 실패 자리 (되감기 연출용). -1이면 없음.
  int failNode = -1, failLine = -1;

  /// 화면용: 금색 힘이 이 선을 끝까지 지나 도착한 마지막 시각 (지나가지 않았으면 -1).
  /// 규칙·솔버는 읽지 않는다(Python·C 포트에는 없다).
  late final List<double> passedAt;

  World(this.level, [this.fx]) : baseLines = level.edges.length {
    final n = level.nodes;
    final lines = level.lineCount;
    lineA = [for (final e in level.edges) e.a, for (final s in level.slots) s.a];
    lineB = [for (final e in level.edges) e.b, for (final s in level.slots) s.b];
    lineDirected = [for (final e in level.edges) e.directed, for (final _ in level.slots) false];
    len = [for (var k = 0; k < lines; k++) _dist(n[lineA[k]], n[lineB[k]])];
    inc = List.generate(n.length, (_) => <int>[]);
    for (var k = 0; k < lines; k++) {
      inc[lineA[k]].add(k);
      inc[lineB[k]].add(k);
    }
    hp = [for (final o in n) o.hp];
    broken = List<bool>.filled(n.length, false);
    relayed = List<bool>.filled(n.length, false);
    sh = [
      for (final o in n)
        o.type == RuneType.shield
            ? o.shield
            : o.type == RuneType.deflect
                ? 1
                : 0
    ];
    shell = List<int>.filled(n.length, 0);
    cut = List<bool>.filled(lines, false);
    off = [for (var k = 0; k < lines; k++) k >= baseLines];
    cursed = [for (final e in level.edges) e.cursed, for (final _ in level.slots) false];
    purified = List<bool>.filled(n.length, false);
    drop = List<int>.filled(n.length, -1);
    spent = List<bool>.filled(n.length, false);
    passedAt = List<double>.filled(lines, -1);
  }

  /// 준비 상태만 복사한 조용한(연출 없는) 세계. 해방 전에만 의미가 있다. 힌트·솔버가 "여기서부터" 풀 때 쓴다.
  World copyQuiet() {
    final w = World(level);
    for (var i = 0; i < hp.length; i++) {
      w.shell[i] = shell[i];
      w.drop[i] = drop[i];
    }
    for (var k = 0; k < cut.length; k++) {
      w.cut[k] = cut[k];
      w.off[k] = off[k];
    }
    return w;
  }

  static double _dist(RuneNode a, RuneNode b) {
    final dx = a.x - b.x, dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  int otherEnd(int k, int i) => lineA[k] == i ? lineB[k] : lineA[k];
  bool isSlot(int k) => k >= baseLines;

  /// 정화를 반영한 룬 종류. 정화된 저주는 봉인 룬이다.
  RuneType typeOf(int i) => purified[i] ? RuneType.seal : level.nodes[i].type;
  bool isSealAt(int i) => typeOf(i) == RuneType.seal;
  bool isCurseLikeAt(int i) => typeOf(i) == RuneType.curse || typeOf(i) == RuneType.shield;

  /// 이 선이 지금 힘을 나를 수 있는 모양인가 (끊기지 않았고, 점선이면 이어졌다).
  bool isLive(int k) => !cut[k] && !off[k];

  // ── 준비 동작 ──
  /// 선을 끊는다. 붉은 선·점선 자리·이미 끊긴 선은 끊을 수 없다. 해방 전에만.
  bool cutEdge(int k) {
    if (released || k >= baseLines || cursed[k] || cut[k]) return false;
    cut[k] = true;
    return true;
  }

  /// 끊은 선 [k]를 되돌린다 (해방 전에만).
  bool restoreEdge(int k) {
    if (released || k >= baseLines || !cut[k]) return false;
    cut[k] = false;
    return true;
  }

  /// 점선 자리 [j]를 잇는다.
  bool link(int j) {
    final k = baseLines + j;
    if (released || !off[k]) return false;
    off[k] = false;
    return true;
  }

  /// 이은 점선 자리 [j]를 다시 점선으로 되돌린다.
  bool unlink(int j) {
    final k = baseLines + j;
    if (released || off[k]) return false;
    off[k] = true;
    return true;
  }

  bool canShell(int i) {
    final o = level.nodes[i];
    return !released && !o.isInert && !o.isCore && !o.isSource && shell[i] < 3;
  }

  /// 룬 [i]에 껍데기를 한 겹 씌운다.
  bool addShell(int i) {
    if (!canShell(i)) return false;
    shell[i]++;
    return true;
  }

  /// 룬 [i]의 껍데기를 한 겹 걷는다 (수호 룬으로 되돌리기).
  bool removeShell(int i) {
    if (released || shell[i] <= 0) return false;
    shell[i]--;
    return true;
  }

  /// 정화 룬 [p]의 구슬을 경로 순번 [at]에 놓는다 (-1이면 거둔다). 해방 순간 거기서 터진다.
  bool setDrop(int p, int at) {
    final o = level.nodes[p];
    if (released || !o.isPurifier || at < -1 || at >= o.path.length) return false;
    drop[p] = at;
    return true;
  }

  // ── 해방과 연쇄 ──
  /// 해방: 놓아 둔 정화 구슬이 먼저 터지고, 기원 룬에서 힘이 출발한다. 판당 한 번.
  bool release() {
    if (released) return false;
    released = true;
    now = 0;
    for (var p = 0; p < drop.length; p++) {
      if (drop[p] >= 0) _purifyAt(p, drop[p]);
    }
    for (final s in level.sources) {
      broken[s] = true;
      fx?.onRelease(s);
      _emit(s, false, -1);
    }
    return true;
  }

  int _realLineBetween(int a, int b) {
    for (final k in inc[a]) {
      if (k < baseLines && otherEnd(k, a) == b) return k;
    }
    return -1;
  }

  /// 구슬이 [at]번째 칸까지 경로를 따라가 터진 것과 같다. 경로가 선을 따르지 않으면 그 앞 룬에서 터진다.
  void _purifyAt(int p, int at) {
    final path = level.nodes[p].path;
    var from = p;
    for (var i = 0; i <= at; i++) {
      if (_realLineBetween(from, path[i]) < 0) break;
      from = path[i];
    }
    _explode(p, from);
  }

  /// 정화 룬 [p]가 [at]에서 터졌을 때 어디서 터지는가 (구슬 미리보기용).
  int burstNode(int p, int at) {
    final path = level.nodes[p].path;
    var from = p;
    for (var i = 0; i <= at && i < path.length; i++) {
      if (_realLineBetween(from, path[i]) < 0) break;
      from = path[i];
    }
    return from;
  }

  void _explode(int p, int at) {
    spent[p] = true;
    final lines = <int>[], nodes = <int>[];
    for (final k in inc[at]) {
      if (k >= baseLines) continue;
      if (cursed[k]) {
        cursed[k] = false;
        lines.add(k);
      }
      final o = otherEnd(k, at);
      if (isCurseLikeAt(o)) {
        purified[o] = true;
        hp[o] = 1;
        sh[o] = 0;
        nodes.add(o);
      }
    }
    if (isCurseLikeAt(at)) {
      purified[at] = true;
      hp[at] = 1;
      sh[at] = 0;
      nodes.add(at);
    }
    fx?.onPurify(p, at, lines, nodes);
  }

  void _emit(int i, bool violet, int except) {
    for (final k in inc[i]) {
      if (cut[k] || off[k] || k == except) continue;
      if (lineDirected[k] && lineA[k] != i) continue; // 한 방향 선: 역류 불가
      final to = otherEnd(k, i);
      final tt = typeOf(to);
      if (tt == RuneType.source || level.nodes[to].isInert) continue;
      if (violet && tt != RuneType.seal) continue; // 굴절 힘은 봉인 룬에만 작용
      if (!violet && tt == RuneType.seal && broken[to]) continue;
      if (!violet && tt == RuneType.conduit && relayed[to]) continue;
      queue.add(EnergyEvent(t: now + len[k], start: now, from: i, to: to, line: k, violet: violet, seq: _seq++));
    }
  }

  void _hit(int i, bool violet, int via) {
    if (!violet && shell[i] > 0) {
      shell[i]--;
      fx?.onShellAbsorb(i);
      return;
    }
    switch (typeOf(i)) {
      case RuneType.seal:
        if (violet) {
          if (broken[i]) {
            broken[i] = false;
            hp[i] = 1;
          } else {
            hp[i] = hp[i] + 1 > 4 ? 4 : hp[i] + 1;
          }
          fx?.onReseal(i);
          return;
        }
        if (broken[i]) return;
        hp[i]--;
        if (hp[i] <= 0) {
          broken[i] = true;
          fx?.onBreak(i);
          _emit(i, false, -1);
        } else {
          fx?.onRing(i);
        }
      case RuneType.conduit:
        if (violet || relayed[i]) return;
        relayed[i] = true;
        fx?.onRelay(i);
        _emit(i, false, via);
      case RuneType.curse:
        if (!violet) _fail(i, -1);
      case RuneType.shield:
        if (violet) return;
        if (sh[i] > 0) {
          sh[i]--;
          fx?.onAbsorb(i);
        } else {
          _fail(i, -1);
        }
      case RuneType.deflect:
        if (violet || sh[i] <= 0) return;
        sh[i]--;
        fx?.onDeflect(i);
        _emit(i, true, via);
      case RuneType.core:
        if (!violet) {
          got++;
          fx?.onCore(i, got);
        }
      case RuneType.source:
      case RuneType.warden:
      case RuneType.purifier:
        break;
    }
  }

  void _fail(int node, int line) {
    if (failed) return;
    failed = true;
    failNode = node;
    failLine = line;
    queue.clear();
    fx?.onFail(node, line);
  }

  /// [until] 시각까지의 이벤트를 순서대로 처리한다. double.infinity면 전부.
  void step(double until) {
    var guard = 0;
    while (!failed) {
      if (++guard > 5000) {
        _fail(-1, -1);
        break;
      }
      var m = -1;
      for (var j = 0; j < queue.length; j++) {
        final ev = queue[j];
        if (ev.t > until) continue;
        if (m < 0 || ev.t < queue[m].t || (ev.t == queue[m].t && ev.seq < queue[m].seq)) m = j;
      }
      if (m < 0) break;
      final ev = queue.removeAt(m);
      now = ev.t;
      if (!ev.violet) passedAt[ev.line] = ev.t;
      if (cursed[ev.line]) {
        _fail(-1, ev.line); // 붉은 선에 닿은 힘
      } else {
        _hit(ev.to, ev.violet, ev.line);
      }
    }
    if (until.isFinite && until > now) now = until;
  }

  /// 해방했고 연쇄가 멎었다 (실패 포함).
  bool get finished => released && (failed || queue.isEmpty);

  bool get solved => released && !failed && queue.isEmpty && got >= level.need;

  /// 지금 깨져 있는 봉인 룬 수 (등급용). 연쇄가 멎은 뒤에 읽는다.
  /// 원래 종류가 봉인인 룬만 센다([typeOf]가 아니다): 정화로 봉인이 된 저주는 세지 않고,
  /// 굴절로 다시 봉인된 룬은 깨진 것이 아니다.
  int get brokenSeals {
    var c = 0;
    for (var i = 0; i < broken.length; i++) {
      if (level.nodes[i].type == RuneType.seal && broken[i]) c++;
    }
    return c;
  }
}
