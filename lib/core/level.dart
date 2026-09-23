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

  /// 은백 수호 룬. 힘이 닿아도 아무 일 없고 누를 수도 없다.
  /// 여기서 보호막 껍데기를 끌어다 다른 룬에 씌운다 (개수는 [Level.shells]).
  warden,

  /// 담청 정화 룬 (침식 뒷면). 누르면 [RuneNode.path]를 따라 걷고, 걷는 동안 한 번 더 누르면
  /// 다음 룬에 닿는 순간 터진다(안 누르면 끝에서 터진다). 터진 자리에 닿은 붉은 선과 저주가 정화된다.
  purifier,
}

class RuneNode {
  final double x, y; // 0~1 정규화 좌표
  final RuneType type;
  final int hp; // 봉인 고리 수 (seal만 의미)
  final int shield; // 방패 수 (shield만 의미)

  /// 정화 룬이 걷는 경로: 이 룬 다음에 닿을 룬들을 순서대로 (이웃한 룬끼리 선으로 이어져 있어야 한다).
  final List<int> path;

  const RuneNode(
    this.x,
    this.y, {
    this.type = RuneType.seal,
    this.hp = 1,
    this.shield = 1,
    this.path = const [],
  });

  bool get isSeal => type == RuneType.seal;
  bool get isCurseLike => type == RuneType.curse || type == RuneType.shield;
  bool get isWarden => type == RuneType.warden;
  bool get isPurifier => type == RuneType.purifier;

  /// 힘을 받지 않는 룬 (수호·정화).
  bool get isInert => type == RuneType.warden || type == RuneType.purifier;

  RuneNode copyWith({RuneType? type, int? hp, int? shield, List<int>? path}) => RuneNode(
        x,
        y,
        type: type ?? this.type,
        hp: hp ?? this.hp,
        shield: shield ?? this.shield,
        path: path ?? this.path,
      );
}

class Edge {
  final int a, b;

  /// true면 a → b 한 방향으로만 힘이 흐른다.
  final bool directed;

  /// 붉은 선(침식). 힘이 닿으면 실패하고 끊을 수 없다. 정화 룬의 폭발로만 지워진다.
  final bool cursed;

  const Edge(this.a, this.b, {this.directed = false, this.cursed = false});

  bool touches(int i) => a == i || b == i;
  int other(int i) => a == i ? b : a;
}

/// 검증된 풀이 하나: 끊을 선, 보호막을 씌울 룬(같은 룬이 여러 번이면 여러 겹), 누를 룬 순서.
/// 유일한 정답은 아니다. 최소 해 가운데 하나다.
class Plan {
  final List<int> cuts, shells, taps;

  /// 정화 룬 출발: [룬, 터지는 경로 순번, 룬, 순번, …] 짝으로 납작하게. 순번은 path의 인덱스(0 = 첫 도착 룬).
  final List<int> launches;
  const Plan({this.cuts = const [], this.shells = const [], required this.taps, this.launches = const []});
}

class Hint {
  final int? tap; // 눌러야 할 룬 인덱스
  final int? cut; // 끊어야 할 선 인덱스
  final int? shell; // 보호막을 씌워야 할 룬 인덱스
  final int? launch; // 출발시켜야 할 정화 룬 인덱스
  const Hint({this.tap, this.cut, this.shell, this.launch});
}

/// 유물 안에서의 구간. 도입 → 익히기 → 섞기가 본편(회로의 줄기)이고, 심화 해독은 곁가지다.
enum Phase {
  /// 손으로 만든 튜토리얼. 실패해도 차감 없음, 길잡이 표시.
  intro,

  /// 새 규칙 위주의 작은 문양.
  learn,

  /// 이전 유물의 규칙과 섞인 중간 크기 문양.
  mix,

  /// 심화 해독: 화면을 채우는 큰 문양, 탭 수도 많다. 다음 유물 해금에 꼭 필요하지는 않다.
  deep,
}

extension PhaseTrack on Phase {
  /// 본편(회로의 줄기)에 속하는가.
  bool get isMain => this != Phase.deep;
}

/// 게임에서 최소 탭([Level.taps])에 더해 주는 여유 탭. 여유 안에서 풀면 해독, 최소 탭으로 풀면 완벽.
/// 도입·익히기 +1, 섞기·심화·데일리(null) +2. 끊기·보호막에는 여유가 없다.
int tapSlack(Phase? phase) => switch (phase) {
      Phase.intro || Phase.learn => 1,
      _ => 2,
    };

class Level {
  final List<RuneNode> nodes;
  final List<Edge> edges;
  final int taps;
  final int cuts;

  /// 쓸 수 있는 보호막 껍데기 수. 0이면 수호 룬이 없는 판.
  final int shells;
  final Hint? hint;

  /// 미리 계산해 둔 풀이 (구운 판·데일리). 없으면 힌트를 요청할 때 솔버로 구한다.
  final Plan? plan;

  /// 튜토리얼이 가르치는 개념 id ('tap', 'ring', 'curse', 'dir', 'absorb', 'deflect').
  /// null이면 생성 레벨.
  final String? lesson;

  /// 캠페인 위치. 캠페인 밖(데일리 등) 레벨은 chapterId 0.
  final int chapterId;
  final int stageIndex;
  final Phase? phase;

  /// 굴절 첫 소개 단계: 재봉인 카드는 아직 보여주지 않는다.
  final bool deflectBasic;

  const Level({
    required this.nodes,
    required this.edges,
    required this.taps,
    required this.cuts,
    this.shells = 0,
    this.hint,
    this.plan,
    this.lesson,
    this.chapterId = 0,
    this.stageIndex = 0,
    this.phase,
    this.deflectBasic = false,
  });

  bool get isTutorial => lesson != null;

  Level placedAt(int chapterId, int stageIndex, Phase phase) => Level(
        nodes: nodes,
        edges: edges,
        taps: taps,
        cuts: cuts,
        shells: shells,
        hint: hint,
        plan: plan,
        lesson: lesson,
        chapterId: chapterId,
        stageIndex: stageIndex,
        phase: phase,
        deflectBasic: deflectBasic,
      );
}
