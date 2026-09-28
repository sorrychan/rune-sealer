// GENERATED: tools/levelgen2/emit_dart2.py 가 만든 파일. 손으로 고치지 말 것.
// ignore_for_file: lines_longer_than_80_chars
import '../../core/v2/level.dart';

/// 1단계 손 판 (tools/levelgen2/hand2.py). 규칙 확인·테스트용이고, 6단계에서 유물별 도입 판으로 다시 쓴다.
/// 예산(끊기·잇기)은 Python 솔버의 최소 해.
const handLevelsV2 = <Level>[
  // 해방: 길게 누르면 봉인 룬을 거쳐 핵까지 흐른다
  Level(
    nodes: [RuneNode(0.2, 0.5, type: RuneType.source), RuneNode(0.5, 0.5), RuneNode(0.8, 0.5, type: RuneType.core)],
    edges: [Edge(0, 1), Edge(1, 2)],
    sources: [0], core: 2, need: 1, cuts: 0, links: 0, shells: 0,
    lesson: 'release',
  ),
  // 두 갈래: 핵은 두 번 받아야 찬다. 갈래가 둘
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.45, 0.28), RuneNode(0.45, 0.72), RuneNode(0.8, 0.5, type: RuneType.core)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3)],
    sources: [0], core: 3, need: 2, cuts: 0, links: 0, shells: 0,
    lesson: 'release',
  ),
  // 샘 막기: 저주로 가는 선 하나를 끊는다. 먹이 선(S-b)을 끊으면 핵이 덜 찬다
  Level(
    nodes: [RuneNode(0.15, 0.5, type: RuneType.source), RuneNode(0.45, 0.28), RuneNode(0.45, 0.62), RuneNode(0.8, 0.45, type: RuneType.core), RuneNode(0.45, 0.88, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(2, 4)],
    sources: [0], core: 3, need: 2, cuts: 1, links: 0, shells: 0,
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
  // 두 저주: 저주 주머니 입구를 끊고 점선으로 핵 이웃을 살린다
  Level(
    nodes: [RuneNode(0.5, 0.12, type: RuneType.source), RuneNode(0.3, 0.3), RuneNode(0.7, 0.3), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.5, 0.85, type: RuneType.core), RuneNode(0.18, 0.42, type: RuneType.conduit), RuneNode(0.08, 0.62), RuneNode(0.33, 0.68), RuneNode(0.2, 0.85, type: RuneType.curse), RuneNode(0.3, 0.5), RuneNode(0.82, 0.42, type: RuneType.conduit), RuneNode(0.92, 0.62), RuneNode(0.67, 0.68), RuneNode(0.8, 0.85, type: RuneType.curse), RuneNode(0.7, 0.5)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(3, 4), Edge(1, 5), Edge(5, 7), Edge(5, 6), Edge(6, 8), Edge(7, 8), Edge(5, 8), Edge(7, 4), Edge(9, 4), Edge(2, 10), Edge(10, 12), Edge(10, 11), Edge(11, 13), Edge(12, 13), Edge(10, 13), Edge(12, 4), Edge(14, 4)],
    slots: [LinkSlot(1, 9), LinkSlot(2, 14)],
    sources: [0], core: 4, need: 3, cuts: 2, links: 2, shells: 0,
    lesson: 'link',
  ),
];
