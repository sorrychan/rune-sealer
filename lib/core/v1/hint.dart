/// 힌트 엔진. "지금 상태에서 다음에 둘 한 수"를 구한다. Flutter 의존 없음(격리 실행 가능).
///
/// 저장된 풀이([Plan])는 여러 최소 해 가운데 하나일 뿐이라, 플레이어가 다른 수를 둔 뒤에는 그대로 쓸 수 없다.
///  1) 저장된 풀이에서 이미 둔 수를 뺀 나머지를 지금 상태에 재생해 본다. 풀리면 그 다음 수가 힌트다 (즉시).
///  2) 안 풀리면 지금 상태에서 솔버를 다시 돌린다 (큰 판은 오래 걸릴 수 있으니 격리에서).
///  3) 그래도 해가 없으면 "여기서는 더 풀 수 없다"가 힌트다.
library;

import 'level.dart';
import 'solver.dart';
import 'world.dart';

enum MoveKind { shell, cut, tap, launch }

class Move {
  final MoveKind kind;

  /// shell·tap·launch: 룬 인덱스, cut: 선 인덱스.
  final int index;

  /// launch: 터질 경로 순번.
  final int arg;
  const Move(this.kind, this.index, [this.arg = -1]);

  @override
  String toString() => arg >= 0 ? '${kind.name}#$index@$arg' : '${kind.name}#$index';
}

enum HintStatus { move, deadEnd, unknown }

class HintResult {
  final HintStatus status;
  final Move? move;

  /// 저장된 풀이를 그대로 따라간 것인가 (false면 다시 풀었다).
  final bool fromPlan;
  const HintResult(this.status, [this.move, this.fromPlan = false]);
}

/// 힌트 계산에 필요한 현재 상태. 격리로 넘길 수 있게 단순한 값만 담는다.
class HintQuery {
  final Level level;
  final List<int> hp, sh, shell, walkTarget, explodeAt;
  final List<bool> broken, cut, cursed, purified, spent;
  final int taps, cuts, shells;

  /// 이번 시도에서 이미 둔 수 (저장된 풀이와 대조용). doneLaunches는 [룬, 순번, …].
  final List<int> doneTaps, doneShells, doneLaunches;
  final int budget;

  HintQuery({
    required World world,
    required this.taps,
    required this.cuts,
    required this.shells,
    required this.doneTaps,
    required this.doneShells,
    this.doneLaunches = const [],
    this.budget = 600000,
  })  : level = world.level,
        hp = List.of(world.hp),
        sh = List.of(world.sh),
        shell = List.of(world.shell),
        broken = List.of(world.broken),
        cut = List.of(world.cut),
        cursed = List.of(world.cursed),
        purified = List.of(world.purified),
        spent = List.of(world.spent),
        walkTarget = List.of(world.walkTarget),
        explodeAt = List.of(world.explodeAt);

  World toWorld() {
    final w = World(level);
    for (var i = 0; i < hp.length; i++) {
      w.hp[i] = hp[i];
      w.sh[i] = sh[i];
      w.shell[i] = shell[i];
      w.broken[i] = broken[i];
      w.purified[i] = purified[i];
      w.spent[i] = spent[i];
      w.walkTarget[i] = walkTarget[i];
      w.explodeAt[i] = explodeAt[i];
    }
    for (var k = 0; k < cut.length; k++) {
      w.cut[k] = cut[k];
      w.cursed[k] = cursed[k];
    }
    return w;
  }
}

/// [all]에서 [done]을 한 개씩 지운 나머지. [done]에 [all]에 없는 것이 있으면 null (풀이에서 벗어났다).
List<int>? _minus(List<int> all, List<int> done) {
  final rest = List.of(all);
  for (final d in done) {
    if (!rest.remove(d)) return null;
  }
  return rest;
}

Move? _first(List<int> shells, List<int> cuts, List<int> taps, [List<int> launches = const []]) {
  if (launches.length >= 2) return Move(MoveKind.launch, launches[0], launches[1]);
  if (shells.isNotEmpty) return Move(MoveKind.shell, shells.first);
  if (cuts.isNotEmpty) return Move(MoveKind.cut, cuts.first);
  if (taps.isNotEmpty) return Move(MoveKind.tap, taps.first);
  return null;
}

/// 1단계만: 저장된 풀이의 나머지가 지금도 통하는지 재생해 본다. 통하면 다음 수, 아니면 null.
Move? followPlan(HintQuery q) {
  final plan = q.level.plan;
  if (plan == null) return null;
  final w = q.toWorld();
  // 끊은 선이 풀이 밖의 것이면 벗어난 것으로 본다 (쓸데없이 끊어 횟수가 모자랄 수 있다).
  final restCuts = <int>[];
  for (final k in plan.cuts) {
    if (!w.cut[k]) restCuts.add(k);
  }
  final restShells = _minus(plan.shells, q.doneShells);
  final restTaps = _minus(plan.taps, q.doneTaps);
  if (restShells == null || restTaps == null) return null;
  // 출발: 이미 보낸 정화 룬은 뺀다. 풀이와 다른 자리에서 터뜨렸으면 벗어난 것.
  final restLaunches = <int>[];
  for (var j = 0; j < plan.launches.length; j += 2) {
    final p = plan.launches[j], at = plan.launches[j + 1];
    var done = false;
    for (var d = 0; d < q.doneLaunches.length; d += 2) {
      if (q.doneLaunches[d] == p) {
        if (q.doneLaunches[d + 1] != at) return null;
        done = true;
      }
    }
    if (!done) restLaunches.addAll([p, at]);
  }
  if (restCuts.length > q.cuts || restShells.length > q.shells || restTaps.length > q.taps) return null;
  for (final k in restCuts) {
    w.cut[k] = true;
  }
  for (final i in restShells) {
    if (!w.addShell(i)) return null;
  }
  for (var j = 0; j < restLaunches.length; j += 2) {
    w.now = 0;
    if (!w.launch(restLaunches[j], restLaunches[j + 1])) return null;
    w.step(double.infinity);
    if (w.failed) return null;
  }
  for (final t in restTaps) {
    w.now = 0;
    if (!w.tap(t)) return null;
    w.step(double.infinity);
    if (w.failed) return null;
  }
  return w.solved ? _first(restShells, restCuts, restTaps, restLaunches) : null;
}

/// 전체 절차. 최상위 함수라 `compute(findHint, query)`로 격리에서 돌릴 수 있다.
HintResult findHint(HintQuery q) {
  final planned = followPlan(q);
  if (planned != null) return HintResult(HintStatus.move, planned, true);
  if (q.taps <= 0) return const HintResult(HintStatus.deadEnd);
  final stats = SolveStats();
  final s = solveFrom(q.toWorld(), q.taps, q.cuts, q.budget, q.shells, stats);
  if (s != null) return HintResult(HintStatus.move, _first(s.shellSet, s.cutSet, s.tapOrder, s.launches));
  // 예산을 다 써서 멈췄으면 "모름", 끝까지 찾아보고 없으면 "여기서는 더 풀 수 없다".
  return HintResult(stats.exhausted ? HintStatus.unknown : HintStatus.deadEnd);
}
