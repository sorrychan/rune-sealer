// V2 규칙 엔진·솔버: 규칙 동작과 손 판 최소 해.
//   flutter test test/v2/solver_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/solver.dart';
import 'package:rune_seal/core/v2/world.dart';
import 'package:rune_seal/levels/v2/hand_levels.dart';

/// 일직선 판: 기원 0 → … → 핵. [mid]는 가운데 룬들.
Level line(List<RuneNode> mid, {int need = 1, List<Edge>? edges}) {
  final nodes = [const RuneNode(0.1, 0.5, type: RuneType.source), ...mid, const RuneNode(0.9, 0.5, type: RuneType.core)];
  return Level(
    nodes: nodes,
    edges: edges ?? [for (var i = 0; i + 1 < nodes.length; i++) Edge(i, i + 1)],
    sources: const [0],
    core: nodes.length - 1,
    need: need,
  );
}

World run(Level l, [void Function(World w)? prep]) {
  final w = World(l);
  prep?.call(w);
  w.release();
  w.step(double.infinity);
  return w;
}

void main() {
  test('해방하면 봉인 룬을 거쳐 핵까지 흐르고, 해방은 한 번뿐이다', () {
    final l = line([const RuneNode(0.5, 0.5)]);
    final w = World(l);
    expect(w.release(), true);
    expect(w.release(), false);
    w.step(double.infinity);
    expect(w.got, 1);
    expect(w.solved, true);
    expect(w.broken[1], true);
  });

  test('화면용 기록: 금색 힘이 지나간 선에만 도착 시각이 남는다 (끊긴 선·닿지 않은 선은 -1)', () {
    // 기원 0 → a 1 → 핵 3, 곁가지 a → b 2 는 끊는다, 4 는 외딴 룬
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.4, 0.5), RuneNode(0.4, 0.9), RuneNode(0.8, 0.5, type: RuneType.core), RuneNode(0.8, 0.9)],
      edges: [Edge(0, 1), Edge(1, 3), Edge(1, 2), Edge(2, 4)],
      sources: [0],
      core: 3,
      need: 1,
    );
    final w = World(l);
    expect(w.passedAt, everyElement(-1));
    w.cutEdge(2);
    w.release();
    expect(w.passedAt, everyElement(-1), reason: '출발만 했고 아직 도착 전');
    w.step(double.infinity);
    expect(w.solved, true);
    expect(w.passedAt[0], closeTo(0.3, 1e-9));
    expect(w.passedAt[1], closeTo(0.7, 1e-9));
    expect(w.passedAt[2], -1);
    expect(w.passedAt[3], -1);
    // 저주에 닿은 선도 지나간 선이다 (어디서 샜는지 보여 준다)
    final f = run(line([const RuneNode(0.5, 0.5, type: RuneType.curse)]));
    expect(f.failed, true);
    expect(f.passedAt, [closeTo(0.4, 1e-9), -1]);
  });

  test('준비 동작은 해방 뒤에는 둘 수 없다', () {
    final l = line([const RuneNode(0.5, 0.5)]);
    final w = World(l)..release();
    expect(w.cutEdge(0), false);
    expect(w.addShell(1), false);
  });

  test('핵이 need보다 덜 받으면 실패, 남은 봉인 룬은 승패와 무관', () {
    // 기원 → a → 핵, 기원 → b(고리 2, 한 번만 맞음) → 핵
    const l = Level(
      nodes: [
        RuneNode(0.1, 0.5, type: RuneType.source),
        RuneNode(0.5, 0.3),
        RuneNode(0.5, 0.7, hp: 2),
        RuneNode(0.9, 0.5, type: RuneType.core),
      ],
      edges: [Edge(0, 1), Edge(1, 3), Edge(0, 2), Edge(2, 3)],
      sources: [0],
      core: 3,
      need: 2,
    );
    final w = run(l);
    expect(w.got, 1);
    expect(w.solved, false);
    expect(w.finished, true);
    const l1 = Level(nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.5, 0.3), RuneNode(0.5, 0.7, hp: 2), RuneNode(0.9, 0.5, type: RuneType.core)], edges: [Edge(0, 1), Edge(1, 3), Edge(0, 2), Edge(2, 3)], sources: [0], core: 3, need: 1);
    final w1 = run(l1);
    expect(w1.solved, true);
    expect(w1.broken[2], false); // 고리 룬이 남아도 승리
  });

  test('저주에 닿으면 핵이 이미 찼어도 실패', () {
    // 기원 → a → 핵(짧음), a → 저주(김)
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.3, 0.5), RuneNode(0.4, 0.5, type: RuneType.core), RuneNode(0.3, 0.95, type: RuneType.curse)],
      edges: [Edge(0, 1), Edge(1, 2), Edge(1, 3)],
      sources: [0],
      core: 2,
      need: 1,
    );
    final w = run(l);
    expect(w.got, 1);
    expect(w.failed, true);
    expect(w.failNode, 3);
    expect(run(l, (w) => w.cutEdge(2)).solved, true);
  });

  test('통로는 한 번만 전달하고 온 선으로는 되돌려 보내지 않는다', () {
    // 기원 - 통로 - 핵, 통로 - a - 핵 : 통로는 핵과 a로 한 번씩 보낸다 → 핵 2
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.4, 0.5, type: RuneType.conduit), RuneNode(0.6, 0.2), RuneNode(0.9, 0.5, type: RuneType.core)],
      edges: [Edge(0, 1), Edge(1, 3), Edge(1, 2), Edge(2, 3)],
      sources: [0],
      core: 3,
      need: 2,
    );
    final w = run(l);
    expect(w.relayed[1], true);
    expect(w.got, 2);
    expect(w.solved, true);
  });

  test('잇기: 점선 자리를 이으면 보통 선이 되고, 되돌리면 다시 점선', () {
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.5, 0.5), RuneNode(0.9, 0.5, type: RuneType.core)],
      edges: [Edge(0, 1)],
      slots: [LinkSlot(1, 2)],
      sources: [0],
      core: 2,
      need: 1,
    );
    expect(run(l).solved, false);
    expect(run(l, (w) => w.link(0)).solved, true);
    expect(run(l, (w) => w
          ..link(0)
          ..unlink(0)).solved, false);
    final w = World(l);
    expect(w.cutEdge(1), false, reason: '점선 자리는 끊기 대상이 아니다');
  });

  test('흐르는 선은 한쪽으로만 나른다', () {
    final fwd = line([const RuneNode(0.5, 0.5)], edges: const [Edge(0, 1, directed: true), Edge(1, 2, directed: true)]);
    final back = line([const RuneNode(0.5, 0.5)], edges: const [Edge(0, 1, directed: true), Edge(2, 1, directed: true)]);
    expect(run(fwd).solved, true);
    expect(run(back).got, 0);
  });

  test('방패 저주는 첫 힘을 흡수하고 두 번째에 실패', () {
    // 기원 → a, b → 방패 (a·b 둘 다 방패에 닿음) / 핵은 a에서
    const nodes = [
      RuneNode(0.1, 0.5, type: RuneType.source),
      RuneNode(0.4, 0.3),
      RuneNode(0.4, 0.7),
      RuneNode(0.7, 0.5, type: RuneType.shield),
      RuneNode(0.4, 0.05, type: RuneType.core),
    ];
    const l = Level(nodes: nodes, edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(1, 4)], sources: [0], core: 4, need: 1);
    expect(run(l).failed, true);
    final w = run(l, (w) => w.cutEdge(3));
    expect(w.solved, true);
    expect(w.sh[3], 0);
  });

  test('껍데기는 금색 힘을 한 번 막고, 걷으면 되돌아간다', () {
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.3, 0.5), RuneNode(0.3, 0.9, type: RuneType.curse), RuneNode(0.6, 0.5, type: RuneType.core), RuneNode(0.9, 0.9, type: RuneType.warden)],
      edges: [Edge(0, 1), Edge(1, 2), Edge(1, 3)],
      sources: [0],
      core: 3,
      need: 1,
      shells: 1,
    );
    expect(run(l).failed, true);
    expect(run(l, (w) => w.addShell(2)).solved, true);
    expect(run(l, (w) => w
          ..addShell(2)
          ..removeShell(2)).failed, true);
    expect(World(l).addShell(3), false, reason: '핵에는 씌울 수 없다');
    expect(World(l).addShell(0), false, reason: '기원에는 씌울 수 없다');
  });

  test('정화: 놓아 둔 구슬은 해방 순간 터져 붉은 선과 저주를 정화한다 (저주는 봉인 룬이 되어 전달)', () {
    // 기원 ~붉은 선~ x(저주) - 핵, 정화 룬 p 의 길: [1]
    const l = Level(
      nodes: [
        RuneNode(0.1, 0.5, type: RuneType.source),
        RuneNode(0.5, 0.5, type: RuneType.curse),
        RuneNode(0.9, 0.5, type: RuneType.core),
        RuneNode(0.5, 0.9, type: RuneType.purifier, path: [1]),
      ],
      edges: [Edge(0, 1, cursed: true), Edge(1, 2), Edge(3, 1)],
      sources: [0],
      core: 2,
      need: 1,
    );
    expect(run(l).failed, true);
    expect(run(l).failLine, 0);
    final w = run(l, (w) => w.setDrop(3, 0));
    expect(w.purified[1], true);
    expect(w.cursed[0], false);
    expect(w.solved, true);
    expect(World(l).cutEdge(0), false, reason: '붉은 선은 끊을 수 없다');
  });

  test('굴절: 보라 힘이 깨진 룬을 다시 봉인하면 다시 깨져 한 번 더 전달한다', () {
    // 기원 → a → 핵. 기원 → d(굴절) → a : d가 튕긴 보라 힘이 막 깨진 a를 다시 봉인하고,
    // 멀리 돌아온 금색 힘(기원 → b → a)이 a를 다시 깨 핵이 2. (보라 힘은 들어온 선으로는 되돌아가지 않는다)
    // tools/levelgen2/rs2.py 로 같은 판을 돌려 got=2 확인, 굴절 룬을 봉인 룬으로 바꾸면 got=1.
    const nodes = [
      RuneNode(0.1, 0.5, type: RuneType.source), // 0
      RuneNode(0.3, 0.5), // 1 a
      RuneNode(0.9, 0.5, type: RuneType.core), // 2
      RuneNode(0.2, 0.6, type: RuneType.deflect), // 3 d
      RuneNode(0.1, 0.95), // 4 b (멀리 돌아옴)
    ];
    const edges = [Edge(0, 1), Edge(1, 2), Edge(0, 3), Edge(3, 1), Edge(0, 4), Edge(4, 1)];
    final w = run(const Level(nodes: nodes, edges: edges, sources: [0], core: 2, need: 2));
    expect(w.got, 2);
    expect(w.solved, true);
    final plain = [for (final o in nodes) o.type == RuneType.deflect ? RuneNode(o.x, o.y) : o];
    expect(run(Level(nodes: plain, edges: edges, sources: const [0], core: 2, need: 2)).got, 1);
  });

  test('도입 판: 판의 예산 안에서 Dart 솔버가 푼 최소 해가 예산과 같다', () {
    for (final l in handLevelsV2) {
      final s = solveLevel(l, maxCuts: l.cuts, maxLinks: l.links, maxShells: l.shells);
      expect(s, isNotNull, reason: l.lesson);
      expect((s!.cuts.length, s.links.length, s.shells.length), (l.cuts, l.links, l.shells), reason: '${l.lesson} $s');
      expect(tryPrep(World(l), s.cuts, s.links, s.shells, s.launches), true);
    }
  });

  test('도입 판: 준비 동작이 없는 시연 판만 무준비로 풀린다', () {
    for (final l in handLevelsV2) {
      final demo = l.cuts + l.links + l.shells == 0 && (l.plan?.launches.isEmpty ?? true);
      expect(run(l).solved, demo, reason: '${l.lesson}');
    }
  });
}
