/// V2 힌트 엔진. 화면은 [findHint]를 격리(compute)에서 부르고, 결과 [Move]를 3단계로 보여 준다:
/// ① 행동의 종류(끊기·잇기·껍데기·정화, 준비가 끝났으면 해방) → ② 정답이 속한 대칭 자리들 → ③ 정확한 한 수.
///
/// 순서: 저장된 풀이([Level.plan])에서 이미 둔 준비 동작을 뺀 나머지를 지금 상태에 두고 해방해 본다 → 풀리면 그 다음 수(즉시).
/// 아니면(풀이에서 벗어났으면) 지금 준비 상태에서 남은 예산으로 다시 푼다. 해가 없으면 막힘/모름.
/// 막혔으면 이미 둔 준비 동작 가운데 무엇을 되돌리면 다시 풀리는지 찾아 같이 돌려준다([HintResult.undo]).
library;

import 'level.dart';
import 'solver.dart';
import 'world.dart';

enum MoveKind { cut, link, shell, launch, release }

class Move {
  final MoveKind kind;

  /// cut: 선 인덱스, link: 점선 자리 인덱스, shell: 룬 인덱스, launch: 정화 룬 인덱스, release: 기원 룬 인덱스.
  final int index;

  /// launch: 구슬을 놓을 경로 순번.
  final int arg;
  const Move(this.kind, this.index, [this.arg = 0]);

  @override
  bool operator ==(Object other) => other is Move && other.kind == kind && other.index == index && other.arg == arg;

  @override
  int get hashCode => Object.hash(kind, index, arg);

  @override
  String toString() => 'Move(${kind.name}, $index${kind == MoveKind.launch ? ', $arg' : ''})';
}

enum HintStatus {
  move,

  /// 지금 준비 상태에서는 남은 예산으로 풀 수 없다 (끝까지 찾아봄). [HintResult.undo]가 있으면 그 수를 되돌리면 풀린다.
  deadEnd,

  /// 예산 안에 계산을 끝내지 못했다.
  unknown,
}

class HintResult {
  final HintStatus status;
  final Move? move;

  /// 저장된 풀이를 따라가 구한 수인가.
  final bool fromPlan;

  /// 막힘([HintStatus.deadEnd])일 때: 되돌리면 다시 풀 수 있게 되는, 이미 둔 준비 동작 하나.
  /// cut = 끊은 선, link = 이은 점선 자리, shell = 껍데기를 쓴 룬, launch = 구슬을 내보낸 정화 룬. 못 찾았으면 null.
  final Move? undo;
  const HintResult(this.status, [this.move, this.fromPlan = false, this.undo]);
}

/// 힌트 계산에 필요한 현재 준비 상태. 격리로 넘길 수 있게 단순한 값만 담는다.
class HintQuery {
  final Level level;
  final List<bool> cut, off;
  final List<int> shell, drop;

  /// 남은 예산.
  final int cuts, links, shells;
  final int budget;

  HintQuery({required World world, required this.cuts, required this.links, required this.shells, this.budget = 600000})
      : level = world.level,
        cut = List.of(world.cut),
        off = List.of(world.off),
        shell = List.of(world.shell),
        drop = List.of(world.drop);

  World toWorld() {
    final w = World(level);
    for (var k = 0; k < cut.length; k++) {
      w.cut[k] = cut[k];
      w.off[k] = off[k];
    }
    for (var i = 0; i < shell.length; i++) {
      w.shell[i] = shell[i];
      w.drop[i] = drop[i];
    }
    return w;
  }
}

/// 남은 준비 동작에서 먼저 보여 줄 한 수: 끊기 → 잇기 → 껍데기 → 정화. 없으면 해방.
/// 저주에 닿은 선을 끊거나 저주에 껍데기를 씌우는 수는 맨 뒤로 미룬다 — 막힌 사람도 이미 아는 수라,
/// 그것부터 보여 주면 힌트를 끝까지 써도 풀이의 핵심(어느 길목을 끊고 어디를 잇는가)을 못 얻는다.
Move _first(Level level, List<int> cuts, List<int> links, List<int> shells, List<int> launches) {
  final n = level.nodes;
  bool dangerLine(int k) => n[level.edges[k].a].isCurseLike || n[level.edges[k].b].isCurseLike;
  for (final k in cuts) {
    if (!dangerLine(k)) return Move(MoveKind.cut, k);
  }
  if (links.isNotEmpty) return Move(MoveKind.link, links.first);
  for (final i in shells) {
    if (!n[i].isCurseLike) return Move(MoveKind.shell, i);
  }
  if (launches.length >= 2) return Move(MoveKind.launch, launches[0], launches[1]);
  if (cuts.isNotEmpty) return Move(MoveKind.cut, cuts.first);
  if (shells.isNotEmpty) return Move(MoveKind.shell, shells.first);
  return Move(MoveKind.release, level.sources.first);
}

/// [done]이 [all]의 부분 중복집합이면 나머지, 아니면 null.
List<int>? _minus(List<int> all, List<int> done) {
  final rest = List.of(all);
  for (final d in done) {
    if (!rest.remove(d)) return null;
  }
  return rest;
}

/// 저장된 풀이의 나머지가 지금도 통하는지 재생해 본다. 통하면 다음 수, 아니면 null.
Move? followPlan(HintQuery q) {
  final plan = q.level.plan;
  if (plan == null) return null;
  final base = q.level.edges.length;
  final doneCuts = [for (var k = 0; k < base; k++) if (q.cut[k]) k];
  final doneLinks = [for (var j = 0; j < q.level.slots.length; j++) if (!q.off[base + j]) j];
  final doneShells = [for (var i = 0; i < q.shell.length; i++) for (var s = 0; s < q.shell[i]; s++) i];
  final restCuts = _minus(plan.cuts, doneCuts);
  final restLinks = _minus(plan.links, doneLinks);
  final restShells = _minus(plan.shells, doneShells);
  if (restCuts == null || restLinks == null || restShells == null) return null;
  // 정화: 놓은 구슬은 풀이와 같은 자리여야 한다
  final restLaunches = <int>[];
  final planned = <int, int>{for (var j = 0; j + 1 < plan.launches.length; j += 2) plan.launches[j]: plan.launches[j + 1]};
  for (var p = 0; p < q.drop.length; p++) {
    if (q.drop[p] >= 0 && planned[p] != q.drop[p]) return null;
  }
  planned.forEach((p, at) {
    if (q.drop[p] < 0) restLaunches.addAll([p, at]);
  });
  if (restCuts.length > q.cuts || restLinks.length > q.links || restShells.length > q.shells) return null;
  if (!tryPrep(q.toWorld(), restCuts, restLinks, restShells, restLaunches)) return null;
  return _first(q.level, restCuts, restLinks, restShells, restLaunches);
}

/// 전체 절차. 최상위 함수라 `compute(findHint, query)`로 격리에서 돌릴 수 있다.
HintResult findHint(HintQuery q) {
  final planned = followPlan(q);
  if (planned != null) return HintResult(HintStatus.move, planned, true);
  final stats = SolveStats();
  final s = solveFrom(q.toWorld(), maxCuts: q.cuts, maxLinks: q.links, maxShells: q.shells, budget: q.budget, stats: stats);
  if (s != null) return HintResult(HintStatus.move, _first(q.level, s.cuts, s.links, s.shells, s.launches));
  if (stats.exhausted) return const HintResult(HintStatus.unknown);
  return HintResult(HintStatus.deadEnd, null, false, findUndo(q, budget: q.budget - stats.used));
}

/// 막힌 상태에서 되돌릴 수: 이미 둔 준비 동작을 적게 되돌리는 쪽부터(하나 → 둘 → …) 빼 보고, 남은 예산으로 풀리면 그 가운데 첫 수.
/// 여러 개를 되돌려야 하면 하나씩 알려 준다(되돌린 뒤 다시 힌트를 누르면 다음 것). [budget] 안에 못 찾으면 null.
Move? findUndo(HintQuery q, {int? budget}) {
  final base = q.level.edges.length;
  final done = <Move>[
    for (var k = 0; k < base; k++)
      if (q.cut[k]) Move(MoveKind.cut, k),
    for (var j = 0; j < q.level.slots.length; j++)
      if (!q.off[base + j]) Move(MoveKind.link, j),
    for (var i = 0; i < q.shell.length; i++)
      for (var s = 0; s < q.shell[i]; s++) Move(MoveKind.shell, i),
    for (var p = 0; p < q.drop.length; p++)
      if (q.drop[p] >= 0) Move(MoveKind.launch, p),
  ];
  var left = budget ?? q.budget;
  for (var size = 1; size <= done.length; size++) {
    for (final pick in _subsets(done.length, size)) {
      final w = q.toWorld();
      var cuts = q.cuts, links = q.links, shells = q.shells;
      for (final x in pick) {
        final m = done[x];
        switch (m.kind) {
          case MoveKind.cut:
            w.cut[m.index] = false;
            cuts++;
          case MoveKind.link:
            w.off[base + m.index] = true;
            links++;
          case MoveKind.shell:
            w.shell[m.index]--;
            shells++;
          case MoveKind.launch:
            w.drop[m.index] = -1;
          case MoveKind.release:
            break;
        }
      }
      if (left <= 0) return null;
      final stats = SolveStats();
      final s = solveFrom(w, maxCuts: cuts, maxLinks: links, maxShells: shells, budget: left, stats: stats);
      if (s != null) return done[pick.first];
      if (stats.exhausted) return null;
      left -= stats.used;
    }
  }
  return null;
}

/// 0..n-1 에서 k개를 고르는 조합(사전순).
Iterable<List<int>> _subsets(int n, int k) sync* {
  final idx = List<int>.generate(k, (i) => i);
  while (true) {
    yield List.of(idx);
    var j = k - 1;
    while (j >= 0 && idx[j] == n - k + j) {
      j--;
    }
    if (j < 0) return;
    idx[j]++;
    for (var i = j + 1; i < k; i++) {
      idx[i] = idx[i - 1] + 1;
    }
  }
}
