/// 레벨 데이터 모델. 규칙 엔진(World), 솔버, 생성기, 화면이 모두 이 타입만 공유한다.
library;

enum RuneType {
  /// 금색 봉인 룬. 전부 깨면 클리어.
  seal,

  /// 붉은 저주 룬. 힘이 닿거나 누르면 실패.
  curse,

  /// 방패 저주. 첫 힘은 흡수, 두 번째에 실패.
  shield,

  /// 보라 굴절 룬. 받은 힘을 한 번 튕겨 보내 이웃 룬에 봉인 고리를 씌운다.
  deflect,
}

class RuneNode {
  final double x, y; // 0~1 정규화 좌표
  final RuneType type;
  final int hp; // 봉인 고리 수 (seal만 의미)
  final int shield; // 방패 수 (shield만 의미)

  const RuneNode(
    this.x,
    this.y, {
    this.type = RuneType.seal,
    this.hp = 1,
    this.shield = 1,
  });

  bool get isSeal => type == RuneType.seal;
  bool get isCurseLike => type == RuneType.curse || type == RuneType.shield;

  RuneNode copyWith({RuneType? type, int? hp, int? shield}) => RuneNode(
        x,
        y,
        type: type ?? this.type,
        hp: hp ?? this.hp,
        shield: shield ?? this.shield,
      );
}

class Edge {
  final int a, b;

  /// true면 a → b 한 방향으로만 힘이 흐른다.
  final bool directed;

  const Edge(this.a, this.b, {this.directed = false});

  bool touches(int i) => a == i || b == i;
  int other(int i) => a == i ? b : a;
}

class Hint {
  final int? tap; // 눌러야 할 룬 인덱스
  final int? cut; // 끊어야 할 선 인덱스
  const Hint({this.tap, this.cut});
}

class Level {
  final List<RuneNode> nodes;
  final List<Edge> edges;
  final int taps;
  final int cuts;
  final Hint? hint;

  /// 튜토리얼 챕터 id ('tap', 'ring', 'curse', 'dir', 'absorb', 'deflect').
  /// null이면 생성 레벨.
  final String? chapter;

  /// 굴절 첫 소개 단계: 재봉인 카드는 아직 보여주지 않는다.
  final bool deflectBasic;

  const Level({
    required this.nodes,
    required this.edges,
    required this.taps,
    required this.cuts,
    this.hint,
    this.chapter,
    this.deflectBasic = false,
  });

  bool get isTutorial => chapter != null;
}
