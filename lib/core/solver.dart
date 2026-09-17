/// 솔버. 최소 탭 수를 먼저, 그 안에서 최소 끊기 수를 찾는다.
/// World를 그대로 돌려보므로 게임 화면과 결과가 항상 일치한다.
library;

import 'level.dart';
import 'world.dart';

class Solution {
  final int taps;
  final int cuts;
  final List<int> cutSet;
  final List<int> tapOrder;
  const Solution(this.taps, this.cuts, this.cutSet, this.tapOrder);

  @override
  String toString() => 'taps=$taps cuts=$cuts cutSet=$cutSet order=$tapOrder';
}

/// [maxTaps]·[maxCuts] 안에서 해를 찾는다. [budget]은 시뮬레이션 횟수 상한(없으면 null 반환).
Solution? solveLevel(Level level, int maxTaps, int maxCuts, [int budget = 200000]) {
  final n = level.nodes;
  final seals = <int>[];
  for (var i = 0; i < n.length; i++) {
    if (n[i].isSeal) seals.add(i);
  }

  // 끊을 후보: 특수 룬이 걸린 선. 저주에서 나가는 한 방향 선은 무해하므로 제외.
  final cands = <int>[];
  for (var k = 0; k < level.edges.length; k++) {
    final ed = level.edges[k];
    final na = n[ed.a], nb = n[ed.b];
    if (na.isSeal && nb.isSeal) continue;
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
  // 길이 → 사전순. List.sort는 안정 정렬이 아니므로 동률 순서를 명시해 결과를 고정한다.
  subsets.sort((x, y) {
    if (x.length != y.length) return x.length.compareTo(y.length);
    for (var i = 0; i < x.length; i++) {
      if (x[i] != y[i]) return x[i].compareTo(y[i]);
    }
    return 0;
  });

  var used = 0;
  bool test(List<int> cutSet, List<int> taps) {
    used++;
    final w = World(level);
    for (final k in cutSet) {
      w.cut[k] = true;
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
    for (final cs in subsets) {
      final cur = <int>[];
      List<int>? found;
      void rec(int start) {
        if (found != null || used > budget) return;
        if (cur.length == k) {
          if (test(cs, cur)) found = List.of(cur);
          return;
        }
        for (var i = start; i < seals.length && found == null; i++) {
          cur.add(seals[i]);
          rec(i); // 같은 룬을 여러 번 누르는 것도 허용 (고리)
          cur.removeLast();
        }
      }

      rec(0);
      if (found != null) return Solution(k, cs.length, cs, found!);
      if (used > budget) return null;
    }
  }
  return null;
}
