/// 절차적 레벨 생성(데일리용). 같은 시드면 같은 레벨이 나온다.
/// 캠페인 판은 여기서 만들지 않는다: tools/levelgen 이 미리 구워 lib/levels/campaign_data.dart 에 넣는다.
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
      plan: Plan(cuts: res.cutSet, shells: res.shellSet, taps: res.tapOrder),
    );
  }
  return null;
}
