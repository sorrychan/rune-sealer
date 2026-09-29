/// 규칙 카드 (V2). 저절로 열리지 않고 물음표 버튼으로 본다. 카드마다 시연(lib/game/rule_demo.dart) + 제목 + 한 줄.
library;

import '../core/v2/level.dart';

class MechanicInfo {
  final String title;
  final String text;
  const MechanicInfo(this.title, this.text);
}

const mechanicInfo = <String, MechanicInfo>{
  'release': MechanicInfo('룬 해방', '기원 룬을 길게 누르면 힘이 퍼져 핵을 채웁니다.'),
  'curse': MechanicInfo('저주 룬', '붉은 룬에 힘이 닿으면 실패합니다.'),
  'cut': MechanicInfo('선 끊기', '선을 그어 끊습니다. 끊긴 자리를 다시 그으면 이어집니다.'),
  'ring': MechanicInfo('고리 관문', '고리 수만큼 힘을 받아야 깨집니다.'),
  'link': MechanicInfo('점선 잇기', '점선을 따라 룬에서 룬으로 끌면 선이 됩니다.'),
  'conduit': MechanicInfo('통로', '힘을 한 번 그대로 전달하고 깨지지 않습니다.'),
  'dir': MechanicInfo('흐르는 선', '화살표 방향으로만 힘이 갑니다.'),
  'absorb': MechanicInfo('방패 저주', '첫 힘은 흡수하고, 두 번째 힘에 실패합니다.'),
  'deflect': MechanicInfo('굴절 룬', '힘을 보라색으로 튕겨 냅니다. 보라 힘은 깨진 룬을 다시 봉인합니다.'),
  'shell': MechanicInfo('껍데기', '수호 룬에서 끌어 씌우면 힘을 한 번 막습니다.'),
  'purify': MechanicInfo('정화', '구슬을 길 위에 놓아 두면 해방 순간 터져 붉은 것을 정화합니다.'),
};

/// 이 판에 등장하는 규칙 id 목록 (카드 표시 순서).
List<String> mechanicsOf(Level level) {
  final m = <String>[];
  m.add('release');
  if (level.nodes.any((o) => o.type == RuneType.curse || o.type == RuneType.shield)) m.add('curse');
  if (level.cuts > 0) m.add('cut');
  if (level.nodes.any((o) => o.isSeal && o.hp > 1)) m.add('ring');
  if (level.slots.isNotEmpty) m.add('link');
  if (level.nodes.any((o) => o.isConduit)) m.add('conduit');
  if (level.edges.any((ed) => ed.directed)) m.add('dir');
  if (level.nodes.any((o) => o.type == RuneType.shield)) m.add('absorb');
  if (level.nodes.any((o) => o.type == RuneType.deflect)) m.add('deflect');
  if (level.shells > 0 || level.nodes.any((o) => o.isWarden)) m.add('shell');
  if (level.nodes.any((o) => o.isPurifier) || level.edges.any((ed) => ed.cursed)) m.add('purify');
  return m;
}
