// 힌트 엔진: 저장된 풀이 따라가기, 벗어난 뒤 다시 풀기, 막힌 상태 알아채기.
//   flutter test test/hint_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v1/hint.dart';
import 'package:rune_seal/core/v1/level.dart';
import 'package:rune_seal/core/v1/world.dart';
import 'package:rune_seal/levels/v1/campaign.dart';
import 'package:rune_seal/levels/v1/hand_levels.dart';

HintQuery _q(World w, Level L, {List<int> doneTaps = const [], List<int> doneShells = const [], int? taps, int? cuts, int? shells}) =>
    HintQuery(
      world: w,
      taps: taps ?? L.taps - doneTaps.length,
      cuts: cuts ?? L.cuts - w.cut.where((c) => c).length,
      shells: shells ?? L.shells - doneShells.length,
      doneTaps: doneTaps,
      doneShells: doneShells,
    );

void main() {
  test('새 판에서는 저장된 풀이의 첫 수를 준다', () {
    final s = campaign.firstWhere((s) => s.baked != null);
    final L = s.level;
    final r = findHint(_q(World(L), L));
    expect(r.status, HintStatus.move);
    expect(r.fromPlan, true);
    final plan = L.plan!;
    final expected = plan.shells.isNotEmpty
        ? Move(MoveKind.shell, plan.shells.first)
        : (plan.cuts.isNotEmpty ? Move(MoveKind.cut, plan.cuts.first) : Move(MoveKind.tap, plan.taps.first));
    expect(r.move.toString(), expected.toString());
  });

  test('저장된 풀이에서 벗어나도 풀 수 있으면 새 수를 찾고, 그 수를 따라가면 풀린다', () {
    // 탭 2번짜리 구운 판에서, 풀이의 두 번째 룬을 먼저 누른다
    final s = campaign.firstWhere((s) => s.baked != null && s.level.cuts == 0 && s.level.shells == 0 && s.level.taps == 2 && s.level.plan!.taps.toSet().length == 2);
    final L = s.level;
    final w = World(L);
    final first = L.plan!.taps[1];
    expect(w.tap(first), true);
    w.step(double.infinity);
    expect(w.failed, false);
    if (w.solved) return; // 우연히 한 번에 풀렸으면 볼 것이 없다
    final r = findHint(_q(w, L, doneTaps: [first]));
    expect(r.status, HintStatus.move, reason: s.key);
    expect(r.move!.kind, MoveKind.tap);
    expect(w.tap(r.move!.index), true);
    w.step(double.infinity);
    expect(w.solved, true, reason: s.key);
  });

  test('막힌 상태(잘못 끊어서 횟수가 바닥)는 더 풀 수 없다고 알려준다', () {
    final L = handLevels[7]; // 봉인 - 봉인 - 저주, 끊기 1
    final w = World(L);
    w.cut[0] = true; // 엉뚱한 선을 끊었다
    final r = findHint(_q(w, L, cuts: 0));
    expect(r.status, HintStatus.deadEnd);
  });

  test('도입 판(저장된 풀이 없음)도 솔버로 힌트를 낸다', () {
    final L = handLevels[8]; // 저주 3단계: 탭 1, 끊기 2
    final r = findHint(_q(World(L), L));
    expect(r.status, HintStatus.move);
    expect(r.fromPlan, false);
    expect(r.move!.kind, MoveKind.cut);
  });

  test('보호막 판: 풀이대로 껍데기를 씌운 뒤에는 다음 수가 탭이다', () {
    final s = campaign.firstWhere((s) => s.baked != null && s.level.shells > 0);
    final L = s.level;
    final w = World(L);
    for (final k in L.plan!.cuts) {
      w.cut[k] = true;
    }
    for (final i in L.plan!.shells) {
      expect(w.addShell(i), true);
    }
    final r = findHint(_q(w, L, doneShells: L.plan!.shells));
    expect(r.status, HintStatus.move);
    expect(r.fromPlan, true);
    expect(r.move!.kind, MoveKind.tap);
  });
}
