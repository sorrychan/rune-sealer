// V2 힌트: 저장된 풀이 따라가기, 핵심 수 먼저, 벗어난 뒤 다시 풀기, 막힌 상태와 되돌릴 수, 손 판(풀이 없음).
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
    final dead = findHint(query(w));
    expect(dead.status, HintStatus.deadEnd);
    expect(dead.undo, Move(MoveKind.cut, wrong)); // 그 선을 되돌리면 다시 풀린다
    // 잇기 판에서 풀이 밖 자리를 이어도 되돌리지 않는 한 다시 풀 수 있으면 수를 준다
    final t = bakedStages.firstWhere((s) => s.level.links >= 1 && s.level.slots.length > s.level.links);
    final w2 = World(t.level);
    final extra = List.generate(t.level.slots.length, (j) => j).firstWhere((j) => !t.level.plan!.links.contains(j));
    w2.link(extra);
    final r = findHint(query(w2));
    expect(r.fromPlan, false);
    expect(r.status, anyOf(HintStatus.move, HintStatus.deadEnd));
  });

  test('저주에 닿은 선 끊기·저주 껍데기는 풀이의 다른 수를 다 보여 준 뒤에 나온다', () {
    bool danger(Level l, Move m) => switch (m.kind) {
          MoveKind.cut => l.nodes[l.edges[m.index].a].isCurseLike || l.nodes[l.edges[m.index].b].isCurseLike,
          MoveKind.shell => l.nodes[m.index].isCurseLike,
          _ => false,
        };
    var mixed = 0;
    for (final s in bakedStages) {
      final l = s.level, p = l.plan!;
      final moves = [
        for (final k in p.cuts) Move(MoveKind.cut, k),
        for (final j in p.links) Move(MoveKind.link, j),
        for (final i in p.shells) Move(MoveKind.shell, i),
        for (var j = 0; j < p.launches.length; j += 2) Move(MoveKind.launch, p.launches[j], p.launches[j + 1]),
      ];
      final keys = moves.where((m) => !danger(l, m)).length;
      if (keys == 0 || keys == moves.length) continue;
      mixed++;
      final w = World(l);
      for (var n = 0; n < moves.length; n++) {
        final m = findHint(query(w)).move!;
        expect(danger(l, m), n >= keys, reason: 'c${s.chapterId} ${s.phase.name} ${s.index} 힌트 ${n + 1}번째 $m');
        apply(w, m);
      }
    }
    expect(mixed, greaterThan(0));
  });

  test('막힌 상태에서 둘을 되돌려야 하면 하나씩 알려 준다', () {
    // 끊기 예산 2를 풀이 밖의 선 둘에 다 쓴 상태: 하나만 되돌려서는 안 풀리는 쌍을 찾는다
    for (final s in bakedStages.where((s) => s.level.cuts == 2 && s.level.links == 0 && s.level.shells == 0 && s.level.plan!.launches.isEmpty)) {
      final cands = cutCandidates(World(s.level));
      for (final a in cands) {
        for (final b in cands.where((b) => b > a)) {
          final w = World(s.level)
            ..cutEdge(a)
            ..cutEdge(b);
          if (tryPrep(w, const [], const [], const [], const [])) continue;
          final r = findHint(query(w));
          expect(r.status, HintStatus.deadEnd);
          expect(r.undo, isNotNull, reason: 'c${s.chapterId} ${s.phase.name} ${s.index} cuts $a,$b');
          // 짚어 준 수를 되돌리고 힌트를 따라가면(더 되돌리라고 하면 되돌리며) 풀린다
          for (var guard = 0; guard < 10 && !w.released; guard++) {
            final h = findHint(query(w));
            if (h.status == HintStatus.move) {
              apply(w, h.move!);
            } else {
              expect(h.undo?.kind, MoveKind.cut);
              expect(w.restoreEdge(h.undo!.index), true);
            }
          }
          w.step(double.infinity);
          expect(w.solved, true, reason: 'c${s.chapterId} ${s.phase.name} ${s.index} cuts $a,$b');
        }
      }
      return;
    }
    fail('끊기 2짜리 판이 없다');
  });

  test('손 판(풀이 없음)은 솔버로 바로 힌트를 구하고, 따라가면 풀린다', () {
    for (final l in handLevelsV2) {
      expect(followHints(l), true, reason: l.lesson);
    }
  });
}
