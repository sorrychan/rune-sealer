/// 솔버. 최소 탭 수를 먼저, 그 안에서 최소 끊기 수를 찾는다.
/// World를 그대로 돌려보므로 게임 화면과 결과가 항상 일치한다.
library;

import 'level.dart';
import 'world.dart';

/// 해가 없을 때 그 이유를 구분하기 위한 출력값.
class SolveStats {
  /// true면 예산을 다 써서 멈춘 것이다 (해가 없다는 뜻이 아니다).
  bool exhausted = false;
}

class Solution {
  final int taps;
  final int cuts;
  final List<int> cutSet;
  final List<int> tapOrder;

  /// 보호막을 씌운 룬 (같은 룬이 여러 번 나오면 여러 겹).
  final List<int> shellSet;

  /// 정화 룬 출발 [룬, 터지는 순번, …] (Plan.launches와 같은 꼴).
  final List<int> launches;
  const Solution(this.taps, this.cuts, this.cutSet, this.tapOrder, [this.shellSet = const [], this.launches = const []]);

  int get shells => shellSet.length;
  int get launchCount => launches.length ~/ 2;

  @override
  String toString() => 'taps=$taps cuts=$cuts cutSet=$cutSet shells=$shellSet launches=$launches order=$tapOrder';
}

/// [maxTaps]·[maxCuts]·[maxShells] 안에서 해를 찾는다. [budget]은 시뮬레이션 횟수 상한(넘으면 null).
Solution? solveLevel(Level level, int maxTaps, int maxCuts, [int budget = 200000, int maxShells = 0]) =>
    solveFrom(World(level), maxTaps, maxCuts, budget, maxShells);

/// [base] 상태(이미 깨진 룬, 남은 고리, 끊긴 선, 씌운 보호막)에서 이어서 푸는 해를 찾는다.
/// [base]에는 이동 중인 힘이 없어야 한다. 새 판이면 [solveLevel]과 결과·탐색 순서가 같다.
Solution? solveFrom(World base, int maxTaps, int maxCuts, [int budget = 200000, int maxShells = 0, SolveStats? stats]) {
  final level = base.level;
  final n = level.nodes;
  // 누를 후보: 봉인 룬. 정화 룬이 있는 판에서는 정화되면 봉인 룬이 되는 저주 룬도 포함한다.
  // (저주를 그대로 누르면 실패라 바로 걸러진다)
  final hasPurifier = n.any((o) => o.isPurifier);
  final seals = <int>[];
  for (var i = 0; i < n.length; i++) {
    if (n[i].isSeal || (hasPurifier && n[i].isCurseLike)) seals.add(i);
  }

  // 끊을 후보: 특수 룬이 걸린 선. 저주에서 나가는 한 방향 선은 무해하므로 제외. 이미 끊긴 선·붉은 선도 제외.
  final cands = <int>[];
  for (var k = 0; k < level.edges.length; k++) {
    if (base.cut[k] || base.cursed[k]) continue;
    final ed = level.edges[k];
    final na = n[ed.a], nb = n[ed.b];
    if ((na.isSeal || na.isInert) && (nb.isSeal || nb.isInert)) continue;
    if (ed.directed && na.isCurseLike && nb.isSeal) continue;
    cands.add(k);
  }

  final subsets = <List<int>>[];
  void rs(int start, List<int> cur) {
    subsets.add(List.of(cur));
    if (cur.length >= maxCuts) return;
    for (var i = start; i < cands.length; i++) {
      cur.add(cands[i]);
      rs(i + 1, cur);
      cur.removeLast();
    }
  }

  rs(0, []);

  // 보호막을 씌울 자리: 수호·정화 룬을 뺀 모든 룬의 중복 조합 (같은 룬에 여러 겹 가능).
  final targets = <int>[];
  for (var i = 0; i < n.length; i++) {
    if (!n[i].isInert) targets.add(i);
  }
  final shellSets = <List<int>>[];
  void rsh(int start, List<int> cur) {
    shellSets.add(List.of(cur));
    if (cur.length >= maxShells) return;
    for (var i = start; i < targets.length; i++) {
      cur.add(targets[i]);
      rsh(i, cur);
      cur.removeLast();
    }
  }

  rsh(0, []);

  // 정화 룬 출발: 아직 안 쓴 정화 룬마다 (안 보냄 | 순번 0..L-1 에서 터짐). [p, j, p, j, …] 꼴.
  final purifiers = <int>[];
  for (var i = 0; i < n.length; i++) {
    if (n[i].isPurifier && !base.spent[i] && n[i].path.isNotEmpty) purifiers.add(i);
  }
  final launchSets = <List<int>>[];
  void rl(int pi, List<int> cur) {
    if (pi == purifiers.length) {
      launchSets.add(List.of(cur));
      return;
    }
    rl(pi + 1, cur);
    final p = purifiers[pi];
    for (var j = 0; j < n[p].path.length; j++) {
      cur.add(p);
      cur.add(j);
      rl(pi + 1, cur);
      cur.removeLast();
      cur.removeLast();
    }
  }

  rl(0, []);

  int lex(List<int> x, List<int> y) {
    if (x.length != y.length) return x.length.compareTo(y.length);
    for (var i = 0; i < x.length; i++) {
      if (x[i] != y[i]) return x[i].compareTo(y[i]);
    }
    return 0;
  }

  // 준비 동작(끊기 + 보호막 + 정화 출발) 조합. 총 개수 → 보호막 수 → 출발 수 → 각각 사전순.
  final preps = <(List<int>, List<int>, List<int>)>[
    for (final cs in subsets)
      for (final ss in shellSets)
        for (final ls in launchSets) (cs, ss, ls),
  ];
  preps.sort((p, q) {
    final tp = p.$1.length + p.$2.length + p.$3.length ~/ 2, tq = q.$1.length + q.$2.length + q.$3.length ~/ 2;
    if (tp != tq) return tp.compareTo(tq);
    if (p.$2.length != q.$2.length) return p.$2.length.compareTo(q.$2.length);
    if (p.$3.length != q.$3.length) return p.$3.length.compareTo(q.$3.length);
    var c = lex(p.$1, q.$1);
    if (c != 0) return c;
    c = lex(p.$2, q.$2);
    return c != 0 ? c : lex(p.$3, q.$3);
  });

  var used = 0;
  bool test((List<int>, List<int>, List<int>) prep, List<int> taps) {
    used++;
    final w = base.copyQuiet();
    for (final k in prep.$1) {
      w.cut[k] = true;
    }
    for (final i in prep.$2) {
      if (!w.addShell(i)) return false;
    }
    for (var j = 0; j < prep.$3.length; j += 2) {
      w.now = 0;
      if (!w.launch(prep.$3[j], prep.$3[j + 1])) return false;
      w.step(double.infinity);
      if (w.failed) return false;
    }
    for (final t in taps) {
      w.now = 0;
      if (!w.tap(t)) return false;
      w.step(double.infinity);
      if (w.failed) return false;
    }
    return w.solved;
  }

  for (var k = 1; k <= maxTaps; k++) {
    for (final prep in preps) {
      final cur = <int>[];
      List<int>? found;
      void rec(int start) {
        if (found != null || used > budget) return;
        if (cur.length == k) {
          if (test(prep, cur)) found = List.of(cur);
          return;
        }
        for (var i = start; i < seals.length && found == null; i++) {
          cur.add(seals[i]);
          rec(i); // 같은 룬을 여러 번 누르는 것도 허용 (고리)
          cur.removeLast();
        }
      }

      rec(0);
      if (found != null) return Solution(k, prep.$1.length, prep.$1, found!, prep.$2, prep.$3);
      if (used > budget) {
        stats?.exhausted = true;
        return null;
      }
    }
  }
  return null;
}
