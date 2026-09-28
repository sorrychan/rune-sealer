// 캠페인 구성과 구운 판 검증.
//   flutter test test/campaign_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v1/level.dart';
import 'package:rune_seal/core/v1/solver.dart';
import 'package:rune_seal/core/v1/world.dart';
import 'package:rune_seal/levels/v1/campaign.dart';
import 'package:rune_seal/levels/v1/hand_levels.dart';

/// 유물별로 그 시점까지 배운 특수 룬.
const _allowed = <int, Set<RuneType>>{
  1: {},
  2: {RuneType.curse},
  3: {RuneType.curse},
  4: {RuneType.curse, RuneType.shield},
  5: {RuneType.curse, RuneType.shield, RuneType.deflect},
  6: {RuneType.curse, RuneType.shield, RuneType.deflect, RuneType.warden},
  7: {RuneType.curse, RuneType.shield, RuneType.deflect, RuneType.warden, RuneType.purifier},
};

void main() {
  test('튜토리얼이 전부 도입 구간에 한 번씩 들어가고, 키는 서로 다르다', () {
    final intro = campaign.where((s) => s.phase == Phase.intro).toList();
    expect(intro.length, handLevels.length);
    expect(campaign.map((s) => s.key).toSet().length, campaign.length);
    for (final s in campaign) {
      expect(s.level.isTutorial, s.phase == Phase.intro, reason: s.key);
      expect(s.level.chapterId, s.chapter.id, reason: s.key);
    }
  });

  test('유물마다 심화 해독은 약 20%이고, 본편만 풀어도 다음 유물이 열린다', () {
    for (final ch in chapters) {
      final (a, b) = chapterRange(ch.id);
      final (main, deep) = chapterTracks(ch.id);
      expect(main.length + deep.length, b - a);
      expect(deep, isNotEmpty, reason: 'ch${ch.id}');
      final share = deep.length / (b - a);
      expect(share, inInclusiveRange(0.10, 0.25), reason: 'ch${ch.id} deep share $share');
      expect(unlockNeed(ch.id), lessThanOrEqualTo(main.length), reason: 'ch${ch.id} 본편만으로 해금 가능해야 한다');
      for (var j = 0; j < deep.length; j++) {
        expect(main.contains(deepAnchor(ch.id, j)), true, reason: 'ch${ch.id} deep $j anchor');
      }
    }
  });

  test('구운 판의 풀이를 그대로 재생하면 풀린다', () {
    for (final s in campaign) {
      final b = s.baked;
      if (b == null) continue;
      final L = s.level;
      expect(b.tapOrder.length, L.taps, reason: s.key);
      expect(b.cutSet.length, L.cuts, reason: s.key);
      expect(b.shellSet.length, L.shells, reason: s.key);
      final w = World(L);
      for (final k in b.cutSet) {
        w.cut[k] = true;
      }
      for (final i in b.shellSet) {
        expect(w.addShell(i), true, reason: '${s.key} shell $i');
      }
      final ls = L.plan?.launches ?? const <int>[];
      for (var j = 0; j < ls.length; j += 2) {
        w.now = 0;
        expect(w.launch(ls[j], ls[j + 1]), true, reason: '${s.key} launch ${ls[j]}');
        w.step(double.infinity);
        expect(w.failed, false, reason: '${s.key} failed during launch');
      }
      for (final t in b.tapOrder) {
        w.now = 0;
        expect(w.tap(t), true, reason: '${s.key} tap $t');
        w.step(double.infinity);
        expect(w.failed, false, reason: '${s.key} failed after tap $t');
      }
      expect(w.solved, true, reason: s.key);
    }
  });

  test('작은 판은 Dart 솔버로도 같은 최소 해가 나온다', () {
    for (final s in campaign) {
      if (s.baked == null || s.level.nodes.length > 9) continue;
      final L = s.level;
      final r = solveLevel(L, L.taps, L.cuts, 3000000, L.shells);
      expect(r, isNotNull, reason: s.key);
      expect(r!.taps, L.taps, reason: '${s.key} taps');
      expect(r.cuts + r.shells, L.cuts + L.shells, reason: '${s.key} prep');
    }
  });

  test('뒷면(침식)과 정화 유물(VII)은 붉은 선·정화 룬이 있고 풀이가 정화 룬을 쓴다', () {
    final erode = campaign.where((s) => s.face == Face.erode || s.chapter.id == erodePrereqChapters.first).toList();
    expect(erode, isNotEmpty);
    for (final s in erode) {
      final L = s.level;
      expect(L.edges.any((e) => e.cursed) || L.nodes.any((o) => o.isCurseLike), true, reason: s.key);
      expect(L.nodes.any((o) => o.isPurifier), true, reason: s.key);
      if (s.baked != null) expect(L.plan!.launches, isNotEmpty, reason: s.key);
    }
    for (final s in campaign.where((s) => s.face == Face.front && !erodePrereqChapters.contains(s.chapter.id))) {
      expect(s.level.edges.any((e) => e.cursed), false, reason: '${s.key} front has cursed edge');
      expect(s.level.nodes.any((o) => o.isPurifier), false, reason: '${s.key} front has purifier');
    }
    // 정화 유물에는 뒷면이 없고, 다른 유물의 뒷면에는 도입이 없다
    expect(chapterRange(erodePrereqChapters.first, Face.erode), (0, 0));
    expect(campaign.any((s) => s.face == Face.erode && s.phase == Phase.intro), false);
  });

  test('아직 배우지 않은 규칙은 나오지 않는다', () {
    for (final s in campaign) {
      final L = s.level;
      // 뒷면(침식)의 정화 룬 튜토리얼은 저주 룬을 정화하는 법도 가르치므로 저주를 허용한다
      final allowed = {..._allowed[s.chapter.id]!, if (s.face == Face.erode) RuneType.curse, if (s.face == Face.erode) RuneType.purifier};
      for (final n in L.nodes.where((o) => !o.isSeal && !o.isPurifier)) {
        expect(allowed.contains(n.type), true, reason: '${s.key} has ${n.type}');
      }
      if (s.chapter.id < 3) {
        expect(L.edges.any((ed) => ed.directed), false, reason: '${s.key} has directed edge');
      }
      if (s.chapter.id < 6) expect(L.shells, 0, reason: s.key);
      if (L.shells > 0) expect(L.nodes.any((o) => o.isWarden), true, reason: '${s.key} shells without warden');
    }
  });

  test('구간 안에서 난이도 점수는 오름차순이고, 심화 해독이 본편보다 어렵다', () {
    for (final ch in chapters) {
      final (a, b) = chapterRange(ch.id);
      final list = [for (var i = a; i < b; i++) campaign[i]].where((s) => s.baked != null).toList();
      for (final phase in [Phase.learn, Phase.mix, Phase.deep]) {
        final d = list.where((s) => s.phase == phase).map((s) => s.baked!.score).toList();
        for (var i = 1; i < d.length; i++) {
          expect(d[i], greaterThanOrEqualTo(d[i - 1]), reason: 'ch${ch.id} ${phase.name} $i');
        }
      }
      double avg(Phase p) {
        final d = list.where((s) => s.phase == p).map((s) => s.baked!.score).toList();
        return d.reduce((x, y) => x + y) / d.length;
      }

      expect(avg(Phase.mix), greaterThan(avg(Phase.learn)), reason: 'ch${ch.id}');
      expect(avg(Phase.deep), greaterThan(avg(Phase.mix)), reason: 'ch${ch.id}');
    }
  });
}
