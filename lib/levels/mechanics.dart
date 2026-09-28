/// 규칙 설명 카드 (V2). 도입 판이 가르치는 규칙 하나만 그 판에서 한 번 열리고(콜드 오픈은 카드 없이 한 줄 안내),
/// HUD를 길게 누르면 그 판의 카드를 다시 본다. 감각 계획 5단계에서 글 대신 짧은 시연으로 바뀐다.
library;

import '../core/v2/level.dart';

class MechanicInfo {
  final String title;
  final String text;
  const MechanicInfo(this.title, this.text);
}

const mechanicInfo = <String, MechanicInfo>{
  'release': MechanicInfo('룬 해방', '기원 룬을 길게 누르면 힘이 퍼집니다. 가운데 핵을 채우면 해독됩니다.'),
  'curse': MechanicInfo('저주 룬', '붉은 룬에 힘이 닿으면 실패합니다.'),
  'cut': MechanicInfo('선 끊기', '해방하기 전에 선을 그어 끊습니다. 청록 사선은 남은 횟수입니다.'),
  'ring': MechanicInfo('고리 관문', '고리 수만큼 힘을 받아야 깨집니다.'),
  'link': MechanicInfo('점선 잇기', '점선을 따라 룬에서 룬으로 끌면 선이 생깁니다. 다시 끌면 되돌아갑니다.'),
  'conduit': MechanicInfo('통로', '회색 점은 힘을 한 번 그대로 전달하고, 깨지지 않습니다.'),
  'dir': MechanicInfo('흐르는 선', '화살표가 흐르는 선은 그 방향으로만 힘을 보냅니다.'),
  'absorb': MechanicInfo('방패 저주', '방패를 두른 저주는 첫 힘을 흡수하고, 두 번째 힘에 실패합니다.'),
  'deflect': MechanicInfo('굴절 룬', '보라 룬은 힘을 튕겨 보냅니다. 보라 힘은 금색 룬에 고리를 더하고, 깨진 룬은 다시 봉인합니다.'),
  'shell': MechanicInfo('수호 룬과 껍데기', '수호 룬의 껍데기를 끌어 씌우면 힘을 한 번 막습니다.'),
  'purify': MechanicInfo('붉은 선과 정화', '붉은 선에 닿아도 실패합니다. 정화 구슬을 길 위에 놓아 두면 해방 순간 터져 붉은 것을 정화합니다.'),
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
