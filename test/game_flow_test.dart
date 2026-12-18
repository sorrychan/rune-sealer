// 게임 컨트롤러 흐름 (V2): 길게 눌러 해방 → 판정 → 다음 판 / 실패하면 준비 상태로 돌아감 / 콜드 오픈.
//   flutter test test/game_flow_test.dart

import 'dart:ui' show PictureRecorder;

import 'package:flutter/widgets.dart' show Canvas, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/app/progress_store.dart';
import 'package:rune_seal/core/v2/hint.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/solver.dart';
import 'package:rune_seal/core/v2/world.dart';
import 'package:rune_seal/game/game_controller.dart';
import 'package:rune_seal/game/game_painter.dart';
import 'package:rune_seal/game/particle_pool.dart';
import 'package:rune_seal/game/rune_look.dart';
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

/// 화면에 그려지는 룬·선의 상태 전부 (엔진 상태 + 균열 수 + 번쩍임 타이머). 시간에 따라 도는 맥동은 들어 있지 않다.
String looks(GameController g) {
  final w = g.world;
  final b = StringBuffer('released=${w.released} got=${w.got} flying=${w.queue.length} fail=${w.failNode}/${w.failLine}\n');
  for (var i = 0; i < g.level.nodes.length; i++) {
    final v = g.vis[i];
    b.writeln('rune $i ${w.typeOf(i).name} broken=${w.broken[i]} relayed=${w.relayed[i]} hp=${w.hp[i]} cracks=${cracksOf(w, i)} sh=${w.sh[i]} '
        'shell=${w.shell[i]} drop=${w.drop[i]} spent=${w.spent[i]} '
        'vis=${[v.flash, v.vflash, v.vring, v.wob, v.cursed, v.press, v.core, v.lit, v.relay]}');
  }
  for (var k = 0; k < g.level.lineCount; k++) {
    final ev = g.lineVis[k];
    b.writeln('line $k cut=${w.cut[k]} off=${w.off[k]} cursed=${w.cursed[k]} passedAt=${w.passedAt[k]} vis=${[ev.cutT, ev.vpulse, ev.purT, ev.linkT, ev.failT]}');
  }
  return b.toString();
}

/// 선 [k]의 가운데를 가로질러 긋는다 (끊기, 끊긴 자리면 되돌리기).
void slashLine(GameController g, int k) {
  final e = g.level.edges[k];
  final m = (g.pos(e.a) + g.pos(e.b)) / 2;
  final d = g.pos(e.b) - g.pos(e.a);
  final n = Offset(-d.dy, d.dx) / d.distance * 12;
  g.slash(m.dx - n.dx, m.dy - n.dy, m.dx + n.dx, m.dy + n.dy);
}

void main() {
  testWidgets('구운 풀이를 두고 길게 눌러 해방하면 풀리고, 기록되며 다음 판으로 간다 (본편 판은 완벽이 없다)', (tester) async {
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
    expect(g.store.isPerfect(campaign[i]), false, reason: '본편 판에는 등급이 없다');
    await tester.pump(const Duration(seconds: 1)); // 클리어 진동의 두 번째 두드림 타이머
  });

  // ── 등급 판(심화 해독): 완벽 = 깰 수 있는 봉인 룬을 최대로 깼다 ──
  /// 해방한 뒤 판정(풀림·실패)이 날 때까지.
  void untilJudged(GameController g) {
    for (var k = 0; k < 900 && g.state == PlayState.play; k++) {
      g.advance(1 / 60);
    }
  }

  /// 클리어 연출이 끝나 기록되고 다른 판으로 넘어갈 때까지.
  void untilLeft(GameController g, int i) {
    for (var k = 0; k < 600 && g.levelIdx == i; k++) {
      g.advance(1 / 60);
    }
  }

  testWidgets('등급 판에서 구운 풀이(최대치 풀이)로 해방하면 봉인 눈금이 다 차고 완벽으로 기록된다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.gradeMax > 0);
    expect(i, greaterThanOrEqualTo(0));
    final stage = campaign[i];
    g.start(i);
    closeCards(g);
    expect(g.gradeMax, stage.gradeMax);
    expect(g.gradeMax, greaterThan(0));
    expect(g.sealsBroken, 0, reason: '해방 전에는 눈금이 비어 있다');
    GamePainter(g).paint(Canvas(PictureRecorder()), const Size(390, 800)); // 빈 눈금이 예외 없이 그려진다
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    expect(g.sealsBroken, g.gradeMax);
    expect(g.winPerfect, true);
    GamePainter(g).paint(Canvas(PictureRecorder()), const Size(390, 800)); // 다 찬 눈금
    untilLeft(g, i);
    expect(g.store.isCleared(stage), true);
    expect(g.store.isPerfect(stage), true);
    expect(g.gradeMax, campaign[g.levelIdx].gradeMax, reason: '판이 바뀌면 최대치도 그 판의 값이다');
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('등급 판을 최대치보다 적게 깨고 풀면 클리어만 기록된다', (tester) async {
    // 구운 풀이에서 끊는 선 하나만 바꿔, 풀리지만 봉인 룬이 덜 깨지는 풀이를 찾는다
    var i = -1;
    Plan? low;
    for (var c = 0; c < campaign.length && low == null; c++) {
      final s = campaign[c];
      if (s.gradeMax == 0) continue;
      final p = s.level.plan!;
      for (var at = 0; at < p.cuts.length && low == null; at++) {
        for (var k = 0; k < s.level.edges.length && low == null; k++) {
          if (p.cuts.contains(k)) continue;
          final q = Plan(cuts: [...p.cuts]..[at] = k, links: p.links, shells: p.shells, launches: p.launches);
          final w = World(s.level);
          for (final e in q.cuts) {
            w.cutEdge(e);
          }
          for (final j in q.links) {
            w.link(j);
          }
          for (final n in q.shells) {
            w.addShell(n);
          }
          for (var j = 0; j < q.launches.length; j += 2) {
            w.setDrop(q.launches[j], q.launches[j + 1]);
          }
          w.release();
          w.step(double.infinity);
          if (w.solved && w.brokenSeals < s.gradeMax) {
            i = c;
            low = q;
          }
        }
      }
    }
    expect(low, isNotNull, reason: '덜 깨지는 풀이가 있는 등급 판이 하나는 있어야 한다');
    final g = await controller(tester, {'v2.titleSeen': true});
    final stage = campaign[i];
    g.start(i);
    closeCards(g);
    applyPlan(g, low!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    expect(g.sealsBroken, lessThan(g.gradeMax));
    expect(g.winPerfect, false);
    untilLeft(g, i);
    expect([g.store.isCleared(stage), g.store.isPerfect(stage)], [true, false]);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('등급 판은 실패한 뒤에 최대치를 깨도 완벽이다 (실패는 완벽과 무관)', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.gradeMax > 0);
    final stage = campaign[i];
    g.start(i);
    closeCards(g);
    // 준비 없이 해방 → 실패 → 준비 상태로 복귀
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.fail);
    for (var k = 0; k < 120 && g.state == PlayState.fail; k++) {
      g.advance(1 / 60);
    }
    expect(g.state, PlayState.play);
    expect(g.sealsBroken, 0, reason: '복귀하면 눈금도 비워진다');
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    expect(g.winPerfect, true);
    untilLeft(g, i);
    expect(g.store.isPerfect(stage), true);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('등급 판에서 3단계 힌트를 본 뒤에는 최대치를 깨도 완벽이 아니다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.gradeMax > 0);
    final stage = campaign[i];
    g.start(i);
    closeCards(g);
    for (var n = 0; n < GameController.maxHintLevel; n++) {
      await tester.runAsync(g.requestHint);
    }
    expect(g.hintLevel, GameController.maxHintLevel);
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    expect(g.sealsBroken, g.gradeMax);
    expect(g.winPerfect, false);
    untilLeft(g, i);
    expect(g.store.isCleared(stage), true);
    expect(g.store.isPerfect(stage), false);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('3단계 힌트를 본 판은 나갔다 들어와도 완벽이 아니다. 한 번 풀고 나면 다시 완벽을 얻을 수 있다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.gradeMax > 0);
    final stage = campaign[i];
    g.start(i);
    closeCards(g);
    for (var n = 0; n < GameController.maxHintLevel; n++) {
      await tester.runAsync(g.requestHint);
    }
    expect(g.store.sawExactHint(stage), true);
    final p = await SharedPreferences.getInstance();
    expect(p.getStringList('v2.exactHint'), [stage.key], reason: '기기에 남는다');
    expect(g.store.exportBackup().toString().contains('exactHint'), false, reason: '백업에는 넣지 않는다');
    // 나갔다 다시 들어와 최대치 풀이로 푼다
    g.start(i);
    closeCards(g);
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect([g.state, g.sealsBroken == g.gradeMax, g.winPerfect], [PlayState.win, true, false]);
    untilLeft(g, i);
    expect([g.store.isCleared(stage), g.store.isPerfect(stage), g.store.sawExactHint(stage)], [true, false, false], reason: '풀면 힌트를 본 표시는 지워진다');
    // 다시 들어와 힌트 없이 풀면 완벽
    g.start(i);
    closeCards(g);
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.winPerfect, true);
    expect(g.store.isPerfect(stage), true);
    untilLeft(g, i);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('클리어와 완벽은 풀린 순간에 기록된다: 연출 중에 다시 하기를 해도 남는다 (오늘의 봉인 포함)', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.gradeMax > 0);
    final stage = campaign[i];
    g.start(i);
    closeCards(g);
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    g.restart();
    expect([g.levelIdx, g.state], [i, PlayState.play]);
    expect([g.store.isCleared(stage), g.store.isPerfect(stage)], [true, true]);
    final now = DateTime(2026, 10, 2, 9);
    g.startDaily(now: now);
    final day = g.store.exportBackup()['dailyDay'];
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    g.restart();
    expect(g.store.exportBackup()['dailyDay'], isNot(day), reason: '오늘의 봉인 첫 판이 기록됐다');
    expect(g.store.exportBackup()['dailyCleared'], 1);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('본편 판은 등급이 없다: 첫 해방에 풀어도 완벽이 아니고 눈금도 없다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    final i = campaign.indexWhere((s) => s.phase == Phase.learn && s.level.plan!.cuts.isNotEmpty);
    g.start(i);
    closeCards(g);
    expect(g.gradeMax, 0);
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    expect(g.winPerfect, false);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('오늘의 봉인에는 등급이 없다', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    g.startDaily(now: DateTime(2026, 10, 2, 9));
    expect(g.gradeMax, 0);
    applyPlan(g, g.level.plan!);
    holdRelease(g);
    untilJudged(g);
    expect(g.state, PlayState.win);
    expect(g.winPerfect, false);
    await tester.pump(const Duration(seconds: 1));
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
    // 나머지를 두고 다시 해방 → 풀린다 (본편 판이라 완벽은 기록되지 않는다)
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

  testWidgets('실패 복귀·되돌리기·다시 하기 뒤에는 모든 룬과 선이 해방 전 모습 그대로다 (상태별 밝기, v2-plan 13-4-1)', (tester) async {
    final g = await controller(tester, {'v2.titleSeen': true});
    void frames(int n) {
      for (var k = 0; k < n; k++) {
        g.advance(1 / 60);
      }
    }

    void paint() => GamePainter(g).paint(Canvas(PictureRecorder()), const Size(390, 800));
    // 해방한 뒤 힘이 선 [lines]개를 지나갈 때까지 (연쇄 한가운데)
    void untilPassed(int lines) {
      for (var k = 0; k < 600 && g.state == PlayState.play && g.world.passedAt.where((t) => t >= 0).length < lines; k++) {
        g.advance(1 / 60);
      }
    }

    void untilRearmed() {
      for (var k = 0; k < 900 && (g.state != PlayState.play || g.released); k++) {
        g.advance(1 / 60);
      }
      expect(g.state, PlayState.play);
      expect(g.released, false);
    }

    // 고리 관문 도입 판 + 룬 종류마다 한 판 (통로, 고리, 굴절의 재봉인, 방패, 껍데기, 정화)
    final picks = <String, bool Function(StageRef)>{
      '고리 관문 도입': (s) => s.level.lesson == 'ring',
      '고리 (I)': (s) => s.chapter.id == 1 && s.phase != Phase.intro && s.level.nodes.any((o) => o.isSeal && o.hp > 1),
      '통로 (II)': (s) => s.phase == Phase.mix && s.level.nodes.any((o) => o.isConduit) && s.level.plan!.cuts.isNotEmpty,
      '흐르는 선': (s) => s.phase == Phase.mix && s.level.edges.any((e) => e.directed),
      '방패': (s) => s.phase == Phase.mix && s.level.nodes.any((o) => o.type == RuneType.shield),
      '굴절': (s) => s.phase == Phase.mix && s.level.nodes.any((o) => o.type == RuneType.deflect),
      '껍데기': (s) => s.phase == Phase.mix && s.level.nodes.any((o) => o.isWarden),
      '정화': (s) => s.phase == Phase.mix && s.level.nodes.any((o) => o.isPurifier),
    };
    for (final e in picks.entries) {
      final i = campaign.indexWhere(e.value);
      expect(i, greaterThanOrEqualTo(0), reason: e.key);
      g.start(i);
      closeCards(g);
      frames(30);
      final fresh = looks(g);
      expect(fresh.contains('broken=true'), false, reason: e.key);

      // ① 준비 없이 해방 → 연쇄 중에는 모습이 달라지고(기원 소진·지나간 선) → 실패 → 준비 상태로 복귀하면 처음과 같다
      holdRelease(g);
      untilPassed(1);
      expect(g.world.passedAt.any((t) => t >= 0), true, reason: '${e.key}: 지나간 선이 기록된다');
      expect(looks(g), isNot(fresh), reason: e.key);
      paint();
      untilRearmed();
      expect(looks(g), fresh, reason: '${e.key}: 실패 복귀');
      paint();

      // ② 풀이를 다 두고 해방 → 연쇄 한가운데에서 다시 하기 → 처음과 같다
      applyPlan(g, g.level.plan ?? const Plan());
      holdRelease(g);
      untilPassed(2);
      expect(looks(g), isNot(fresh), reason: e.key);
      paint();
      g.restart();
      frames(1);
      expect(looks(g), fresh, reason: '${e.key}: 다시 하기');

      // ③ 선 하나만 끊고 해방 → 실패 복귀하면 끊어 둔 모습 그대로 → 끊은 자리를 다시 그어 되돌리면 처음과 같다
      final plan = g.level.plan;
      if (plan == null || plan.cuts.isEmpty || plan.cuts.length + plan.links.length + plan.shells.length + plan.launches.length < 2) continue;
      slashLine(g, plan.cuts.first);
      expect(g.world.cut[plan.cuts.first], true, reason: e.key);
      frames(60);
      final prepared = looks(g);
      holdRelease(g);
      untilPassed(1);
      untilRearmed();
      expect(looks(g), prepared, reason: '${e.key}: 실패 복귀(끊어 둔 선 유지)');
      slashLine(g, plan.cuts.first);
      frames(60);
      expect(looks(g), fresh, reason: '${e.key}: 되돌리기');
    }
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
