// GENERATED: tools/levelgen2/emit_dart2.py 가 만든 파일. 손으로 고치지 말 것.
// ignore_for_file: lines_longer_than_80_chars
import '../../core/v2/level.dart';

/// 유물 도입 판. 앞은 손으로 만든 판(tools/levelgen2/hand2.py), 뒤는 작은 문양에서 찾은 판(intro2.py).
/// 캠페인은 유물의 개념 id(lesson) 목록 순서대로, 같은 개념 안에서는 이 목록 순서대로 쓴다.
/// 예산(끊기·잇기·껍데기)은 최소 해. 준비 동작이 없는 판은 해방만 해 보는 시연 판이다.
const handLevelsV2 = <Level>[
  // 해방: 길게 누르면 봉인 룬을 거쳐 핵까지 흐른다
  Level(
    nodes: [RuneNode(0.2, 0.5, type: RuneType.source), RuneNode(0.5, 0.5), RuneNode(0.8, 0.5, type: RuneType.core)],
    edges: [Edge(0, 1), Edge(1, 2)],
    sources: [0], core: 2, need: 1, cuts: 0, links: 0, shells: 0,
    lesson: 'release',
  ),
  // 샘 막기: 저주로 가는 선 하나를 끊는다. 먹이 선(S-b)을 끊으면 핵이 덜 찬다
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.45, 0.28), RuneNode(0.45, 0.62), RuneNode(0.8, 0.45, type: RuneType.core), RuneNode(0.45, 0.88, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(2, 4)],
    sources: [0], core: 3, need: 2, cuts: 1, links: 0, shells: 0,
    lesson: 'cut',
  ),
  // 두 샘: 저주가 둘. 둘 다 막아야 핵이 찬다
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.45, 0.3), RuneNode(0.45, 0.7), RuneNode(0.8, 0.5, type: RuneType.core), RuneNode(0.45, 0.1, type: RuneType.curse), RuneNode(0.45, 0.9, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(1, 4), Edge(2, 5)],
    sources: [0], core: 3, need: 2, cuts: 2, links: 0, shells: 0,
    lesson: 'cut',
  ),
  // 병목: 저주에 닿는 선은 둘인데 끊기는 하나. 저주 쪽 주머니의 입구를 끊는다
  Level(
    nodes: [RuneNode(0.15, 0.45, type: RuneType.source), RuneNode(0.45, 0.22), RuneNode(0.5, 0.6), RuneNode(0.82, 0.42, type: RuneType.core), RuneNode(0.62, 0.8), RuneNode(0.84, 0.7), RuneNode(0.42, 0.86), RuneNode(0.76, 0.9, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(2, 4), Edge(4, 5), Edge(4, 6), Edge(5, 7), Edge(6, 7)],
    sources: [0], core: 3, need: 2, cuts: 1, links: 0, shells: 0,
    lesson: 'cut',
  ),
  // 통로: 통로는 깨지지 않고 한 번 전달한다
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.38, 0.5, type: RuneType.conduit), RuneNode(0.62, 0.28), RuneNode(0.62, 0.72), RuneNode(0.86, 0.5, type: RuneType.core), RuneNode(0.38, 0.84, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(1, 2), Edge(1, 3), Edge(2, 4), Edge(3, 4), Edge(1, 5)],
    sources: [0], core: 4, need: 2, cuts: 1, links: 0, shells: 0,
    lesson: 'conduit',
  ),
  // 잇기: 끊긴 쪽을 점선으로 잇는다
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.45, 0.3), RuneNode(0.45, 0.72), RuneNode(0.8, 0.5, type: RuneType.core)],
    edges: [Edge(0, 1), Edge(1, 3), Edge(2, 3)],
    slots: [LinkSlot(1, 2)],
    sources: [0], core: 3, need: 2, cuts: 0, links: 1, shells: 0,
    lesson: 'link',
  ),
  // 고리 관문: 고리 룬은 두 갈래에서 받아야 열린다. 먹이 선(S-b)을 끊으면 관문이 안 열린다
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.42, 0.28), RuneNode(0.42, 0.72), RuneNode(0.62, 0.55, hp: 2), RuneNode(0.85, 0.35, type: RuneType.core), RuneNode(0.42, 0.92, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 4), Edge(1, 3), Edge(2, 3), Edge(3, 4), Edge(2, 5)],
    sources: [0], core: 4, need: 2, cuts: 1, links: 0, shells: 0,
    lesson: 'ring',
  ),
  // 흐르는 선: 저주에서 나오는 화살표는 힘을 나르지 않는다. 끊을 곳은 하나
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.45, 0.3), RuneNode(0.45, 0.7), RuneNode(0.8, 0.5, type: RuneType.core), RuneNode(0.45, 0.1, type: RuneType.curse), RuneNode(0.45, 0.9, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(1, 4, directed: true), Edge(5, 2, directed: true)],
    sources: [0], core: 3, need: 2, cuts: 1, links: 0, shells: 0,
    lesson: 'dir',
  ),
  // 우회로: 핵의 세 이웃을 모두 살려야 한다. 저주 쪽 갈래(b)를 살리려면 저주 선을 끊고, e는 잇는다
  Level(
    nodes: [RuneNode(0.12, 0.5, type: RuneType.source), RuneNode(0.35, 0.25), RuneNode(0.35, 0.75), RuneNode(0.6, 0.2), RuneNode(0.6, 0.8, type: RuneType.conduit), RuneNode(0.85, 0.5, type: RuneType.core), RuneNode(0.6, 0.5), RuneNode(0.18, 0.88, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(3, 5), Edge(2, 7), Edge(2, 4), Edge(4, 5), Edge(6, 5)],
    slots: [LinkSlot(1, 6), LinkSlot(2, 6)],
    sources: [0], core: 5, need: 3, cuts: 1, links: 1, shells: 0,
    lesson: 'link',
  ),
  // 다시 봉인: 굴절 룬이 깨진 룬을 다시 봉인해 한 번 더 전달하게 한다
  Level(
    nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.3, 0.5), RuneNode(0.9, 0.5, type: RuneType.core), RuneNode(0.2, 0.6, type: RuneType.deflect), RuneNode(0.1, 0.95)],
    edges: [Edge(0, 1), Edge(1, 2), Edge(0, 3), Edge(3, 1), Edge(0, 4), Edge(4, 1)],
    sources: [0], core: 2, need: 2, cuts: 0, links: 0, shells: 0,
    lesson: 'deflect',
  ),
  // dir (intro2.py, dihedral2, 밀도 0.14)
  Level(
    nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.725, 0.5), RuneNode(0.275, 0.5), RuneNode(0.617, 0.232, type: RuneType.curse), RuneNode(0.383, 0.232), RuneNode(0.383, 0.768, type: RuneType.source), RuneNode(0.617, 0.768)],
    edges: [Edge(1, 0, directed: true), Edge(2, 0, directed: true), Edge(3, 4, directed: true), Edge(5, 6, directed: true), Edge(1, 3), Edge(2, 4), Edge(2, 5), Edge(1, 6)],
    sources: [5], core: 0, need: 2, cuts: 1, links: 0, shells: 0,
    plan: Plan(cuts: [4]),
    lesson: 'dir',
  ),
  // absorb (intro2.py, dihedral2, 밀도 0.38)
  Level(
    nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.5, 0.29), RuneNode(0.5, 0.71), RuneNode(0.785, 0.638, type: RuneType.shield), RuneNode(0.215, 0.638, type: RuneType.source), RuneNode(0.215, 0.362), RuneNode(0.785, 0.362)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(3, 6), Edge(4, 5), Edge(1, 5), Edge(1, 6), Edge(2, 3), Edge(2, 4)],
    sources: [4], core: 0, need: 2, cuts: 1, links: 0, shells: 0,
    plan: Plan(cuts: [2]),
    lesson: 'absorb',
  ),
  // absorb (intro2.py, dihedral3, 밀도 0.56)
  Level(
    nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.233, 0.346), RuneNode(0.767, 0.346), RuneNode(0.5, 0.808), RuneNode(0.166, 0.693, type: RuneType.shield), RuneNode(0.834, 0.693), RuneNode(0.5, 0.114, type: RuneType.source)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(2, 6), Edge(3, 4), Edge(3, 5), Edge(1, 6)],
    sources: [6], core: 0, need: 2, cuts: 1, links: 0, shells: 0,
    plan: Plan(cuts: [3]),
    lesson: 'absorb',
  ),
  // deflect (intro2.py, cyclic3, 밀도 0.22)
  Level(
    nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.768, 0.421), RuneNode(0.435, 0.772), RuneNode(0.297, 0.307), RuneNode(0.786, 0.665, type: RuneType.source), RuneNode(0.214, 0.665), RuneNode(0.5, 0.17, type: RuneType.deflect)],
    edges: [Edge(1, 4), Edge(2, 5), Edge(3, 6), Edge(0, 1), Edge(0, 2), Edge(0, 3), Edge(1, 6), Edge(2, 4), Edge(3, 5)],
    sources: [4], core: 0, need: 3, cuts: 1, links: 0, shells: 0,
    plan: Plan(cuts: [2]),
    lesson: 'deflect',
  ),
  // shell (intro2.py, dihedral3, 밀도 0.25)
  Level(
    nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.208, 0.331), RuneNode(0.792, 0.331), RuneNode(0.5, 0.837), RuneNode(0.179, 0.685, type: RuneType.source), RuneNode(0.821, 0.685, type: RuneType.curse), RuneNode(0.5, 0.13, type: RuneType.warden)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(2, 6), Edge(3, 4), Edge(3, 5), Edge(1, 6)],
    sources: [4], core: 0, need: 2, cuts: 0, links: 0, shells: 1,
    plan: Plan(shells: [5]),
    lesson: 'shell',
  ),
  // purify (intro2.py, mirror1, 밀도 0.67)
  Level(
    nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.846, 0.448, type: RuneType.purifier, path: [3, 4]), RuneNode(0.154, 0.448, type: RuneType.source), RuneNode(0.637, 0.204), RuneNode(0.363, 0.204)],
    edges: [Edge(3, 4, cursed: true), Edge(1, 3), Edge(2, 4), Edge(0, 3), Edge(0, 4)],
    sources: [2], core: 0, need: 2, cuts: 0, links: 0, shells: 0,
    plan: Plan(launches: [1, 0]),
    lesson: 'purify',
  ),
  // purify (intro2.py, mirror1, 밀도 0.67)
  Level(
    nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.619, 0.198), RuneNode(0.381, 0.198), RuneNode(0.5, 0.712), RuneNode(0.831, 0.464, type: RuneType.purifier, path: [1, 2]), RuneNode(0.169, 0.464, type: RuneType.source)],
    edges: [Edge(0, 3), Edge(1, 2, cursed: true), Edge(0, 1), Edge(0, 2), Edge(1, 4), Edge(2, 5)],
    sources: [5], core: 0, need: 2, cuts: 0, links: 0, shells: 0,
    plan: Plan(launches: [4, 0]),
    lesson: 'purify',
  ),
];
