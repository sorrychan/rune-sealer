// 규칙 엔진·솔버 검증. 웹 프로토타입(JS)에서 확인한 값과 같아야 한다.
//   flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v1/generator.dart';
import 'package:rune_seal/core/v1/level.dart';
import 'package:rune_seal/core/v1/solver.dart';
import 'package:rune_seal/core/v1/world.dart';
import 'package:rune_seal/levels/v1/hand_levels.dart';

void main() {
  test('모든 튜토리얼 레벨은 설정된 탭·끊기 수가 최소 해와 일치한다', () {
    for (var i = 0; i < handLevels.length; i++) {
      final L = handLevels[i];
      final r = solveLevel(L, 5, L.cuts, 2000000, L.shells);
      expect(r, isNotNull, reason: 'level ${i + 1} unsolvable');
      expect(r!.taps, L.taps, reason: 'level ${i + 1} taps');
      expect(r.cuts, L.cuts, reason: 'level ${i + 1} cuts');
      expect(r.shells, L.shells, reason: 'level ${i + 1} shells');
    }
  });

  test('저주 3단계: 잘못된 선을 끊으면 실패한다', () {
    final L = handLevels[7];
    for (final (k, ok) in [(1, false), (2, true)]) {
      final w = World(L);
      w.cut[k] = true;
      w.tap(0);
      w.step(double.infinity);
      expect(w.solved, ok, reason: 'cut $k');
    }
  });

  test('굴절 가이드 2: 반대편 룬이 깨졌다가 다시 봉인된다', () {
    final L = handLevels[18];
    final log = <String>[];
    final w = World(L, _Log(log));
    w.tap(0);
    w.step(double.infinity);
    expect(log, ['break0', 'deflect2', 'break1', 'reseal1']);
    expect(w.solved, false);
    w.now = 0;
    w.tap(1);
    w.step(double.infinity);
    expect(w.solved, true);
  });

  test('굴절 실전: 끊기 5 + 아무 룬 탭만 정답', () {
    final L = handLevels[20];
    for (var k = 3; k <= 5; k++) {
      final w = World(L);
      w.cut[k] = true;
      w.tap(0);
      w.step(double.infinity);
      expect(w.solved, k == 5, reason: 'cut $k');
    }
  });

  test('보호막: 껍데기 한 겹이 힘을 한 번 흡수한다', () {
    final L = handLevels.firstWhere((l) => l.lesson == 'shell');
    final bare = World(L);
    bare.tap(0);
    bare.step(double.infinity);
    expect(bare.failed, true, reason: '껍데기 없이는 저주에 닿아 실패');

    final log = <String>[];
    final w = World(L, _Log(log));
    expect(w.addShell(3), false, reason: '수호 룬에는 씌울 수 없다');
    expect(w.addShell(2), true);
    w.tap(0);
    w.step(double.infinity);
    expect(log, ['break0', 'break1', 'shell2']);
    expect(w.solved, true);
  });

  test('보호막: 봉인 룬에 씌우면 힘이 거기서 멈춘다', () {
    final L = handLevels.firstWhere((l) => l.lesson == 'shell');
    final w = World(L);
    w.addShell(1);
    w.tap(0);
    w.step(double.infinity);
    expect(w.broken[1], false);
    expect(w.failed, false);
    expect(w.solved, false);
  });

  test('정화 룬: 붉은 선은 힘이 닿으면 실패하고, 터뜨리면 지워진다', () {
    final L = handLevels.firstWhere((l) => l.lesson == 'purify');
    final bare = World(L);
    bare.tap(0);
    bare.step(double.infinity);
    expect(bare.failed, true, reason: '붉은 선을 지나는 힘은 실패');

    final log = <String>[];
    final w = World(L, _Log(log));
    expect(w.cutEdge(1), false, reason: '붉은 선은 끊을 수 없다');
    expect(w.launch(3), true);
    w.step(double.infinity);
    expect(log, ['purify3@1']);
    expect(w.cursed[1], false);
    w.now = 0;
    w.tap(0);
    w.step(double.infinity);
    expect(w.solved, true);
  });

  test('정화 룬: 걷는 중에 한 번 더 누르면 다음 룬에서 터진다', () {
    final L = handLevels.where((l) => l.lesson == 'purify').elementAt(1); // 경로 [2, 3, 4], 붉은 선 2-3, 3-4
    final w = World(L);
    expect(w.launch(5), true); // 끝(4)에서 터질 예정
    w.step(0.05); // 첫 걸음 도중
    expect(w.walkTarget[5], 0);
    w.step(double.infinity); // 2에 닿고 3으로 향한다 … 끝까지
    expect(w.spent[5], true);
    expect(w.cursed[2], true, reason: '끝(4)에서 터지면 2-3은 남는다');

    final w2 = World(L);
    w2.launch(5);
    w2.step(0.05);
    w2.explodeNext(5); // 다음 룬 = 2 에서 터진다
    w2.step(double.infinity);
    expect(w2.cursed[2], false);
    expect(w2.cursed[3], true);
  });

  test('정화 룬: 끌어서 바로 터뜨리기(purifyAt)는 걸어서 그 순번에서 터진 것과 같다', () {
    for (final L in handLevels.where((l) => l.nodes.any((o) => o.isPurifier))) {
      for (var p = 0; p < L.nodes.length; p++) {
        if (!L.nodes[p].isPurifier) continue;
        for (var at = 0; at < L.nodes[p].path.length; at++) {
          final walked = World(L), dropped = World(L);
          expect(walked.launch(p, at), true);
          walked.step(double.infinity);
          expect(dropped.purifyAt(p, at), true);
          expect(dropped.queue, isEmpty);
          expect(dropped.cursed, walked.cursed, reason: '$p@$at');
          expect(dropped.purified, walked.purified, reason: '$p@$at');
          expect(dropped.hp, walked.hp, reason: '$p@$at');
          expect(dropped.spent, walked.spent, reason: '$p@$at');
          expect(dropped.purifyAt(p, at), false, reason: '한 번만 쓸 수 있다');
        }
      }
    }
  });

  test('정화 룬: 터진 자리에 닿은 저주는 봉인 룬이 되어 깨야 한다', () {
    final L = handLevels.where((l) => l.lesson == 'purify').elementAt(2);
    final w = World(L);
    w.launch(3);
    w.step(double.infinity);
    expect(w.purified[2], true);
    expect(w.isSealAt(2), true);
    w.now = 0;
    w.tap(0);
    w.step(double.infinity);
    expect(w.broken[2], true);
    expect(w.solved, true);
  });

  test('생성기는 같은 시드에 같은 레벨을 내고 풀 수 있다', () {
    for (var k = 0; k < 12; k++) {
      final a1 = generateLevel('2026-9-17#$k/0', k);
      final a2 = generateLevel('2026-9-17#$k/0', k);
      expect(a1, isNotNull, reason: 'gen $k');
      expect(a1!.nodes.length, a2!.nodes.length);
      expect(a1.taps, a2.taps);
      final r = solveLevel(a1, a1.taps, a1.cuts, 200000);
      expect(r, isNotNull, reason: 'gen $k unsolvable at set limits');
      expect(a1.nodes.every((o) => o.isSeal || o.type != RuneType.seal), true);
    }
  });
}

class _Log implements WorldFx {
  final List<String> log;
  _Log(this.log);
  @override
  void onBreak(int i) => log.add('break$i');
  @override
  void onRing(int i) => log.add('ring$i');
  @override
  void onReseal(int i) => log.add('reseal$i');
  @override
  void onAbsorb(int i) => log.add('absorb$i');
  @override
  void onDeflect(int i) => log.add('deflect$i');
  @override
  void onShellAbsorb(int i) => log.add('shell$i');
  @override
  void onPurify(int p, int at, List<int> edges, List<int> nodes) => log.add('purify$p@$at');
  @override
  void onFail(int i) => log.add('fail');
}
