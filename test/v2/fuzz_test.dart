// Dart V2 엔진·솔버가 Python(rs2.py)과 같은 결과를 내는지 무작위 판으로 대조한다.
// 고정 자료: tools/levelgen2/fuzz_fixture.py 가 만든 test/v2/fixtures/fuzz.json (규칙을 바꾸면 다시 만들 것).
//   flutter test test/v2/fuzz_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/solver.dart';
import 'package:rune_seal/core/v2/world.dart';

Level levelOf(Map<String, dynamic> j) => Level(
      nodes: [
        for (final n in j['nodes'] as List)
          RuneNode((n[0] as num).toDouble(), (n[1] as num).toDouble(),
              type: RuneType.values.byName(n[2] as String), hp: n[3] as int, shield: n[4] as int, path: List<int>.from(n[5] as List)),
      ],
      edges: [for (final e in j['edges'] as List) Edge(e[0] as int, e[1] as int, directed: e[2] == 1, cursed: e[3] == 1)],
      slots: [for (final s in j['slots'] as List) LinkSlot(s[0] as int, s[1] as int)],
      sources: List<int>.from(j['sources'] as List),
      core: j['core'] as int,
      need: j['need'] as int,
    );

/// 준비 조합을 두고 해방해 끝까지. Python play()와 같은 순서(정화 → 끊기 → 잇기 → 껍데기).
World? playPrep(Level l, List<int> cuts, List<int> links, List<int> shells, List<int> launches) {
  final w = World(l);
  for (var j = 0; j < launches.length; j += 2) {
    if (!w.setDrop(launches[j], launches[j + 1])) return null;
  }
  for (final k in cuts) {
    if (!w.cutEdge(k)) return null;
  }
  for (final j in links) {
    if (!w.link(j)) return null;
  }
  for (final i in shells) {
    if (!w.addShell(i)) return null;
  }
  w.release();
  w.step(double.infinity);
  return w;
}

List<int> ints(dynamic v) => List<int>.from(v as List);

void main() {
  final data = (jsonDecode(File('test/v2/fixtures/fuzz.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();

  test('무준비 해방과 무작위 준비 조합의 결과가 Python과 같다', () {
    var n = 0;
    for (var i = 0; i < data.length; i++) {
      final j = data[i];
      final l = levelOf(j);
      final cases = [
        {'cuts': <int>[], 'links': <int>[], 'shells': <int>[], 'launches': <int>[], ...j['bare'] as Map<String, dynamic>},
        ...(j['preps'] as List).cast<Map<String, dynamic>>(),
      ];
      for (final c in cases) {
        final w = playPrep(l, ints(c['cuts']), ints(c['links']), ints(c['shells']), ints(c['launches']));
        expect(w, isNotNull, reason: 'board $i $c');
        expect([w!.got, w.failed, w.solved], [c['got'], c['failed'], c['solved']], reason: 'board $i $c');
        n++;
      }
    }
    expect(n, greaterThan(1000));
  });

  test('최소 해와 풀이 밀도가 Python과 같다', () {
    for (var i = 0; i < data.length; i++) {
      final j = data[i];
      final l = levelOf(j);
      final s = solveLevel(l, maxCuts: 3, maxLinks: 2, maxShells: j['maxShells'] as int);
      final want = j['solution'] as Map<String, dynamic>?;
      if (want == null) {
        expect(s, isNull, reason: 'board $i');
        continue;
      }
      expect(s, isNotNull, reason: 'board $i');
      expect([s!.cuts, s.links, s.shells, s.launches], [ints(want['cuts']), ints(want['links']), ints(want['shells']), ints(want['launches'])],
          reason: 'board $i');
      final d = density(l, s.cuts.length, s.links.length, s.shells.length);
      expect([d.good, d.total], [want['good'], want['total']], reason: 'board $i');
    }
  });
}
