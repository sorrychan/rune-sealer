// V2 힌트: 저장된 풀이 따라가기, 벗어난 뒤 다시 풀기, 막힌 상태, 손 판(풀이 없음).
//   flutter test test/v2/hint_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v2/hint.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/solver.dart';
import 'package:rune_seal/core/v2/world.dart';
import 'package:rune_seal/levels/v2/campaign_data.dart';
import 'package:rune_seal/levels/v2/hand_levels.dart';

/// 지금 준비 상태에서 남은 예산.
HintQuery query(World w) {
  final l = w.level;
  final base = l.edges.length;
  final usedCuts = [for (var k = 0; k < base; k++) if (w.cut[k]) k].length;
  final usedLinks = [for (var j = 0; j < l.slots.length; j++) if (!w.off[base + j]) j].length;
  final usedShells = w.shell.fold(0, (a, b) => a + b);
  return HintQuery(world: w, cuts: l.cuts - usedCuts, links: l.links - usedLinks, shells: l.shells - usedShells);
}

void apply(World w, Move m) {
  switch (m.kind) {
    case MoveKind.cut:
      expect(w.cutEdge(m.index), true);
    case MoveKind.link:
      expect(w.link(m.index), true);
    case MoveKind.shell:
      expect(w.addShell(m.index), true);
    case MoveKind.launch:
      expect(w.setDrop(m.index, m.arg), true);
    case MoveKind.release:
      expect(w.release(), true);
  }
}

/// 힌트만 따라 두다가 해방까지 가면 풀리는가.
bool followHints(Level l) {
  final w = World(l);
  for (var guard = 0; guard < 20 && !w.released; guard++) {
    final r = findHint(query(w));
    if (r.status != HintStatus.move) return false;
    apply(w, r.move!);
  }
  w.step(double.infinity);
  return w.solved;
}

void main() {
  test('새 판의 첫 힌트는 저장된 풀이에서 나오고, 힌트만 따라가면 풀린다', () {
    for (final s in bakedStages.where((s) => s.index < 3)) {
      final r = findHint(query(World(s.level)));
      expect(r.status, HintStatus.move);
      expect(r.fromPlan, true, reason: 'c${s.chapterId} ${s.phase.name} ${s.index}');
      expect(followHints(s.level), true, reason: 'c${s.chapterId} ${s.phase.name} ${s.index}');
    }
  });

  test('준비가 다 되면 힌트는 해방을 가리킨다', () {
    final s = bakedStages.firstWhere((s) => s.level.plan!.cuts.isNotEmpty && s.level.plan!.links.isNotEmpty);
    final w = World(s.level);
    final p = s.level.plan!;
    for (final k in p.cuts) {
      w.cutEdge(k);
    }
    for (final j in p.links) {
      w.link(j);
    }
    for (final i in p.shells) {
      w.addShell(i);
    }
    for (var j = 0; j < p.launches.length; j += 2) {
      w.setDrop(p.launches[j], p.launches[j + 1]);
    }
    final r = findHint(query(w));
    expect(r.move, Move(MoveKind.release, s.level.sources.first));
  });

  test('풀이에서 벗어나 예산을 써 버리면 막힘, 되돌릴 수 있는 동작이면 다시 풀어 준다', () {
    // 끊기 예산이 1인 판에서 풀이 밖의 선을 끊으면 더 끊을 수 없다
    final s = bakedStages.firstWhere((s) => s.level.cuts == 1 && s.level.links == 0 && s.level.shells == 0 && s.level.plan!.launches.isEmpty);
    final w = World(s.level);
    final wrong = cutCandidates(w).firstWhere((k) => !s.level.plan!.cuts.contains(k) && !tryPrep(World(s.level)..cutEdge(k), const [], const [], const [], const []));
    w.cutEdge(wrong);
    expect(findHint(query(w)).status, HintStatus.deadEnd);
    // 잇기 판에서 풀이 밖 자리를 이어도 되돌리지 않는 한 다시 풀 수 있으면 수를 준다
    final t = bakedStages.firstWhere((s) => s.level.links >= 1 && s.level.slots.length > s.level.links);
    final w2 = World(t.level);
    final extra = List.generate(t.level.slots.length, (j) => j).firstWhere((j) => !t.level.plan!.links.contains(j));
    w2.link(extra);
    final r = findHint(query(w2));
    expect(r.fromPlan, false);
    expect(r.status, anyOf(HintStatus.move, HintStatus.deadEnd));
  });

  test('손 판(풀이 없음)은 솔버로 바로 힌트를 구하고, 따라가면 풀린다', () {
    for (final l in handLevelsV2) {
      expect(followHints(l), true, reason: l.lesson);
    }
  });
}
