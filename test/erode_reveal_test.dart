// 뒷면(침식)이 처음 열리는 판을 풀면 게임이 유물 선택 화면으로 나가자고 요청하는지.
//   flutter test test/erode_reveal_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/app/progress_store.dart';
import 'package:rune_seal/core/v1/level.dart';
import 'package:rune_seal/game/game_controller.dart';
import 'package:rune_seal/game/particle_pool.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // I~VI 앞면 80%, VII은 80%에서 한 판 모자란 기록. 다음에 풀 VII 본편 판이 뒷면을 연다.
  final (a7, _) = chapterRange(7);
  final trigger = a7 + unlockNeed(7) - 1;
  List<String> savedKeys() => [
        for (final ch in chapters)
          for (var i = chapterRange(ch.id).$1; i < chapterRange(ch.id).$1 + unlockNeed(ch.id) - (ch.id == 7 ? 1 : 0); i++) campaign[i].key,
      ];

  Future<({GameController g, List<String> events})> playTrigger(WidgetTester tester, Map<String, Object> extra) async {
    SharedPreferences.setMockInitialValues({'cleared': savedKeys(), 'titleSeen': true, ...extra});
    final store = ProgressStore();
    await tester.runAsync(store.init);
    final atlas = (await tester.runAsync(GlowAtlas.build))!;
    final g = GameController(atlas, store)..setSize(390, 800);
    final events = <String>[];
    g.onErodeReveal = () => events.add('reveal');
    g.onChapterEnd = (_) => events.add('chapterEnd');
    g.start(trigger);
    while (g.cardOpen) {
      g.closeCardStep();
    }
    // 구운 풀이를 판의 World에 그대로 둔다 (연출 훅은 컨트롤러로 간다)
    final plan = g.level.plan!;
    final w = g.world;
    for (final k in plan.cuts) {
      w.cutEdge(k);
    }
    for (final i in plan.shells) {
      w.addShell(i);
    }
    for (var j = 0; j + 1 < plan.launches.length; j += 2) {
      w.now = 0;
      w.launch(plan.launches[j], plan.launches[j + 1]);
      w.step(double.infinity);
    }
    for (final t in plan.taps) {
      w.now = 0;
      w.tap(t);
      w.step(double.infinity);
    }
    expect(w.solved, true);
    for (var k = 0; k < 400 && events.isEmpty && g.levelIdx == trigger; k++) {
      g.advance(1 / 60);
    }
    await tester.pump(const Duration(seconds: 1)); // 클리어 진동의 두 번째 두드림 타이머
    return (g: g, events: events);
  }

  testWidgets('VII 80%를 채운 판을 풀면 본편이 남아 있어도 끊고 유물 선택 화면으로 나간다', (tester) async {
    expect(campaign[trigger].phase.isMain, true);
    expect(campaign[trigger + 1].chapter.id, 7, reason: 'VII 본편이 아직 남아 있는 자리');
    final r = await playTrigger(tester, {});
    expect(r.events, ['reveal']);
    expect(r.g.levelIdx, trigger, reason: '다음 판을 불러오지 않는다');
    expect(r.g.store.erodeRevealPending, [1, 2, 3, 4, 5, 6]);
  });

  testWidgets('연출을 이미 봤으면 평소처럼 다음 판으로 이어 간다', (tester) async {
    final r = await playTrigger(tester, {
      'seen': [ProgressStore.seenErodeReveal],
    });
    expect(r.events, isEmpty);
    expect(r.g.levelIdx, trigger + 1);
  });
}
