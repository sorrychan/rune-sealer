/// V2 솔버. World를 그대로 돌려보므로 게임 화면과 결과가 항상 일치한다.
///
/// 최소 해 = (끊기+잇기+껍데기) 총합 최소 → 껍데기 적은 쪽 → 잇기 적은 쪽 → 정화 적은 쪽 → 사전순.
/// tools/levelgen2/rs2.py 의 solve·density 와 같은 탐색 순서다(구운 풀이와 같은 해가 나온다).
library;

import 'level.dart';
import 'world.dart';

/// 해가 없을 때 그 이유를 구분하기 위한 출력값.
class SolveStats {
  /// true면 예산을 다 써서 멈춘 것이다 (해가 없다는 뜻이 아니다).
  bool exhausted = false;
  int used = 0;
}

class Solution {
  final List<int> cuts, links, shells;

  /// 정화 [룬, 경로 순번, …] (Plan.launches와 같은 꼴).
  final List<int> launches;
  const Solution(this.cuts, this.links, this.shells, this.launches);

  int get moves => cuts.length + links.length + shells.length;

  @override
  String toString() => 'cuts=$cuts links=$links shells=$shells launches=$launches';
}

/// 끊어 볼 선: 붉은 선이 아니고 힘을 나를 수 있는 처음 선 전부.
List<int> cutCandidates(World w) {
  final n = w.level.nodes;
  final out = <int>[];
  for (var k = 0; k < w.baseLines; k++) {
    final e = w.level.edges[k];
    if (e.cursed || w.cut[k]) continue;
    if (n[e.a].isInert || n[e.b].isInert) continue;
    if (e.directed && n[e.a].isNonEmitting) continue;
    if (!e.directed && n[e.a].isNonEmitting && n[e.b].isNonEmitting) continue;
    out.add(k);
  }
  return out;
}

List<int> _shellTargets(Level level) => [
      for (var i = 0; i < level.nodes.length; i++)
        if (!level.nodes[i].isInert && !level.nodes[i].isCore && !level.nodes[i].isSource) i
    ];

/// 아직 구슬을 놓지 않은 정화 룬마다 (안 놓음 | 순번 j). (길이, 사전순)으로 정렬한 [p, j, …] 목록.
List<List<int>> _launchOptions(World w) {
  final n = w.level.nodes;
  final purs = [for (var i = 0; i < n.length; i++) if (n[i].isPurifier && n[i].path.isNotEmpty && w.drop[i] < 0) i];
  var opts = <List<int>>[[]];
  for (final p in purs) {
    opts = [
      for (final o in opts) ...[
        o,
        for (var j = 0; j < n[p].path.length; j++) [...o, p, j],
      ],
    ];
  }
  opts.sort((a, b) {
    if (a.length != b.length) return a.length.compareTo(b.length);
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return 0;
  });
  return opts;
}

/// items 에서 k개 조합(사전순). [multi]면 중복 조합.
Iterable<List<int>> _combos(List<int> items, int k, {bool multi = false}) sync* {
  final n = items.length;
  if (k == 0) {
    yield const [];
    return;
  }
  if (n == 0 || (!multi && k > n)) return;
  final idx = List<int>.generate(k, (i) => multi ? 0 : i);
  while (true) {
    yield [for (final i in idx) items[i]];
    var j = k - 1;
    while (j >= 0 && idx[j] == (multi ? n - 1 : n - k + j)) {
      j--;
    }
    if (j < 0) return;
    idx[j]++;
    for (var i = j + 1; i < k; i++) {
      idx[i] = multi ? idx[j] : idx[i - 1] + 1;
    }
  }
}

/// [base]의 준비 상태에 준비 동작을 더 두고 해방해 풀리는가.
bool tryPrep(World base, List<int> cuts, List<int> links, List<int> shells, List<int> launches) {
  final w = base.copyQuiet();
  for (var j = 0; j < launches.length; j += 2) {
    if (!w.setDrop(launches[j], launches[j + 1])) return false;
  }
  for (final k in cuts) {
    if (!w.cutEdge(k)) return false;
  }
  for (final j in links) {
    if (!w.link(j)) return false;
  }
  for (final i in shells) {
    if (!w.addShell(i)) return false;
  }
  w.release();
  w.step(double.infinity);
  return w.solved;
}

/// 새 판의 최소 해. [budget]은 시뮬레이션 횟수 상한(넘으면 null, [stats]에 표시).
Solution? solveLevel(Level level, {int maxCuts = 4, int maxLinks = 2, int maxShells = 0, int budget = 2000000, SolveStats? stats}) =>
    solveFrom(World(level), maxCuts: maxCuts, maxLinks: maxLinks, maxShells: maxShells, budget: budget, stats: stats);

/// [base]의 준비 상태(이미 끊은 선, 이은 자리, 씌운 껍데기, 놓은 구슬)에서 더 둘 준비 동작의 최소 해.
/// [base]는 해방 전이어야 한다. 새 판이면 rs2.solve 와 결과·탐색 순서가 같다.
Solution? solveFrom(World base, {int maxCuts = 4, int maxLinks = 2, int maxShells = 0, int budget = 2000000, SolveStats? stats}) {
  final cands = cutCandidates(base);
  final slots = [for (var j = 0; j < base.level.slots.length; j++) if (base.off[base.baseLines + j]) j];
  final targets = _shellTargets(base.level);
  final lopts = _launchOptions(base);
  if (maxLinks > slots.length) maxLinks = slots.length;
  var used = 0;
  for (var tot = 0; tot <= maxCuts + maxLinks + maxShells; tot++) {
    for (var s = 0; s <= tot && s <= maxShells; s++) {
      for (var l = 0; l <= tot - s && l <= maxLinks; l++) {
        final c = tot - s - l;
        if (c > maxCuts) continue;
        for (final lo in lopts) {
          for (final cs in _combos(cands, c)) {
            for (final ls in _combos(slots, l)) {
              for (final ss in _combos(targets, s, multi: true)) {
                if (++used > budget) {
                  stats?.exhausted = true;
                  stats?.used = used;
                  return null;
                }
                if (tryPrep(base, cs, ls, ss, lo)) {
                  stats?.used = used;
                  return Solution(cs, ls, ss, lo);
                }
              }
            }
          }
        }
      }
    }
  }
  stats?.used = used;
  return null;
}

/// 풀이 밀도 v2: 끊기 [c]·잇기 [l]·껍데기 [s] 크기의 준비 조합 × 정화 선택 가운데 풀리는 수 / 전체 수.
({int good, int total}) density(Level level, int c, int l, int s) {
  final base = World(level);
  final cands = cutCandidates(base);
  final slots = [for (var j = 0; j < level.slots.length; j++) j];
  final targets = _shellTargets(level);
  var good = 0, total = 0;
  for (final lo in _launchOptions(base)) {
    for (final cs in _combos(cands, c)) {
      for (final ls in _combos(slots, l)) {
        for (final ss in _combos(targets, s, multi: true)) {
          total++;
          if (tryPrep(base, cs, ls, ss, lo)) good++;
        }
      }
    }
  }
  return (good: good, total: total);
}
