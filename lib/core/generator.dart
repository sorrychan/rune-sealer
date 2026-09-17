/// 절차적 레벨 생성. 같은 시드면 같은 레벨이 나오므로 데일리 퍼즐에 쓸 수 있다.
/// 연결 그래프만 채택하고, 솔버로 풀이 가능·최소 해를 확정한 뒤 반환한다.
library;

import 'dart:math' as math;

import 'level.dart';
import 'solver.dart';

/// FNV-1a 32bit
int hashString(String str) {
  var h = 2166136261;
  for (final code in str.codeUnits) {
    h ^= code;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  return h;
}

/// mulberry32. 결정론 난수.
class Mulberry32 {
  int _a;
  Mulberry32(int seed) : _a = seed & 0xFFFFFFFF;

  static int _imul(int a, int b) => ((a & 0xFFFFFFFF) * (b & 0xFFFFFFFF)) & 0xFFFFFFFF;

  double next() {
    _a = (_a + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _a;
    t = _imul(t ^ (t >>> 15), 1 | t);
    t = ((t + _imul(t ^ (t >>> 7), 61 | t)) ^ t) & 0xFFFFFFFF;
    return ((t ^ (t >>> 14)) & 0xFFFFFFFF) / 4294967296;
  }

  int nextInt(int n) => (next() * n).floor();
}

/// 선분 교차. 교차하면 첫 선분 위 매개변수 t(0~1), 아니면 null.
double? segCross(double ax, double ay, double bx, double by, double cx, double cy, double dx, double dy) {
  final d = (bx - ax) * (dy - cy) - (by - ay) * (dx - cx);
  if (d.abs() < 1e-9) return null;
  final t = ((cx - ax) * (dy - cy) - (cy - ay) * (dx - cx)) / d;
  final u = ((cx - ax) * (by - ay) - (cy - ay) * (bx - ax)) / d;
  return (t > 0 && t < 1 && u > 0 && u < 1) ? t : null;
}

double distToSeg(double qx, double qy, double ax, double ay, double bx, double by) {
  final dx = bx - ax, dy = by - ay, l = dx * dx + dy * dy;
  var t = l == 0 ? 0.0 : ((qx - ax) * dx + (qy - ay) * dy) / l;
  t = t.clamp(0.0, 1.0);
  final px = ax + dx * t, py = ay + dy * t;
  return math.sqrt((qx - px) * (qx - px) + (qy - py) * (qy - py));
}

bool _connected(int n, List<Edge> edges) {
  final adj = List.generate(n, (_) => <int>[]);
  for (final ed in edges) {
    adj[ed.a].add(ed.b);
    adj[ed.b].add(ed.a);
  }
  final seen = <int>{0};
  final stack = <int>[0];
  while (stack.isNotEmpty) {
    for (final j in adj[stack.removeLast()]) {
      if (seen.add(j)) stack.add(j);
    }
  }
  return seen.length == n;
}

/// 룬을 흩뿌리고 가까운 쌍부터 교차 없이 잇는다. 연결 그래프가 아니면 null.
/// 난수 소비 순서가 데일리 시드 결과를 결정하므로 호출 순서를 바꾸지 말 것.
(List<RuneNode>, List<Edge>, List<int>)? _buildGraph(Mulberry32 r, int count) {
  final nodes = <RuneNode>[];
  var guard = 0;
  while (nodes.length < count && guard++ < 600) {
    final x = 0.12 + r.next() * 0.76, y = 0.12 + r.next() * 0.76;
    final far = nodes.every((o) {
      final dx = o.x - x, dy = o.y - y;
      return math.sqrt(dx * dx + dy * dy) > 0.22;
    });
    if (far) nodes.add(RuneNode(x, y));
  }
  if (nodes.length < count) return null;

  // 가까운 쌍부터 교차 없이, 다른 룬을 스치지 않게 연결
  final pairs = <List<num>>[];
  for (var i = 0; i < count; i++) {
    for (var j = i + 1; j < count; j++) {
      final dx = nodes[i].x - nodes[j].x, dy = nodes[i].y - nodes[j].y;
      pairs.add([i, j, math.sqrt(dx * dx + dy * dy)]);
    }
  }
  pairs.sort((p, q) => (p[2] as double).compareTo(q[2] as double));
  final edges = <Edge>[];
  final deg = List<int>.filled(count, 0);
  for (final p in pairs) {
    final ia = p[0] as int, ib = p[1] as int, dd = p[2] as double;
    if (dd > 0.48 || deg[ia] >= 3 || deg[ib] >= 3) continue;
    if (deg[ia] > 0 && deg[ib] > 0 && r.next() < 0.3) continue;
    final na = nodes[ia], nb = nodes[ib];
    final crosses = edges.any((ed) {
      if (ed.touches(ia) || ed.touches(ib)) return false;
      final np = nodes[ed.a], nq = nodes[ed.b];
      return segCross(na.x, na.y, nb.x, nb.y, np.x, np.y, nq.x, nq.y) != null;
    });
    if (crosses) continue;
    var grazes = false;
    for (var k = 0; k < count; k++) {
      if (k == ia || k == ib) continue;
      if (distToSeg(nodes[k].x, nodes[k].y, na.x, na.y, nb.x, nb.y) < 0.08) {
        grazes = true;
        break;
      }
    }
    if (grazes) continue;
    edges.add(Edge(ia, ib));
    deg[ia]++;
    deg[ib]++;
  }
  if (!_connected(count, edges)) return null;
  return (nodes, edges, deg);
}

/// [depth]가 커질수록 룬 수·고리·특수 룬 종류가 늘어난다.
Level? generateLevel(String seed, int depth) {
  final r = Mulberry32(hashString(seed));
  for (var attempt = 0; attempt < 120; attempt++) {
    final count = 5 + math.min<int>(3, depth ~/ 2) + r.nextInt(2);
    final g = _buildGraph(r, count);
    if (g == null) continue;
    final nodes = g.$1;
    var edges = g.$2;
    final deg = g.$3;

    // 특수 룬 배치 (깊이에 따라 종류 해금)
    final pool = <RuneType>[RuneType.curse];
    if (depth >= 3) pool.add(RuneType.shield);
    if (depth >= 5) pool.add(RuneType.deflect);
    final nSpecial = 1 + (depth >= 2 && r.next() < 0.5 ? 1 : 0);
    for (var k = 0; k < nSpecial; k++) {
      final type = pool[r.nextInt(pool.length)];
      final cand = <int>[];
      for (var i = 0; i < count; i++) {
        if (!nodes[i].isSeal) continue;
        if (deg[i] < (type == RuneType.deflect ? 2 : 1)) continue;
        final nearSpecial = edges.any((ed) => ed.touches(i) && !nodes[ed.other(i)].isSeal);
        if (!nearSpecial) cand.add(i);
      }
      if (cand.isEmpty) continue;
      final i = cand[r.nextInt(cand.length)];
      nodes[i] = nodes[i].copyWith(type: type, shield: 1);
    }
    if (nodes.where((o) => o.isSeal).length < 4) continue;

    // 방향 부여
    if (depth >= 2) {
      edges = edges.map((ed) {
        final na = nodes[ed.a], nb = nodes[ed.b];
        final sa = !na.isSeal, sb = !nb.isSeal;
        Edge toward(bool toB) => toB ? Edge(ed.a, ed.b, directed: true) : Edge(ed.b, ed.a, directed: true);
        if ((sa || sb) && (na.type == RuneType.deflect || nb.type == RuneType.deflect)) {
          return r.next() < 0.25 ? toward(sb) : ed;
        }
        if (sa || sb) {
          if (r.next() < 0.3) return r.next() < 0.7 ? toward(sb) : toward(sa);
          return ed;
        }
        return r.next() < 0.35 ? toward(r.next() < 0.5) : ed;
      }).toList();
    }

    // 봉인 고리
    for (var i = 0; i < count; i++) {
      if (!nodes[i].isSeal) continue;
      final v = r.next();
      final hp = v < 0.08 + depth * 0.015 ? 3 : (v < 0.4 ? 2 : 1);
      nodes[i] = nodes[i].copyWith(hp: hp);
    }

    final draft = Level(nodes: nodes, edges: edges, taps: 0, cuts: 0);
    final res = solveLevel(draft, 4, 3, 6000);
    if (res == null) continue;
    if (res.taps == 1 && res.cuts == 0) continue;
    if (res.taps + res.cuts < 2 + math.min(2, depth ~/ 3)) continue;
    return Level(
      nodes: nodes,
      edges: edges,
      taps: res.taps,
      cuts: res.cuts,
      hint: res.cuts > 0 ? Hint(cut: res.cutSet[0]) : Hint(tap: res.tapOrder[0]),
    );
  }
  return null;
}

/// 캠페인 판 하나의 생성 조건. 챕터가 허용한 규칙만 나오도록 [specials]·[dir]·고리 확률로 제한한다.
class GenSpec {
  final int minNodes, maxNodes;

  /// 특수 룬 슬롯. 슬롯마다 후보 중 하나를 골라 반드시 배치한다.
  final List<List<RuneType>> specials;

  /// 봉인 고리 확률 (2겹, 3겹).
  final double hp2, hp3;

  /// 봉인 룬끼리 이은 선이 한 방향이 될 확률. 0이면 흐르는 선 없음.
  final double dir;

  /// 최소 해(탭+끊기) 허용 범위.
  final int minMoves, maxMoves;
  final int minCuts;
  final int minSeals;

  /// 솔버에 허용하는 끊기·보호막 상한과 보호막 하한. 보호막 챕터는 끊기를 줄여야 껍데기가 의미를 갖는다.
  final int cutCap, shellCap, minShells;

  /// 봉인 고리 총합 하한 (섞기 구간에서 고리가 실제로 나오게 한다).
  final int minRings;

  /// [difficultyOf] 허용 범위. 구간 안에서 난이도가 계단처럼 오르도록 판마다 창을 준다.
  final double minScore, maxScore;

  const GenSpec({
    required this.minNodes,
    required this.maxNodes,
    this.specials = const [],
    this.hp2 = 0,
    this.hp3 = 0,
    this.dir = 0,
    required this.minMoves,
    required this.maxMoves,
    this.minCuts = 0,
    this.minSeals = 4,
    this.cutCap = 3,
    this.shellCap = 0,
    this.minShells = 0,
    this.minRings = 0,
    this.minScore = 0,
    this.maxScore = 99,
  });
}

/// [spec] 조건을 만족하는 레벨을 시드에서 결정론적으로 만든다. 못 찾으면 null.
Level? generateFromSpec(String seed, GenSpec spec) {
  final r = Mulberry32(hashString(seed));
  attempts:
  for (var attempt = 0; attempt < 160; attempt++) {
    final count = spec.minNodes + r.nextInt(spec.maxNodes - spec.minNodes + 1);
    final g = _buildGraph(r, count);
    if (g == null) continue;
    final nodes = g.$1;
    var edges = g.$2;
    final deg = g.$3;

    for (final slot in spec.specials) {
      final type = slot[r.nextInt(slot.length)];
      final cand = <int>[];
      for (var i = 0; i < count; i++) {
        if (!nodes[i].isSeal) continue;
        if (deg[i] < (type == RuneType.deflect ? 2 : 1)) continue;
        final nearSpecial = edges.any((ed) => ed.touches(i) && !nodes[ed.other(i)].isSeal);
        if (!nearSpecial) cand.add(i);
      }
      if (cand.isEmpty) continue attempts;
      final i = cand[r.nextInt(cand.length)];
      nodes[i] = nodes[i].copyWith(type: type, shield: 1);
    }
    if (nodes.where((o) => o.isSeal).length < spec.minSeals) continue;

    if (spec.dir > 0) {
      edges = edges.map((ed) {
        final na = nodes[ed.a], nb = nodes[ed.b];
        final sa = !na.isSeal, sb = !nb.isSeal;
        Edge toward(bool toB) => toB ? Edge(ed.a, ed.b, directed: true) : Edge(ed.b, ed.a, directed: true);
        if ((sa || sb) && (na.type == RuneType.deflect || nb.type == RuneType.deflect)) {
          return r.next() < 0.25 ? toward(sb) : ed;
        }
        if (sa || sb) {
          if (r.next() < 0.3) return r.next() < 0.7 ? toward(sb) : toward(sa);
          return ed;
        }
        return r.next() < spec.dir ? toward(r.next() < 0.5) : ed;
      }).toList();
      if (!edges.any((ed) => ed.directed)) continue;
    }

    if (spec.hp2 > 0 || spec.hp3 > 0) {
      for (var i = 0; i < count; i++) {
        if (!nodes[i].isSeal) continue;
        final v = r.next();
        final hp = v < spec.hp3 ? 3 : (v < spec.hp3 + spec.hp2 ? 2 : 1);
        nodes[i] = nodes[i].copyWith(hp: hp);
      }
    }

    final draft = Level(nodes: nodes, edges: edges, taps: 0, cuts: 0);
    final res = solveLevel(draft, 4, spec.cutCap, spec.shellCap == 0 ? 6000 : 30000, spec.shellCap);
    if (res == null) continue;
    final moves = res.taps + res.cuts + res.shells;
    if (moves < spec.minMoves || moves > spec.maxMoves || res.cuts < spec.minCuts) continue;
    if (res.shells < spec.minShells) continue;
    final level = Level(
      nodes: nodes,
      edges: edges,
      taps: res.taps,
      cuts: res.cuts,
      shells: res.shells,
      hint: res.shells > 0
          ? Hint(shell: res.shellSet[0])
          : (res.cuts > 0 ? Hint(cut: res.cutSet[0]) : Hint(tap: res.tapOrder[0])),
    );
    if (ringCount(level) < spec.minRings) continue;
    final score = difficultyOf(level);
    if (score < spec.minScore || score > spec.maxScore) continue;
    return level;
  }
  return null;
}

/// 봉인 고리 총합 (기본 1겹을 뺀 추가 겹 수).
int ringCount(Level level) => level.nodes.where((o) => o.isSeal).fold(0, (a, o) => a + o.hp - 1);

/// 판 난이도 지표. 탭+끊기, 룬 수, 특수 룬 수, 고리 수, 흐르는 선 수를 하나로 합친다.
/// 절대값보다 "구간 안에서 급격히 뛰지 않는가"를 보는 용도 (test/campaign_test.dart).
double difficultyOf(Level level) {
  final n = level.nodes;
  final specials = n.where((o) => !o.isSeal && !o.isWarden).length;
  final directed = level.edges.where((ed) => ed.directed).length;
  return level.taps +
      level.cuts +
      level.shells +
      0.5 * math.max(0, n.length - 5) +
      specials +
      0.5 * ringCount(level) +
      0.25 * math.min(4, directed);
}
