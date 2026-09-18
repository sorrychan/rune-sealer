/// 튜토리얼 레벨. 개념 하나당 3~5단계, 실패해도 차감 없음.
/// 웹 프로토타입 v3와 동일한 배치이며 solver_test.dart로 최소 해가 검증된다.
library;

import '../core/level.dart';

const handLevels = <Level>[
  // ── 1. 룬과 연쇄 ──
  Level(lesson: 'tap', nodes: [RuneNode(.28, .5), RuneNode(.72, .5)], edges: [Edge(0, 1)], taps: 1, cuts: 0, hint: Hint(tap: 0)),
  Level(lesson: 'tap', nodes: [RuneNode(.18, .5), RuneNode(.5, .5), RuneNode(.82, .5)], edges: [Edge(0, 1), Edge(1, 2)], taps: 1, cuts: 0, hint: Hint(tap: 0)),
  Level(
    lesson: 'tap',
    nodes: [RuneNode(.5, .22), RuneNode(.22, .5), RuneNode(.78, .5), RuneNode(.35, .8), RuneNode(.65, .8)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 4)],
    taps: 1, cuts: 0, hint: Hint(tap: 0),
  ),
  // ── 2. 겹겹의 봉인 ──
  Level(lesson: 'ring', nodes: [RuneNode(.3, .5), RuneNode(.7, .5, hp: 2)], edges: [Edge(0, 1)], taps: 2, cuts: 0, hint: Hint(tap: 0)),
  Level(
    lesson: 'ring',
    nodes: [RuneNode(.5, .52, hp: 2), RuneNode(.5, .16), RuneNode(.19, .78), RuneNode(.81, .78)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(0, 3)],
    taps: 2, cuts: 0, hint: Hint(tap: 1),
  ),
  Level(lesson: 'ring', nodes: [RuneNode(.2, .5), RuneNode(.5, .5, hp: 3), RuneNode(.8, .5)], edges: [Edge(0, 1), Edge(1, 2)], taps: 3, cuts: 0, hint: Hint(tap: 0)),
  // ── 3. 저주 룬과 선 끊기 ──
  Level(lesson: 'curse', nodes: [RuneNode(.18, .5), RuneNode(.5, .5), RuneNode(.82, .5, type: RuneType.curse)], edges: [Edge(0, 1), Edge(1, 2)], taps: 1, cuts: 1, hint: Hint(cut: 1)),
  Level(
    lesson: 'curse',
    nodes: [RuneNode(.2, .5), RuneNode(.5, .5), RuneNode(.8, .3), RuneNode(.8, .7, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(1, 2), Edge(1, 3)],
    taps: 1, cuts: 1, hint: Hint(cut: 2),
  ),
  Level(
    lesson: 'curse',
    nodes: [RuneNode(.22, .22), RuneNode(.78, .22, hp: 2), RuneNode(.78, .78), RuneNode(.22, .78), RuneNode(.5, .5, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(3, 0), Edge(4, 0), Edge(4, 2)],
    taps: 1, cuts: 2, hint: Hint(cut: 4),
  ),
  Level(
    lesson: 'curse',
    nodes: [RuneNode(.5, .2), RuneNode(.25, .5, hp: 2), RuneNode(.75, .5), RuneNode(.5, .8), RuneNode(.12, .82, type: RuneType.curse), RuneNode(.88, .82, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(1, 4), Edge(2, 5)],
    taps: 1, cuts: 2, hint: Hint(cut: 4),
  ),
  // ── 4. 흐르는 선 ──
  Level(lesson: 'dir', nodes: [RuneNode(.2, .5), RuneNode(.5, .5), RuneNode(.8, .5)], edges: [Edge(0, 1, directed: true), Edge(1, 2, directed: true)], taps: 1, cuts: 0, hint: Hint(tap: 0)),
  Level(
    lesson: 'dir',
    nodes: [RuneNode(.14, .5), RuneNode(.36, .24), RuneNode(.64, .24), RuneNode(.86, .5), RuneNode(.5, .76)],
    edges: [Edge(0, 1, directed: true), Edge(1, 2, directed: true), Edge(2, 3, directed: true), Edge(0, 4, directed: true), Edge(4, 3, directed: true)],
    taps: 1, cuts: 0, hint: Hint(tap: 0),
  ),
  Level(lesson: 'dir', nodes: [RuneNode(.2, .5), RuneNode(.5, .5), RuneNode(.8, .5, type: RuneType.curse)], edges: [Edge(0, 1), Edge(2, 1, directed: true)], taps: 1, cuts: 0, hint: Hint(tap: 0)),
  Level(
    lesson: 'dir',
    nodes: [RuneNode(.16, .24), RuneNode(.5, .16), RuneNode(.84, .24), RuneNode(.5, .5, type: RuneType.curse), RuneNode(.16, .78), RuneNode(.84, .78)],
    edges: [Edge(0, 1, directed: true), Edge(1, 2, directed: true), Edge(2, 5, directed: true), Edge(5, 4, directed: true), Edge(4, 0, directed: true), Edge(1, 3, directed: true), Edge(3, 4, directed: true)],
    taps: 1, cuts: 1, hint: Hint(cut: 5),
  ),
  // ── 5. 방패 저주 ──
  Level(lesson: 'absorb', nodes: [RuneNode(.2, .5), RuneNode(.5, .5), RuneNode(.8, .5, type: RuneType.shield)], edges: [Edge(0, 1), Edge(1, 2)], taps: 1, cuts: 0, hint: Hint(tap: 0)),
  Level(
    lesson: 'absorb',
    nodes: [RuneNode(.18, .3), RuneNode(.5, .2), RuneNode(.82, .3), RuneNode(.5, .64, type: RuneType.shield)],
    edges: [Edge(0, 1), Edge(1, 2), Edge(3, 0), Edge(3, 2)],
    taps: 1, cuts: 1, hint: Hint(cut: 2),
  ),
  Level(
    lesson: 'absorb',
    nodes: [RuneNode(.5, .45), RuneNode(.2, .25), RuneNode(.8, .25), RuneNode(.28, .8, type: RuneType.shield), RuneNode(.72, .8, type: RuneType.curse)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(0, 3), Edge(0, 4)],
    taps: 1, cuts: 1, hint: Hint(cut: 3),
  ),
  // ── 6. 굴절 룬 ──
  Level(
    lesson: 'deflect', deflectBasic: true,
    nodes: [RuneNode(.18, .5), RuneNode(.5, .5, type: RuneType.deflect), RuneNode(.82, .5)],
    edges: [Edge(0, 1), Edge(1, 2)],
    taps: 3, cuts: 0, hint: Hint(tap: 0),
  ),
  Level(
    lesson: 'deflect',
    nodes: [RuneNode(.18, .36), RuneNode(.82, .36), RuneNode(.5, .76, type: RuneType.deflect)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(2, 1)],
    taps: 2, cuts: 0, hint: Hint(tap: 0),
  ),
  Level(
    lesson: 'deflect',
    nodes: [RuneNode(.18, .36), RuneNode(.82, .36), RuneNode(.5, .76, type: RuneType.deflect)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(2, 1)],
    taps: 1, cuts: 1, hint: Hint(cut: 1),
  ),
  Level(
    lesson: 'deflect',
    nodes: [RuneNode(.18, .4), RuneNode(.5, .16), RuneNode(.82, .4), RuneNode(.5, .86), RuneNode(.5, .52, type: RuneType.deflect)],
    edges: [Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(4, 0), Edge(4, 1), Edge(4, 3)],
    taps: 1, cuts: 1, hint: Hint(cut: 5),
  ),
  // ── 7. 수호 룬과 보호막 ──
  Level(
    lesson: 'shell',
    nodes: [RuneNode(.2, .55), RuneNode(.5, .55), RuneNode(.8, .55, type: RuneType.curse), RuneNode(.5, .2, type: RuneType.warden)],
    edges: [Edge(0, 1), Edge(1, 2)],
    taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 2, tap: 0),
  ),
  Level(
    lesson: 'shell',
    nodes: [RuneNode(.2, .5), RuneNode(.5, .5), RuneNode(.8, .25, type: RuneType.curse), RuneNode(.8, .75, type: RuneType.curse), RuneNode(.2, .15, type: RuneType.warden)],
    edges: [Edge(0, 1), Edge(1, 2), Edge(1, 3)],
    taps: 1, cuts: 1, shells: 1, hint: Hint(shell: 3, cut: 1, tap: 0),
  ),
  Level(
    lesson: 'shell',
    nodes: [RuneNode(.18, .5), RuneNode(.45, .25), RuneNode(.45, .75), RuneNode(.75, .5, type: RuneType.curse), RuneNode(.85, .15, type: RuneType.warden)],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3)],
    taps: 1, cuts: 0, shells: 2, hint: Hint(shell: 3, tap: 0),
  ),
  Level(
    lesson: 'shell',
    nodes: [
      RuneNode(.5, .18), RuneNode(.2, .45), RuneNode(.8, .45, hp: 2), RuneNode(.5, .75),
      RuneNode(.5, .45, type: RuneType.curse), RuneNode(.85, .82, type: RuneType.shield), RuneNode(.15, .82, type: RuneType.warden),
    ],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3), Edge(2, 3), Edge(0, 4), Edge(2, 5), Edge(3, 5)],
    taps: 1, cuts: 1, shells: 1, hint: Hint(shell: 5, cut: 4, tap: 0),
  ),
  // ── 8. 침식과 정화 룬 (뒷면 첫 유물에서만) ──
  Level(
    lesson: 'purify',
    nodes: [RuneNode(.2, .5), RuneNode(.5, .5), RuneNode(.8, .5), RuneNode(.5, .2, type: RuneType.purifier, path: [1])],
    edges: [Edge(0, 1), Edge(1, 2, cursed: true), Edge(3, 1)],
    taps: 1, cuts: 0, hint: Hint(launch: 3, tap: 0), plan: Plan(taps: [0], launches: [3, 0]),
  ),
  Level(
    lesson: 'purify',
    nodes: [RuneNode(.1, .5), RuneNode(.3, .5), RuneNode(.5, .5), RuneNode(.7, .5), RuneNode(.9, .5), RuneNode(.5, .2, type: RuneType.purifier, path: [2, 3, 4])],
    edges: [Edge(0, 1), Edge(1, 2), Edge(2, 3, cursed: true), Edge(3, 4, cursed: true), Edge(5, 2)],
    taps: 1, cuts: 0, hint: Hint(launch: 5, tap: 0), plan: Plan(taps: [0], launches: [5, 1]),
  ),
  Level(
    lesson: 'purify',
    nodes: [RuneNode(.2, .5), RuneNode(.5, .5), RuneNode(.8, .5, type: RuneType.curse), RuneNode(.5, .2, type: RuneType.purifier, path: [1])],
    edges: [Edge(0, 1), Edge(1, 2), Edge(3, 1)],
    taps: 1, cuts: 0, hint: Hint(launch: 3, tap: 0), plan: Plan(taps: [0], launches: [3, 0]),
  ),
  Level(
    lesson: 'purify',
    nodes: [
      RuneNode(.5, .2), RuneNode(.2, .45, hp: 2), RuneNode(.8, .45), RuneNode(.5, .7),
      RuneNode(.5, .45, type: RuneType.curse), RuneNode(.15, .8, type: RuneType.purifier, path: [1, 3, 2]),
    ],
    edges: [Edge(0, 1), Edge(0, 2), Edge(1, 3, cursed: true), Edge(2, 3), Edge(0, 4), Edge(5, 1)],
    taps: 1, cuts: 1, hint: Hint(launch: 5, cut: 4, tap: 0), plan: Plan(cuts: [4], taps: [0], launches: [5, 0]),
  ),
];

class MechanicInfo {
  final String title;
  final String text;
  const MechanicInfo(this.title, this.text);
}

const mechanicInfo = <String, MechanicInfo>{
  'tutorial': MechanicInfo('연습 구간', '점이 이어진 구간은 연습입니다. 실패해도 잃는 것은 없고, 잠시 뒤 풀이 길잡이가 나타납니다. 새 규칙이 나올 때마다 몇 단계씩 익히고 지나갑니다.'),
  'tap': MechanicInfo('룬을 깨세요', '금색 룬을 누르면 봉인이 깨지고, 그 힘이 이어진 선을 따라 옆 룬으로 퍼집니다. 위쪽 금색 점은 남은 누르기 횟수입니다.'),
  'ring': MechanicInfo('겹겹의 봉인', '룬을 둘러싼 고리 하나마다 한 번 더 맞아야 깨집니다. 직접 누르기와 퍼져 온 힘 모두 고리를 한 겹씩 벗겨냅니다.'),
  'curse': MechanicInfo('저주 룬', '붉은 룬에 힘이 닿거나 직접 누르면 봉인 해제에 실패합니다.'),
  'cut': MechanicInfo('선 끊기', '화면을 긋듯 드래그하면 선이 끊어집니다. 청록 사선은 남은 끊기 횟수입니다. 위험한 곳으로 향하는 길을 먼저 끊으세요.'),
  'dir': MechanicInfo('흐르는 선', '화살표가 흐르는 선은 한쪽으로만 힘을 보냅니다. 반대쪽 룬이 깨져도 거꾸로 흐르지 않습니다.'),
  'absorb': MechanicInfo('방패 저주', '점선 방패를 두른 저주 룬은 첫 번째 힘을 흡수합니다. 두 번째 힘이 닿으면 실패하니, 한 줄은 남겨 둬도 됩니다.'),
  'deflect': MechanicInfo('굴절 룬', '보라색 룬은 받은 힘을 다른 선으로 튕겨 보냅니다. 튕겨 나간 보라색 힘이 닿은 금색 룬에는 봉인 고리가 하나 더 생깁니다. 한 번 눌러서 직접 확인해 보세요.'),
  'shell': MechanicInfo('수호 룬과 보호막', '은백색 수호 룬에서 껍데기를 끌어다 원하는 룬에 씌울 수 있습니다. 껍데기 한 겹은 닿는 힘을 한 번 막아 줍니다. 저주 룬에 씌우면 한 번은 안전하고, 봉인 룬에 씌우면 힘이 거기서 멈춥니다. 은백 점은 남은 껍데기 수입니다.'),
  'purify': MechanicInfo('침식과 정화', '붉게 침식된 선은 힘이 닿으면 실패하고 끊을 수도 없습니다. 담청색 정화 룬을 누르면 정해진 길을 따라 걷고, 걷는 동안 한 번 더 누르면 다음 룬에서 터집니다. 안 누르면 길 끝에서 터집니다. 터진 자리에 닿은 붉은 선과 저주 룬은 정화되어 보통 봉인 룬이 됩니다.'),
  'reseal': MechanicInfo('다시 봉인', '굴절 룬은 딱 한 번만 힘을 튕기고 빛을 잃습니다. 보라색 힘이 이미 깨진 룬에 닿으면 그 룬은 다시 봉인되니, 힘이 도착하는 순서를 지켜보세요.'),
};

/// 이 레벨에 등장하는 규칙 id 목록 (카드 표시 순서).
List<String> mechanicsOf(Level level) {
  final m = <String>[];
  if (level.isTutorial) m.add('tutorial');
  m.add('tap');
  if (level.nodes.any((o) => o.hp > 1)) m.add('ring');
  if (level.nodes.any((o) => o.isCurseLike)) m.add('curse');
  if (level.cuts > 0) m.add('cut');
  if (level.edges.any((ed) => ed.directed)) m.add('dir');
  if (level.nodes.any((o) => o.type == RuneType.shield)) m.add('absorb');
  if (level.shells > 0) m.add('shell');
  if (level.nodes.any((o) => o.isPurifier) || level.edges.any((ed) => ed.cursed)) m.add('purify');
  if (level.nodes.any((o) => o.type == RuneType.deflect)) {
    m.add('deflect');
    if (!level.deflectBasic) m.add('reseal');
  }
  return m;
}
