// 게임 컨트롤러 흐름 (V2): 길게 눌러 해방 → 판정 → 다음 판 / 실패하면 준비 상태로 돌아감 / 콜드 오픈.
//   flutter test test/game_flow_test.dart

import 'dart:ui' show PictureRecorder;

import 'package:flutter/widgets.dart' show Canvas, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/app/progress_store.dart';
import 'package:rune_seal/core/v2/hint.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/solver.dart';
import 'package:rune_seal/game/game_controller.dart';
import 'package:rune_seal/game/game_painter.dart';
import 'package:rune_seal/game/particle_pool.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:rune_seal/levels/daily.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<GameController> controller(WidgetTester tester, Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  final store = ProgressStore();
  await tester.runAsync(store.init);
  final atlas = (await tester.runAsync(GlowAtlas.build))!;
  return GameController(atlas, store)..setSize(390, 800);
}

void closeCards(GameController g) {
  while (g.cardOpen) {
    g.closeCardStep();
  }
}

/// 기원 룬을 길게 눌러 해방한다 (손가락은 룬 위에 그대로).
void holdRelease(GameController g) {
  final s = g.level.sources.first;
  final p = g.pos(s);
  expect(g.beginHold(p.dx, p.dy), true);
  for (var k = 0; k < 60 && !g.released; k++) {
    g.advance(1 / 60);
  }
  expect(g.released, true);
}

/// 준비 동작을 World에 바로 둔다 (입력 경로는 따로 검사).
void applyPlan(GameController g, Plan p) {
  for (final k in p.cuts) {
    g.world.cutEdge(k);
  }
  for (final j in p.links) {
    g.world.link(j);
  }
  for (final i in p.shells) {
    g.world.addShell(i);
  }
  for (var j = 0; j < p.launches.length; j += 2) {
    g.world.setDrop(p.launches[j], p.launches[j + 1]);
  }
}

void main() {
  testWidgets('구운 풀이를 두고 길게 눌러 해방하면 풀리고, 완벽으로 기록되며 다음 판으로 간다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.phase == Phase.learn && s.level.plan!.cuts.isNotEmpty);
    g.start(i);
    closeCards(g);
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    for (var k = 0; k < 600 && g.levelIdx == i; k++) {
      g.advance(1 / 60);
    }
    expect(g.levelIdx, i + 1);
    expect(g.store.isCleared(campaign[i]), true);
    expect(g.store.isPerfect(campaign[i]), true, reason: '첫 해방에 풀었다');
    await tester.pump(const Duration(seconds: 1)); // 클리어 진동의 두 번째 두드림 타이머
  });

  testWidgets('해방한 뒤에는 끊은 선을 되돌릴 수 없다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.phase == Phase.learn && s.level.plan!.cuts.isNotEmpty);
    g.start(i);
    closeCards(g);
    final k = g.level.plan!.cuts.first;
    g.world.cutEdge(k);
    holdRelease(g);
    expect(g.world.restoreEdge(k), false);
    for (var k = 0; k < 600 && g.state == PlayState.play; k++) {
      g.advance(1 / 60);
    }
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('준비 없이 해방하면 실패하고 시도가 줄며, 준비해 둔 것은 남긴 채 다시 해방할 수 있다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.phase != Phase.intro && s.level.plan!.links.isNotEmpty && s.level.plan!.cuts.isNotEmpty);
    expect(i, greaterThanOrEqualTo(0));
    g.start(i);
    closeCards(g);
    final plan = g.level.plan!;
    // 잇기만 해 두고 끊기는 안 한 채 해방 → 실패
    g.world.link(plan.links.first);
    final before = g.attemptsLeft;
    holdRelease(g);
    for (var k = 0; k < 400 && g.state == PlayState.play; k++) {
      g.advance(1 / 60);
    }
    expect(g.state, PlayState.fail);
    expect(g.attemptsLeft, before - 1);
    for (var k = 0; k < 120 && g.state == PlayState.fail; k++) {
      g.advance(1 / 60);
    }
    expect(g.state, PlayState.play);
    expect(g.released, false, reason: '다시 준비 단계');
    expect(g.world.off[g.world.baseLines + plan.links.first], false, reason: '이은 선은 그대로');
    // 나머지를 두고 다시 해방 → 풀리지만 완벽은 아니다
    for (final k in plan.cuts) {
      g.world.cutEdge(k);
    }
    for (var j = 1; j < plan.links.length; j++) {
      g.world.link(plan.links[j]);
    }
    for (final s in plan.shells) {
      g.world.addShell(s);
    }
    holdRelease(g);
    for (var k = 0; k < 600 && g.levelIdx == i; k++) {
      g.advance(1 / 60);
    }
    expect(g.store.isCleared(campaign[i]), true);
    expect(g.store.isPerfect(campaign[i]), false);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('누르다가 원이 다 차기 전에 떼면 해방되지 않는다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    g.start(campaign.indexWhere((s) => s.phase == Phase.learn));
    closeCards(g);
    final p = g.pos(g.level.sources.first);
    expect(g.beginHold(p.dx, p.dy), true);
    for (var k = 0; k < 15; k++) {
      g.advance(1 / 60);
    }
    g.cancelHold();
    for (var k = 0; k < 60; k++) {
      g.advance(1 / 60);
    }
    expect(g.released, false);
  });

  testWidgets('끊기는 긋는 입력으로 예산 안에서만, 점선은 룬에서 룬으로 끌어 잇고 되돌린다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.level.links >= 1 && s.level.cuts >= 1 && s.phase != Phase.intro);
    g.start(i);
    closeCards(g);
    // 끊기: 선의 가운데를 가로질러 긋는다
    final k = g.level.plan!.cuts.first;
    final e = g.level.edges[k];
    final m = (g.pos(e.a) + g.pos(e.b)) / 2;
    final d = g.pos(e.b) - g.pos(e.a);
    final n = Offset(-d.dy, d.dx) / d.distance * 20;
    g.slash(m.dx - n.dx, m.dy - n.dy, m.dx + n.dx, m.dy + n.dy);
    expect(g.world.cut[k], true);
    expect(g.cuts, g.maxCuts - 1);
    // 끊긴 자리를 다시 그으면 이어지고 예산이 돌아온다
    g.slash(m.dx - n.dx, m.dy - n.dy, m.dx + n.dx, m.dy + n.dy);
    expect(g.world.cut[k], false);
    expect(g.cuts, g.maxCuts);
    g.slash(m.dx - n.dx, m.dy - n.dy, m.dx + n.dx, m.dy + n.dy);
    expect(g.world.cut[k], true);
    // 잇기: 점선 자리의 한쪽 룬에서 다른 쪽 룬으로
    final j = g.level.plan!.links.first;
    final s = g.level.slots[j];
    final a = g.pos(s.a), b = g.pos(s.b);
    expect(g.beginRuneDrag(a.dx, a.dy), true);
    g.moveRuneDrag(b.dx, b.dy);
    g.endRuneDrag(b.dx, b.dy);
    expect(g.world.off[g.world.baseLines + j], false);
    expect(g.links, g.maxLinks - 1);
    // 같은 자리를 다시 따라 끌면 점선으로 돌아간다
    expect(g.beginRuneDrag(b.dx, b.dy), true);
    g.endRuneDrag(a.dx, a.dy);
    expect(g.world.off[g.world.baseLines + j], true);
    expect(g.links, g.maxLinks);
  });

  testWidgets('막힌 상태에서 힌트를 누르면 되돌릴 수를 짚어 주고, 되돌리면 다시 풀이의 수를 준다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere(
        (s) => s.phase == Phase.learn && s.level.cuts == 1 && s.level.links == 0 && s.level.shells == 0 && s.level.plan!.launches.isEmpty && !s.level.isTutorial);
    g.start(i);
    closeCards(g);
    // 끊기 예산 1을 풀리지 않는 선에 써 버린다
    final wrong = cutCandidates(g.world).firstWhere((k) => !tryPrep(g.world.copyQuiet()..cutEdge(k), const [], const [], const [], const []));
    final e = g.level.edges[wrong];
    final m = (g.pos(e.a) + g.pos(e.b)) / 2;
    final d = g.pos(e.b) - g.pos(e.a);
    final n = Offset(-d.dy, d.dx) / d.distance * 20;
    g.slash(m.dx - n.dx, m.dy - n.dy, m.dx + n.dx, m.dy + n.dy);
    expect(g.world.cut[wrong], true);
    await tester.runAsync(g.requestHint);
    expect(g.hintNotice, HintStatus.deadEnd);
    expect(g.hintUndo, Move(MoveKind.cut, wrong));
    expect(g.hintMove, isNull);
    GamePainter(g).paint(Canvas(PictureRecorder()), const Size(390, 800)); // 되돌릴 수 표시가 예외 없이 그려진다
    // 짚어 준 자리를 다시 그어 되돌리면 표시가 사라지고, 힌트는 다시 풀이의 수를 준다
    g.slash(m.dx - n.dx, m.dy - n.dy, m.dx + n.dx, m.dy + n.dy);
    expect(g.world.cut[wrong], false);
    expect(g.hintUndo, isNull);
    await tester.runAsync(g.requestHint);
    expect(g.hintMove, Move(MoveKind.cut, g.level.plan!.cuts.first));
  });

  testWidgets('콜드 오픈: 첫 판은 설명 카드 없이 길잡이가 해방을 가리키고, 첫 세 판을 풀면 타이틀로', (tester) async {
    final g = await controller(tester, {});
    var ended = false;
    g.onColdOpenEnd = () => ended = true;
    g.start(0, coldOpen: true);
    expect(g.cardOpen, false);
    expect(g.hintView?.move.index, g.level.sources.first, reason: '길잡이가 기원 룬을 가리킨다');
    for (var n = 0; n < coldOpenCount && !ended; n++) {
      closeCards(g);
      final idx = g.levelIdx;
      // 도입 판은 저장된 풀이가 없으니 Dart 솔버로 구해 둔다
      final l = g.level;
      final sol = l.plan ?? () {
        final r = solveLevel(l, maxCuts: l.cuts, maxLinks: l.links, maxShells: l.shells)!;
        return Plan(cuts: r.cuts, links: r.links, shells: r.shells, launches: r.launches);
      }();
      applyPlan(g, sol);
      holdRelease(g);
      for (var k = 0; k < 600 && g.levelIdx == idx && !ended; k++) {
        g.advance(1 / 60);
      }
    }
    expect(ended, true);
    expect(g.store.titleSeen, true);
    await tester.pump(const Duration(seconds: 1));
  });
  testWidgets('설명 카드는 저절로 열리지 않고, 새 규칙이 있는 판은 물음표가 맥동하며, 카드를 닫으면 본 것으로 기록된다', (tester) async {
    final g = await controller(tester, {});
    for (var i = 0; i < coldOpenCount; i++) {
      g.start(i, coldOpen: true);
      expect(g.cardOpen, false, reason: '콜드 오픈 ${campaign[i].key}');
      expect(g.freshRules, isEmpty, reason: '콜드 오픈은 본 것으로 친다');
    }
    final ring = campaign.indexWhere((s) => s.level.lesson == 'ring');
    g.start(ring);
    expect(g.cardOpen, false);
    expect(g.freshRules, ['ring']);
    g.showHelp();
    expect(g.cardTotal, greaterThan(1), reason: '이 판의 규칙 전부');
    closeCards(g);
    expect(g.freshRules, isEmpty);
    for (var i = coldOpenCount; i < campaign.length; i++) {
      g.start(i);
      expect(g.cardOpen, false, reason: campaign[i].key);
    }
  });

  testWidgets('콜드 오픈: 첫 판은 해방 안내, 끊기 판에서 그냥 해방하면 저주 안내가 먼저 뜨고 길잡이는 그 뒤에', (tester) async {
    final g = await controller(tester, {});
    g.start(0, coldOpen: true);
    expect(g.caption, '기원 룬을 길게 누르세요');
    g.start(1, coldOpen: true);
    expect(g.caption, isNull, reason: '처음에는 조용히');
    holdRelease(g);
    for (var k = 0; k < 400 && g.state == PlayState.play; k++) {
      g.advance(1 / 60);
    }
    expect(g.state, PlayState.fail);
    expect(g.caption, '붉은 룬에 힘이 닿으면 실패합니다');
    // 준비 상태로 돌아온 뒤에도 안내가 남아 있는 동안은 길잡이가 나오지 않는다
    for (var k = 0; k < 90; k++) {
      g.advance(1 / 60);
    }
    expect(g.state, PlayState.play);
    expect(g.hintView, isNull);
    for (var k = 0; k < 180 && g.hintView == null; k++) {
      g.advance(1 / 60);
    }
    expect(g.hintView?.move.kind, MoveKind.cut);
    expect(g.caption, '선을 가로질러 그어 끊으세요');
    // 같은 안내는 한 번만
    holdRelease(g);
    for (var k = 0; k < 400 && g.state == PlayState.play; k++) {
      g.advance(1 / 60);
    }
    expect(g.caption, isNull);
  });

  testWidgets('오늘의 봉인: 세 판을 이어서 풀면 타이틀로 돌아가고, 그날의 기록만 남는다 (시도 제한 없음)', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    var ended = false;
    g.onChapterEnd = (_) => ended = true;
    final now = DateTime(2026, 10, 2, 9);
    final day = dailyDayOf(now);
    g.startDaily(now: now);
    expect(g.isDaily, true);
    expect(g.levelIdx, 0);
    final n = g.stages.length;
    // 첫 판에서 준비 없이 해방 → 실패해도 시도는 줄지 않는다
    expect(g.attemptsMax, 0);
    holdRelease(g);
    for (var k = 0; k < 400 && g.state == PlayState.play; k++) {
      g.advance(1 / 60);
    }
    expect(g.state, PlayState.fail);
    expect(g.attemptsLeft, -1);
    for (var k = 0; k < 120 && g.state == PlayState.fail; k++) {
      g.advance(1 / 60);
    }
    for (var i = 0; i < n; i++) {
      expect(g.levelIdx, i);
      expect(g.stage.daily, true);
      applyPlan(g, g.level.plan!);
      holdRelease(g);
      for (var k = 0; k < 900 && g.levelIdx == i && !ended; k++) {
        g.advance(1 / 60);
      }
      expect(g.store.dailyCleared(day), i + 1);
    }
    expect(ended, true, reason: '마지막 판 뒤에 돌아간다');
    expect(g.store.dailyCleared(day + 1), 0, reason: '다음 날은 처음부터');
    expect(campaign.any(g.store.isCleared), false, reason: '캠페인 기록은 건드리지 않는다');
    expect(g.store.lastStage, 0, reason: '이어 하기 자리도 그대로');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('오늘의 봉인: 오늘 풀던 자리에서 이어 하고, 날이 바뀌면 첫 판부터, 캠페인으로 돌아오면 캠페인 판이다', (tester) async {
    final now = DateTime(2026, 10, 2, 22);
    final day = dailyDayOf(now);
    final g = await controller(tester, {'v2.titleSeen': true, 'v2.daily.day': day, 'v2.daily.cleared': 1});
    g.startDaily(now: now);
    expect(g.levelIdx, 1);
    final today = g.level;
    g.startDaily(now: now.add(const Duration(hours: 3)));
    expect(g.levelIdx, 0);
    expect(identical(g.level, today), false);
    g.store.markDailyCleared(day, 2);
    g.startDaily(now: now);
    expect(g.levelIdx, 0, reason: '다 푼 날은 처음부터 다시');
    final i = campaign.indexWhere((s) => s.phase == Phase.learn);
    g.start(i);
    expect(g.isDaily, false);
    expect(g.stage, same(campaign[i]));
    expect(g.attemptsMax, 3);
  });
}
