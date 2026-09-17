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
  6: {RuneType.curse, RuneType.shield, RuneType.deflect, RuneType.warden},
};

void main() {
  test('튜토리얼이 전부 도입 구간에 한 번씩 들어가고, 키는 서로 다르다', () {
    final intro = campaign.where((s) => s.phase == Phase.intro).toList();
    expect(intro.length, handLevels.length);
    expect(campaign.map((s) => s.key).toSet().length, campaign.length);
    for (final s in campaign) {
      expect(s.level.isTutorial, s.phase == Phase.intro, reason: s.key);
    }
  });

  test('챕터마다 구간 구성이 같다', () {
    for (final ch in chapters) {
      final (a, b) = chapterRange(ch.id);
      final list = [for (var i = a; i < b; i++) campaign[i]];
      int count(Phase p) => list.where((s) => s.phase == p).length;
      expect(count(Phase.learn), learnCount, reason: 'ch${ch.id}');
      expect(count(Phase.mix), mixCount, reason: 'ch${ch.id}');
      expect(count(Phase.finale), 1, reason: 'ch${ch.id}');
      expect(count(Phase.trial), trialCount, reason: 'ch${ch.id}');
      expect(campaign[finaleIndex(ch.id)].chapter.id, ch.id);
    }
  });

  test('모든 판이 생성되고, 설정된 탭·끊기·보호막 안에서 풀린다', () {
    for (final s in campaign) {
      final L = s.level;
      expect(L.chapterId, s.chapter.id, reason: s.key);
      expect(solveLevel(L, L.taps, L.cuts, 400000, L.shells), isNotNull, reason: '${s.key} unsolvable');
      expect(L.shells > 0, L.nodes.any((o) => o.isWarden) && L.shells > 0, reason: '${s.key} shells without warden');
    }
  });

  test('아직 배우지 않은 규칙은 나오지 않는다', () {
    for (final s in campaign) {
      final L = s.level;
      for (final n in L.nodes.where((o) => !o.isSeal)) {
        expect(_allowed[s.chapter.id]!.contains(n.type), true, reason: '${s.key} has ${n.type}');
      }
      if (s.chapter.id < 3) {
        expect(L.edges.any((ed) => ed.directed), false, reason: '${s.key} has directed edge');
      }
      if (s.chapter.id < 6) expect(L.shells, 0, reason: s.key);
    }
  });

  test('난이도는 구간 안에서 완만히 오르고, 새 챕터에서 한 단계 내려간다', () {
    double? prevMixLast;
    for (final ch in chapters) {
      final (a, b) = chapterRange(ch.id);
      final list = [for (var i = a; i < b; i++) campaign[i]];
      final main = list.where((s) => s.phase == Phase.learn || s.phase == Phase.mix || s.phase == Phase.finale).toList();
      final d = main.map((s) => difficultyOf(s.level)).toList();
      // ignore: avoid_print
      print('ch${ch.id} ${ch.name}: ${d.map((v) => v.toStringAsFixed(2)).join(' ')}');
      for (var i = 1; i < d.length; i++) {
        expect(d[i] - d[i - 1], lessThanOrEqualTo(2.5), reason: 'ch${ch.id} jump at $i');
      }
      expect(d.last, d.reduce((x, y) => x > y ? x : y), reason: 'ch${ch.id} finale is the peak');
      if (prevMixLast != null) {
        expect(d.first, lessThan(prevMixLast), reason: 'ch${ch.id} should start easier than the previous mix');
      }
      prevMixLast = d[d.length - 2];
    }
  });

  test('캠페인 레벨은 실행할 때마다 같다', () {
    final s = campaign.firstWhere((s) => s.key == 'c1-learn-2');
    final spec = chapterSpecs(chapters[0]).firstWhere((e) => e.$1 == Phase.learn && e.$2 == 2).$3;
    final again = generateFromSpec('c1-learn-2/0', spec);
    expect(again, isNotNull);
    expect(again!.nodes.length, s.level.nodes.length);
    expect(again.taps, s.level.taps);
  });
}
