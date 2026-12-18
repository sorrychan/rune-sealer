// 게임 화면 연기 시험 (V2): 룬 종류마다 한 판씩 실제 화면을 그리고, 손가락 입력(길게 누르기·잇기 끌기·긋기·구슬·껍데기)을 흘려
// 그리기·입력 중에 예외가 나지 않는지 본다. 규칙 결과는 test/v2·game_flow_test 가 본다.
//   flutter test test/screen_smoke_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/app/progress_store.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/game/game_controller.dart';
import 'package:rune_seal/game/game_screen.dart';
import 'package:rune_seal/game/particle_pool.dart';
import 'package:rune_seal/game/rule_demo.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:rune_seal/levels/daily.dart';
import 'package:rune_seal/levels/mechanics.dart';
import 'package:rune_seal/screens/relic_painter.dart';
import 'package:rune_seal/screens/relic_select_screen.dart';
import 'package:rune_seal/screens/stage_select_screen.dart';
import 'package:rune_seal/screens/title_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> frames(WidgetTester tester, int n) async {
  for (var k = 0; k < n; k++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  // 룬 종류·동작마다 대표 판 하나
  final picks = <String, bool Function(StageRef)>{
    '콜드 오픈 첫 판': (s) => s.phase == Phase.intro,
    '점선': (s) => s.level.slots.isNotEmpty && s.phase == Phase.mix,
    '흐르는 선': (s) => s.level.edges.any((e) => e.directed),
    '방패': (s) => s.level.nodes.any((o) => o.type == RuneType.shield),
    '굴절': (s) => s.level.nodes.any((o) => o.type == RuneType.deflect),
    '수호 룬': (s) => s.level.nodes.any((o) => o.isWarden),
    '정화': (s) => s.level.nodes.any((o) => o.isPurifier) && s.phase != Phase.intro,
    '심화': (s) => s.phase == Phase.deep,
  };

  for (final e in picks.entries) {
    testWidgets('화면: ${e.key}', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      SharedPreferences.setMockInitialValues({'v2.titleSeen': true});
      final store = ProgressStore();
      await tester.runAsync(store.init);
      final atlas = (await tester.runAsync(GlowAtlas.build))!;
      final g = GameController(atlas, store);
      final idx = campaign.indexWhere(e.value);
      expect(idx, greaterThanOrEqualTo(0));
      await tester.pumpWidget(MaterialApp(home: GameScreen(controller: g, startIndex: idx)));
      await frames(tester, 5);
      // 설명 카드 닫기
      while (g.cardOpen) {
        await tester.tap(find.text('알겠어요'));
        await frames(tester, 3);
      }
      final l = g.level;
      // HUD 길게 누르기 → 규칙 카드 → 닫기
      final hud = await tester.startGesture(Offset(g.width / 2, g.oy * 0.5));
      await tester.pump(const Duration(milliseconds: 500));
      await hud.up();
      await frames(tester, 3);
      expect(g.cardOpen, true);
      while (g.cardOpen) {
        await tester.tap(find.text('알겠어요'));
        await frames(tester, 3);
      }
      // 물음표 → 시연 카드가 돈다 → 닫기
      await tester.tap(find.byIcon(Icons.question_mark_rounded));
      await frames(tester, 3);
      expect(g.cardOpen, true);
      await frames(tester, 150); // 시연이 준비 → 해방 → 연쇄까지 돈다
      while (g.cardOpen) {
        await tester.tap(find.text('알겠어요'));
        await frames(tester, 3);
      }
      // 힌트 버튼 (도입 판은 없음)
      if (!l.isTutorial) {
        await tester.tap(find.byIcon(Icons.lightbulb_outline_rounded));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await frames(tester, 10);
      }
      // 긋기: 첫 선을 가로질러
      if (l.edges.isNotEmpty) {
        final ed = l.edges.first;
        final a = g.pos(ed.a), b = g.pos(ed.b);
        final m = (a + b) / 2, d = b - a;
        final n = Offset(-d.dy, d.dx) / d.distance * 30;
        await tester.dragFrom(m - n, n * 2);
        await frames(tester, 5);
      }
      // 점선 잇기 끌기
      if (l.slots.isNotEmpty) {
        final s = l.slots.first;
        final gesture = await tester.startGesture(g.pos(s.a));
        for (var k = 1; k <= 6; k++) {
          await gesture.moveTo(Offset.lerp(g.pos(s.a), g.pos(s.b), k / 6)!);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await frames(tester, 5);
      }
      // 껍데기: 수호 룬에서 첫 봉인 룬으로
      final wi = l.nodes.indexWhere((o) => o.isWarden);
      if (wi >= 0) {
        final ti = l.nodes.indexWhere((o) => o.isSeal);
        await tester.dragFrom(g.pos(wi), g.pos(ti) - g.pos(wi));
        await frames(tester, 5);
      }
      // 정화 구슬: 길의 끝으로 끌어 놓기
      final pi = l.nodes.indexWhere((o) => o.isPurifier);
      if (pi >= 0) {
        final gesture = await tester.startGesture(g.pos(pi));
        final path = l.nodes[pi].path;
        for (final q in path) {
          await gesture.moveTo(g.pos(q));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await frames(tester, 5);
      }
      // 기원 룬 길게 누르기 → 해방 → 연쇄 끝까지
      final src = g.pos(l.sources.first);
      final hold = await tester.startGesture(src);
      for (var k = 0; k < 40; k++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await hold.up();
      expect(g.released || g.state != PlayState.play, true);
      await frames(tester, 240);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('규칙 시연 카드: 규칙마다 준비 → 해방 → 연쇄 → 결과를 두 바퀴 돌려도 예외 없이 그려진다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(560, 1100));
    for (final id in mechanicInfo.keys) {
      expect(demoOf(id), isNotNull, reason: id);
    }
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Wrap(children: [for (final id in mechanicInfo.keys) RuleDemo(id: id, accent: const Color(0xFFB5544A))])),
    ));
    await frames(tester, 600);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test('유물 그림은 달성 수가 바뀌면 다시 그린다', () {
    RelicPainter p(int full) => RelicPainter(accent: const Color(0xFFE6C88C), open: true, opened: true, progress: 0.5, sides: 5, full: full, fullTotal: 6);
    expect(p(1).shouldRepaint(p(0)), true);
    expect(p(1).shouldRepaint(p(1)), false);
  });

  // 등급 판 하나를 완벽으로 기록했을 때와 아닐 때, 두 화면을 그려 본다.
  for (final withFull in [false, true]) {
    final tag = withFull ? '등급 판 하나가 완벽' : '기록 없음';

    testWidgets('유물 선택 화면: $tag — 앞면 유물 그림에 달성 수가 넘어간다', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      SharedPreferences.setMockInitialValues({'v2.titleSeen': true});
      final store = ProgressStore();
      await tester.runAsync(store.init);
      final atlas = (await tester.runAsync(GlowAtlas.build))!;
      final g = GameController(atlas, store);
      final id = chapters.first.id;
      if (withFull) store.markCleared(campaign[gradeStages(id).first], perfect: true);
      await tester.pumpWidget(MaterialApp(home: RelicSelectScreen(controller: g)));
      await frames(tester, 5);
      final relics = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<RelicPainter>()
          .toList();
      expect(relics, isNotEmpty);
      // 유물마다 등급 판 수가 그대로 넘어가고, 채워진 칸은 완벽으로 기록한 판 수다
      expect(relics.every((p) => p.fullTotal == store.gradeTotal(id)), true);
      expect(store.gradeTotal(id), greaterThan(0));
      expect(relics.where((p) => p.full == 1).length, withFull ? 1 : 0);
      expect(relics.where((p) => p.full == 0).length, relics.length - (withFull ? 1 : 0));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('회로 화면: $tag — 등급 판만 표시가 붙고, 접근성 이름에 완벽이 나온다', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      SharedPreferences.setMockInitialValues({'v2.titleSeen': true});
      final store = ProgressStore();
      await tester.runAsync(store.init);
      final atlas = (await tester.runAsync(GlowAtlas.build))!;
      final g = GameController(atlas, store);
      final id = chapters.first.id;
      final (a, b) = chapterRange(id);
      final grades = gradeStages(id);
      // 본편을 다 풀어 심화 해독 곁가지를 모두 연다
      for (var i = a; i < b; i++) {
        if (campaign[i].phase.isMain) store.markCleared(campaign[i], perfect: true);
      }
      store.markCleared(campaign[grades.last], perfect: false);
      if (withFull) store.markCleared(campaign[grades.first], perfect: true);
      await tester.pumpWidget(MaterialApp(home: StageSelectScreen(controller: g, chapterId: id)));
      await frames(tester, 5);
      Finder named(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
      final first = grades.first - a + 1, last = grades.last - a + 1;
      expect(named('심화 해독 $first번 판${withFull ? ', 완료, 완벽' : ''}'), findsOneWidget);
      // 풀기만 한 등급 판과 본편 판에는 완벽이 붙지 않는다
      expect(named('심화 해독 $last번 판, 완료'), findsOneWidget);
      expect(named('1번 판, 완료'), findsOneWidget);
      // 판 그림: 등급 표시는 등급 판에만, 채운 별은 완벽인 판에만
      final nodes = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .where((p) => p.runtimeType.toString() == '_NodePainter')
          .cast<dynamic>()
          .toList();
      expect(nodes.length, b - a);
      expect(nodes.where((p) => p.graded as bool).length, grades.length);
      expect(nodes.where((p) => p.perfect as bool).length, withFull ? 1 : 0);
      expect(nodes.every((p) => (p.graded as bool) || !(p.perfect as bool)), true);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('타이틀: 오늘의 봉인(작은 해)은 캠페인을 마친 뒤에만 보이고, 누르면 오늘의 첫 판이 열린다', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    SharedPreferences.setMockInitialValues({'v2.titleSeen': true});
    final store = ProgressStore();
    await tester.runAsync(store.init);
    final atlas = (await tester.runAsync(GlowAtlas.build))!;
    final g = GameController(atlas, store);
    await tester.pumpWidget(MaterialApp(home: TitleScreen(controller: g)));
    await frames(tester, 3);
    expect(find.bySemanticsLabel('오늘의 봉인'), findsNothing);
    for (final ch in chapters) {
      store.devMarkCleared(ch.id, Face.front, unlockNeed(ch.id));
    }
    await frames(tester, 3);
    expect(find.bySemanticsLabel('오늘의 봉인'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('오늘의 봉인'));
    await frames(tester, 30);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(g.isDaily, true);
    expect(g.levelIdx, 0);
    expect(g.stage.daily, true);
    expect(g.stages.length, dailyRun(dailyDayOf(DateTime.now())).length);
    // 힌트 → 긋기 → 해방까지 그려 본다
    await tester.tap(find.byIcon(Icons.lightbulb_outline_rounded));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await frames(tester, 10);
    final hold = await tester.startGesture(g.pos(g.level.sources.first));
    for (var k = 0; k < 40; k++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await hold.up();
    await frames(tester, 240);
    expect(tester.takeException(), isNull);
    // 나가면 타이틀로 돌아온다
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await frames(tester, 30);
    expect(find.byType(TitleScreen), findsOneWidget);
    expect(find.byType(GameScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
