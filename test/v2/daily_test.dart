// 오늘의 봉인(데일리) 판 검증: 풀이 재생, 하루 구성, 캠페인과 겹치지 않음, 날짜 → 하루치.
//   flutter test test/v2/daily_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/solver.dart';
import 'package:rune_seal/core/v2/world.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:rune_seal/levels/daily.dart';
import 'package:rune_seal/levels/v2/campaign_data.dart';
import 'package:rune_seal/levels/v2/daily_data.dart';

World play(Level l, Plan p) {
  final w = World(l);
  for (var j = 0; j < p.launches.length; j += 2) {
    expect(w.setDrop(p.launches[j], p.launches[j + 1]), true);
  }
  for (final k in p.cuts) {
    expect(w.cutEdge(k), true);
  }
  for (final j in p.links) {
    expect(w.link(j), true);
  }
  for (final i in p.shells) {
    expect(w.addShell(i), true);
  }
  w.release();
  w.step(double.infinity);
  return w;
}

/// 판의 모양: 룬 자리·종류와 선.
String shape(Level l) => [
      for (final o in l.nodes) '${o.x},${o.y},${o.type.name},${o.hp}',
      for (final e in l.edges) '${e.a}-${e.b}${e.directed ? 'd' : ''}${e.cursed ? 'c' : ''}',
      for (final s in l.slots) '${s.a}~${s.b}',
      'need${l.need}',
    ].join(' ');

void main() {
  final all = [for (final d in dailyDays) ...d];
  String keyOf(BakedStage s) => 'day ${dailyDays.indexWhere((d) => d.contains(s))} #${s.index}';

  test('풀은 4주 이상이고, 하루는 세 판: 서로 다른 유물의 규칙, 점수 오름차순, 섞기 둘 + 심화 하나', () {
    expect(dailyDays.length, greaterThanOrEqualTo(28));
    for (var d = 0; d < dailyDays.length; d++) {
      final day = dailyDays[d];
      expect(day.length, 3, reason: 'day $d');
      expect([for (final s in day) s.index], [0, 1, 2], reason: 'day $d');
      expect({for (final s in day) s.chapterId}.length, 3, reason: 'day $d 유물');
      expect(day[0].score <= day[1].score && day[1].score <= day[2].score, true, reason: 'day $d 점수');
      expect(day.where((s) => s.phase == Phase.deep).length, 1, reason: 'day $d');
      expect(day.where((s) => s.phase == Phase.mix).length, 2, reason: 'day $d');
    }
  });

  test('구운 풀이를 그대로 재생하면 풀리고, 예산은 풀이 크기와 같다', () {
    for (final s in all) {
      final l = s.level, p = l.plan!;
      expect([p.cuts.length, p.links.length, p.shells.length], [l.cuts, l.links, l.shells], reason: keyOf(s));
      final w = play(l, p);
      expect(w.solved, true, reason: '${keyOf(s)} got=${w.got}/${l.need} failed=${w.failed}');
    }
  });

  test('아무 준비 없이 해방하면 풀리지 않는다, need ≥ 2, 준비 동작은 둘 이상', () {
    for (final s in all) {
      final w = World(s.level)..release();
      w.step(double.infinity);
      expect(w.solved, false, reason: keyOf(s));
      expect(s.level.need, greaterThanOrEqualTo(2), reason: keyOf(s));
      final p = s.level.plan!;
      expect(p.cuts.length + p.links.length + p.shells.length + p.launches.length ~/ 2, greaterThanOrEqualTo(2), reason: keyOf(s));
    }
  });

  test('작은 판은 Dart 솔버로도 같은 최소 해·밀도가 나온다', () {
    var checked = 0;
    for (final s in all.where((s) => s.level.nodes.length <= 11)) {
      final l = s.level, p = l.plan!;
      final r = solveLevel(l, maxCuts: l.cuts, maxLinks: l.links, maxShells: l.shells);
      expect(r, isNotNull, reason: keyOf(s));
      expect([r!.cuts, r.links, r.shells, r.launches], [p.cuts, p.links, p.shells, p.launches], reason: keyOf(s));
      final d = density(l, l.cuts, l.links, l.shells);
      expect(d.good / d.total, closeTo(s.density, 1e-4), reason: keyOf(s));
      checked++;
    }
    expect(checked, greaterThan(20));
  });

  test('캠페인 판과도, 풀 안에서도 같은 판이 없다', () {
    final seen = {for (final b in bakedStages) shape(b.level)};
    for (final s in all) {
      expect(seen.add(shape(s.level)), true, reason: keyOf(s));
    }
  });

  test('대칭 궤도 번호가 룬·선 수와 맞는다', () {
    for (final s in all) {
      expect(s.nodeOrbit.length, s.level.nodes.length, reason: keyOf(s));
      expect(s.lineOrbit.length, s.level.lineCount, reason: keyOf(s));
    }
  });

  test('날짜 번호는 달력 날짜만 보고, 하루가 지나면 1 오른다', () {
    expect(dailyDayOf(DateTime(2026, 1, 1)), 0);
    expect(dailyDayOf(DateTime(2026, 10, 2, 0, 0, 1)), dailyDayOf(DateTime(2026, 10, 2, 23, 59, 59)));
    expect(dailyDayOf(DateTime(2026, 10, 3)), dailyDayOf(DateTime(2026, 10, 2)) + 1);
    expect(dailyDayOf(DateTime(2027, 1, 1)), 365);
    expect(dailyDayOf(DateTime.utc(2026, 10, 2, 12)), dailyDayOf(DateTime(2026, 10, 2)), reason: '시간대와 무관');
  });

  test('같은 날은 같은 세 판, 다음 날은 다른 판, 풀이 끝나면 처음으로 돌아간다', () {
    final n = dailyDays.length;
    final a = dailyRun(10), b = dailyRun(10), c = dailyRun(11);
    expect([for (final s in a) shape(s.level)], [for (final s in b) shape(s.level)]);
    expect([for (final s in a) shape(s.level)], isNot([for (final s in c) shape(s.level)]));
    expect([for (final s in dailyRun(10 + n)) shape(s.level)], [for (final s in a) shape(s.level)]);
    expect(dailyRun(-1).length, 3, reason: '시계가 2026년 앞이어도 판은 나온다');
    for (final (k, s) in a.indexed) {
      expect(s.daily, true);
      expect(s.key, 'daily-$k');
      expect(s.baked, same(dailyDays[10 % n][k]));
      expect(s.chapter.id, s.baked!.chapterId);
      expect(campaign.any((x) => x.daily), false);
    }
  });
}
