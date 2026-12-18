// 등급: 깨진 봉인 룬 수와 완벽 판정.
//   flutter test test/v2/grade_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v2/grade.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/world.dart';

World run(Level l, [void Function(World w)? prep]) {
  final w = World(l);
  prep?.call(w);
  w.release();
  w.step(double.infinity);
  return w;
}

const base = Level(
  nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.22, 0.326), RuneNode(0.78, 0.326), RuneNode(0.5, 0.272), RuneNode(0.135, 0.609, type: RuneType.curse), RuneNode(0.865, 0.609, type: RuneType.source)],
  edges: [Edge(0, 3), Edge(1, 3), Edge(2, 3), Edge(1, 4), Edge(2, 5), Edge(0, 1), Edge(0, 2)],
  sources: [5], core: 0, need: 2, cuts: 1,
);

void main() {
  test('끊는 자리에 따라 깨지는 봉인 룬 수가 다르다', () {
    final a = run(base, (w) => w.cutEdge(1)), b = run(base, (w) => w.cutEdge(3));
    expect([a.solved, a.brokenSeals], [true, 2]);
    expect([b.solved, b.brokenSeals], [true, 3]);
  });

  test('굴절로 다시 봉인된 룬은 세지 않는다', () {
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.3, 0.5), RuneNode(0.6, 0.5, type: RuneType.deflect), RuneNode(0.3, 0.8, type: RuneType.core), RuneNode(0.45, 0.4)],
      edges: [Edge(0, 1), Edge(1, 2), Edge(1, 3), Edge(1, 4), Edge(2, 4)],
      sources: [0], core: 3, need: 1,
    );
    final w = run(l);
    expect([w.solved, w.broken[4], w.brokenSeals], [true, false, 1]);
  });

  test('정화로 봉인이 된 저주는 깨져도 세지 않는다', () {
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.3, 0.5), RuneNode(0.5, 0.5, type: RuneType.curse), RuneNode(0.7, 0.5, type: RuneType.core), RuneNode(0.5, 0.2, type: RuneType.purifier, path: [2])],
      edges: [Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(4, 2)],
      sources: [0], core: 3, need: 1,
    );
    final w = run(l, (w) => w.setDrop(4, 0));
    expect([w.solved, w.broken[2], w.brokenSeals], [true, true, 1]);
  });

  test('완벽 판정: 등급 판에서 최대치를 깨고 3단계 힌트를 보지 않았을 때만', () {
    expect(isFullClear(gradeMax: 3, brokenSeals: 3, sawExactHint: false), true);
    expect(isFullClear(gradeMax: 3, brokenSeals: 2, sawExactHint: false), false);
    expect(isFullClear(gradeMax: 3, brokenSeals: 3, sawExactHint: true), false);
    expect(isFullClear(gradeMax: 0, brokenSeals: 5, sawExactHint: false), false, reason: '등급 판이 아니다');
    expect(isFullClear(gradeMax: 3, brokenSeals: 4, sawExactHint: false), true, reason: '구운 값보다 많이 깨도 완벽');
  });
}
