// 캠페인 구성·난이도 곡선 검증.
//   flutter test test/campaign_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/generator.dart';
import 'package:rune_seal/core/level.dart';
import 'package:rune_seal/core/solver.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:rune_seal/levels/hand_levels.dart';

/// 챕터별로 그 시점까지 배운 특수 룬.
const _allowed = <int, Set<RuneType>>{
  1: {},
  2: {RuneType.curse},
  3: {RuneType.curse},
  4: {RuneType.curse, RuneType.shield},
  5: {RuneType.curse, RuneType.shield, RuneType.deflect},
};

void main() {
  test('튜토리얼 21단계가 전부 도입 구간에 한 번씩 들어간다', () {
    final intro = campaign.where((s) => s.phase == Phase.intro).toList();
    expect(intro.length, handLevels.length);
    for (final s in intro) {
      expect(s.level.isTutorial, true);
    }
    for (final s in campaign.where((s) => s.phase != Phase.intro)) {
      expect(s.level.isTutorial, false);
    }
  });

  test('모든 판이 생성되고, 설정된 탭·끊기 안에서 풀린다', () {
    for (final s in campaign) {
      final L = s.level;
      final tag = 'ch${s.chapter.id} #${s.stageIndex} ${s.phase.name}';
      expect(L.chapterId, s.chapter.id, reason: tag);
      expect(solveLevel(L, L.taps, L.cuts, 200000), isNotNull, reason: '$tag unsolvable');
    }
  });

  test('아직 배우지 않은 규칙은 나오지 않는다', () {
    for (final s in campaign) {
      final L = s.level;
      final tag = 'ch${s.chapter.id} #${s.stageIndex}';
      for (final n in L.nodes.where((o) => !o.isSeal)) {
        expect(_allowed[s.chapter.id]!.contains(n.type), true, reason: '$tag has ${n.type}');
      }
      if (s.chapter.id < 3) {
        expect(L.edges.any((ed) => ed.directed), false, reason: '$tag has directed edge');
      }
    }
  });

  test('난이도는 구간 안에서 완만히 오르고, 새 챕터에서 한 단계 내려간다', () {
    for (final ch in chapters) {
      final (a, b) = chapterRange(ch.id);
      final gen = [for (var i = a; i < b; i++) campaign[i]].where((s) => s.phase != Phase.intro).toList();
      final d = gen.map((s) => difficultyOf(s.level)).toList();
      // ignore: avoid_print
      print('ch${ch.id} ${ch.name}: ${d.map((v) => v.toStringAsFixed(2)).join(' ')}');
      for (var i = 1; i < d.length; i++) {
        expect(d[i] - d[i - 1], lessThanOrEqualTo(2.5), reason: 'ch${ch.id} jump at $i');
      }
      expect(d.last, d.reduce((x, y) => x > y ? x : y), reason: 'ch${ch.id} finale is the peak');
      if (ch.id > 1) {
        final (pa, pb) = chapterRange(ch.id - 1);
        final prevMixLast = difficultyOf(campaign[pb - 2].level);
        expect(d.first, lessThan(prevMixLast), reason: 'ch${ch.id} should start easier than ch${ch.id - 1} mix');
        expect(pa, lessThan(pb));
      }
    }
  });

  test('캠페인 레벨은 실행할 때마다 같다', () {
    final s = campaign[8];
    final again = generateFromSpec('c1-learn-2/0', chapters[0].learn[2]);
    expect(again, isNotNull);
    expect(again!.nodes.length, s.level.nodes.length);
    expect(again.taps, s.level.taps);
  });
}
