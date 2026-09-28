/// 규칙 엔진. 게임 화면과 솔버가 같은 코드를 쓰므로 "보이는 결과 = 검증된 결과"가 보장된다.
///
/// 시간 단위는 정규화 거리(선 길이)와 같다. 힘은 단위 시간당 정규화 거리 1을 이동한다.
/// 같은 규칙이 tools/levelgen/rs.py(Python)와 solver.c(C)에도 있다. 여기를 바꾸면 둘도 같이 바꿀 것.
library;

import 'dart:math' as math;

import 'level.dart';

/// 힘 하나(또는 정화 룬의 걸음)가 선 위를 이동하는 이벤트.
class EnergyEvent {
  final double t; // 도착 시각
  final double start; // 출발 시각
  final int from, to; // 노드
  final int edge; // 선 인덱스
  final bool curse; // 굴절된 보라색 힘인가
  final int seq; // 동시 도착 시 순서 고정용

  /// 정화 룬의 걸음이면 그 정화 룬의 인덱스, 힘이면 -1.
  final int walker;

  const EnergyEvent({
    required this.t,
    required this.start,
    required this.from,
    required this.to,
    required this.edge,
    required this.curse,
    required this.seq,
    this.walker = -1,
  });

  bool get isWalk => walker >= 0;

  /// 출발에서 도착까지 걸리는 시간.
  double get duration => t - start;
}

/// 화면 연출 훅. 솔버는 null을 넘긴다.
abstract class WorldFx {
  void onBreak(int i);
  void onRing(int i);
  void onReseal(int i);
  void onAbsorb(int i);
  void onDeflect(int i);

  /// 보호막 껍데기가 힘을 한 번 흡수했다.
  void onShellAbsorb(int i);

  /// 정화 룬 [p]가 룬 [at]에서 터져 [edges]의 붉은 선과 [nodes]의 저주를 정화했다.
  void onPurify(int p, int at, List<int> edges, List<int> nodes);

  /// i가 -1이면 룬과 무관한 실패(탭 소진, 붉은 선 등).
  void onFail(int i);
}

class World {
  final Level level;
  final WorldFx? fx;

  late final List<int> hp;
  late final List<bool> broken;

  /// shield: 남은 방패 수 / deflect: 남은 굴절 횟수 / 그 외 0
  late final List<int> sh;
  late final List<bool> cut;

  /// 룬마다 씌워진 보호막 껍데기 수. 한 겹이 (보라색이 아닌) 힘을 한 번 흡수한다.
  late final List<int> shell;

  /// 붉은 선인가 (정화되면 false).
  late final List<bool> cursed;

  /// 정화된 저주 룬은 고리 1겹의 봉인 룬으로 취급한다.
  late final List<bool> purified;

  /// 정화 룬: -1 아직, 0 이상이면 지금 향하는 경로 순번(걷는 중), [spent]면 이미 터짐.
  late final List<int> walkTarget;
  late final List<int> explodeAt;
  late final List<bool> spent;
  late final List<double> len;
  late final List<List<int>> inc;

  final List<EnergyEvent> queue = [];
  int _seq = 0;
  double now = 0;
  bool failed = false;

  World(this.level, [this.fx]) {
    final n = level.nodes;
    hp = n.map((o) => o.hp).toList();
    broken = List<bool>.filled(n.length, false);
    sh = n
        .map((o) => o.type == RuneType.shield
            ? o.shield
            : o.type == RuneType.deflect
                ? 1
                : 0)
        .toList();
    cut = List<bool>.filled(level.edges.length, false);
    shell = List<int>.filled(n.length, 0);
    cursed = level.edges.map((ed) => ed.cursed).toList();
    purified = List<bool>.filled(n.length, false);
    walkTarget = List<int>.filled(n.length, -1);
    explodeAt = List<int>.filled(n.length, -1);
    spent = List<bool>.filled(n.length, false);
    len = level.edges
        .map((ed) => _dist(n[ed.a], n[ed.b]))
        .toList(growable: false);
    inc = List.generate(n.length, (_) => <int>[]);
    for (var k = 0; k < level.edges.length; k++) {
      inc[level.edges[k].a].add(k);
      inc[level.edges[k].b].add(k);
    }
  }

  /// 지금 상태를 그대로 복사한 조용한(연출 없는) 세계. 이동 중인 힘은 복사하지 않으므로
  /// 힘이 모두 멎은 뒤([queue]가 빈 상태)에만 의미가 있다. 힌트·솔버가 "여기서부터" 풀어 볼 때 쓴다.
  World copyQuiet() {
    final w = World(level);
    for (var i = 0; i < hp.length; i++) {
      w.hp[i] = hp[i];
      w.broken[i] = broken[i];
      w.sh[i] = sh[i];
      w.shell[i] = shell[i];
      w.purified[i] = purified[i];
      w.walkTarget[i] = walkTarget[i];
      w.explodeAt[i] = explodeAt[i];
      w.spent[i] = spent[i];
    }
    for (var k = 0; k < cut.length; k++) {
      w.cut[k] = cut[k];
      w.cursed[k] = cursed[k];
    }
    return w;
  }

  static double _dist(RuneNode a, RuneNode b) {
    final dx = a.x - b.x, dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// 정화를 반영한 룬 종류. 정화된 저주는 봉인 룬이다.
  RuneType typeOf(int i) => purified[i] ? RuneType.seal : level.nodes[i].type;
  bool isSealAt(int i) => typeOf(i) == RuneType.seal;
  bool isCurseLikeAt(int i) => typeOf(i) == RuneType.curse || typeOf(i) == RuneType.shield;

  int _edgeBetween(int a, int b) {
    for (final k in inc[a]) {
      if (level.edges[k].touches(b)) return k;
    }
    return -1;
  }

  void _emitFrom(int i, bool curse, int exceptEdge) {
    for (final k in inc[i]) {
      if (cut[k] || k == exceptEdge) continue;
      final ed = level.edges[k];
      if (ed.directed && ed.a != i) continue; // 한 방향 선: 역류 불가
      final to = ed.other(i);
      final toType = typeOf(to);
      if (!curse && toType == RuneType.seal && broken[to]) continue;
      if (curse && toType != RuneType.seal) continue; // 굴절 힘은 봉인 룬에만 작용
      if (level.nodes[to].isInert) continue; // 수호·정화 룬은 힘을 받지 않는다
      queue.add(EnergyEvent(
        t: now + len[k],
        start: now,
        from: i,
        to: to,
        edge: k,
        curse: curse,
        seq: _seq++,
      ));
    }
  }

  void _hit(int i, bool curse, int viaEdge) {
    final node = level.nodes[i];
    if (node.isInert) return;
    if (!curse && shell[i] > 0) {
      shell[i]--;
      fx?.onShellAbsorb(i);
      return;
    }
    switch (typeOf(i)) {
      case RuneType.seal:
        if (curse) {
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
          _emitFrom(i, false, -1);
        } else {
          fx?.onRing(i);
        }
      case RuneType.curse:
        if (!curse) _fail(i);
      case RuneType.shield:
        if (curse) return;
        if (sh[i] > 0) {
          sh[i]--;
          fx?.onAbsorb(i);
        } else {
          _fail(i);
        }
      case RuneType.deflect:
        if (curse || sh[i] <= 0) return;
        sh[i]--;
        fx?.onDeflect(i);
        _emitFrom(i, true, viaEdge);
      case RuneType.warden:
      case RuneType.purifier:
        break;
    }
  }

  void _fail(int i) {
    failed = true;
    queue.clear();
    fx?.onFail(i);
  }

  /// 룬을 직접 누른다. 탭이 소모됐으면 true.
  bool tap(int i) {
    if (isCurseLikeAt(i)) {
      _fail(i);
      return true;
    }
    if (typeOf(i) == RuneType.deflect || level.nodes[i].isInert || broken[i]) return false;
    _hit(i, false, -1);
    return true;
  }

  /// 룬 i에 보호막 껍데기를 한 겹 씌운다. 씌울 수 없는 곳이면 false.
  bool addShell(int i) {
    final node = level.nodes[i];
    if (node.isInert || (isSealAt(i) && broken[i]) || shell[i] >= 3) return false;
    shell[i]++;
    return true;
  }

  /// 선을 끊는다. 붉은 선은 끊을 수 없다.
  bool cutEdge(int k) {
    if (cursed[k]) return false;
    cut[k] = true;
    queue.removeWhere((ev) => ev.edge == k && !ev.isWalk);
    return true;
  }

  // ── 정화 룬 ──
  /// 정화 룬 [p]를 출발시킨다. [explode]는 터질 경로 순번(-1이면 끝에서). 출발할 수 없으면 false.
  bool launch(int p, [int explode = -1]) {
    final node = level.nodes[p];
    if (!node.isPurifier || spent[p] || walkTarget[p] >= 0 || node.path.isEmpty) return false;
    explodeAt[p] = explode < 0 || explode >= node.path.length ? node.path.length - 1 : explode;
    _walkStep(p, p, 0);
    return true;
  }

  /// 정화 룬 [p]를 경로 순번 [at]에서 바로 터뜨린다(게임의 끌기 입력).
  /// 걷지 않을 뿐 [launch]로 보내 끝까지 걸린 것과 결과가 같다.
  bool purifyAt(int p, int at) {
    final node = level.nodes[p];
    if (!node.isPurifier || spent[p] || walkTarget[p] >= 0 || at < 0 || at >= node.path.length) return false;
    explodeAt[p] = at;
    var from = p;
    for (var i = 0; i <= at; i++) {
      // 경로가 선을 따르지 않으면(데이터 오류) 걸음과 마찬가지로 그 자리에서 터진다
      if (_edgeBetween(from, node.path[i]) < 0) break;
      from = node.path[i];
    }
    _explode(p, from);
    return true;
  }

  /// 걷는 중인 정화 룬 [p]를 다음 룬에 닿는 순간 터지게 한다.
  bool explodeNext(int p) {
    if (walkTarget[p] < 0 || spent[p]) return false;
    explodeAt[p] = walkTarget[p];
    return true;
  }

  void _walkStep(int p, int from, int idx) {
    final path = level.nodes[p].path;
    final to = path[idx];
    final k = _edgeBetween(from, to);
    walkTarget[p] = idx;
    if (k < 0) {
      // 경로가 선을 따르지 않으면(데이터 오류) 그 자리에서 터진다
      _explode(p, from);
      return;
    }
    queue.add(EnergyEvent(t: now + len[k], start: now, from: from, to: to, edge: k, curse: false, seq: _seq++, walker: p));
  }

  void _arriveWalk(EnergyEvent ev) {
    final p = ev.walker;
    final idx = walkTarget[p];
    final path = level.nodes[p].path;
    if (idx >= explodeAt[p] || idx >= path.length - 1) {
      _explode(p, ev.to);
    } else {
      _walkStep(p, ev.to, idx + 1);
    }
  }

  /// [at]에 닿은 붉은 선과 저주 룬을 정화한다. 저주는 고리 1겹의 봉인 룬이 된다.
  void _explode(int p, int at) {
    spent[p] = true;
    walkTarget[p] = -1;
    final edges = <int>[], nodes = <int>[];
    for (final k in inc[at]) {
      if (cursed[k]) {
        cursed[k] = false;
        edges.add(k);
      }
      final o = level.edges[k].other(at);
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
    fx?.onPurify(p, at, edges, nodes);
  }

  /// [until] 시각까지의 이벤트를 순서대로 처리한다. double.infinity면 전부.
  void step(double until) {
    var guard = 0;
    while (!failed) {
      if (++guard > 5000) {
        _fail(-1);
        break;
      }
      var m = -1;
      for (var j = 0; j < queue.length; j++) {
        final ev = queue[j];
        if (ev.t > until) continue;
        if (m < 0 ||
            ev.t < queue[m].t ||
            (ev.t == queue[m].t && ev.seq < queue[m].seq)) {
          m = j;
        }
      }
      if (m < 0) break;
      final ev = queue.removeAt(m);
      now = ev.t;
      if (ev.isWalk) {
        _arriveWalk(ev);
      } else if (cursed[ev.edge]) {
        _fail(-1); // 붉은 선에 닿은 힘
      } else {
        _hit(ev.to, ev.curse, ev.edge);
      }
    }
    if (until.isFinite && until > now) now = until;
  }

  bool get solved {
    if (failed || queue.isNotEmpty) return false;
    for (var i = 0; i < level.nodes.length; i++) {
      if (isSealAt(i) && !broken[i]) return false;
    }
    return true;
  }
}
