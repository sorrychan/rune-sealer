/// V2 레벨 데이터 모델 ("끌어서 준비하고, 길게 눌러 해방한다"). docs/rune_seal-v2-plan.md 13-2·13-6.
///
/// 탭이 없다. 준비 동작(끊기·잇기·껍데기·정화 자리)을 둔 뒤 기원 룬을 한 번 해방하고,
/// 연쇄가 멎었을 때 핵이 [Level.need] 이상 받았으면 승리.
library;

enum RuneType {
  /// 금색 봉인 룬. 힘을 받으면 깨지며 이웃 전부로 퍼뜨리고, 깨진 뒤에는 힘을 막는다(한 번 쓰는 중계점).
  /// 고리([RuneNode.hp] > 1)가 있으면 그만큼 받아야 깨진다. 남아도 승패와 무관하다.
  seal,

  /// 기원 룬: 힘의 출처. 길게 누르면 해방되어 이웃 전부로 힘을 보낸다. 판당 한 번.
  source,

  /// 핵: 받은 힘을 센다. [Level.need]만큼 받으면 승리. 힘을 내보내지 않는다.
  core,

  /// 통로: 한 번의 연쇄에서 한 번만 전달하고 온 선으로는 되돌려 보내지 않는다. 소모되지 않는다(모양).
  conduit,

  /// 붉은 저주 룬. 힘이 닿으면 실패.
  curse,

  /// 방패 저주. 첫 힘은 흡수, 두 번째에 실패.
  shield,

  /// 보라 굴절 룬. 받은 힘을 한 번 보라색으로 튕겨 이웃 봉인 룬에 고리를 씌우거나 깨진 룬을 다시 봉인한다.
  deflect,

  /// 은백 수호 룬. 힘을 받지 않는다. 여기서 껍데기를 끌어다 다른 룬에 씌운다(개수는 [Level.shells]).
  warden,

  /// 민트 정화 룬. 구슬을 [RuneNode.path] 위 칸에 놓아 두면 해방 순간 그 자리에서 터져
  /// 닿은 붉은 선과 저주를 정화한다(저주는 봉인 룬이 된다). 힘을 받지 않는다.
  purifier,
}

class RuneNode {
  final double x, y; // 0~1 정규화 좌표
  final RuneType type;
  final int hp; // 봉인 고리 수 (seal만 의미)
  final int shield; // 방패 수 (shield만 의미)

  /// 정화 룬의 구슬이 놓일 수 있는 칸: 이 룬 다음에 닿는 룬들을 순서대로 (이웃한 룬끼리 선으로 이어져 있어야 한다).
  final List<int> path;

  const RuneNode(this.x, this.y, {this.type = RuneType.seal, this.hp = 1, this.shield = 1, this.path = const []});

  bool get isSeal => type == RuneType.seal;
  bool get isSource => type == RuneType.source;
  bool get isCore => type == RuneType.core;
  bool get isConduit => type == RuneType.conduit;
  bool get isCurseLike => type == RuneType.curse || type == RuneType.shield;
  bool get isWarden => type == RuneType.warden;
  bool get isPurifier => type == RuneType.purifier;

  /// 힘을 받지 않는 룬 (수호·정화).
  bool get isInert => type == RuneType.warden || type == RuneType.purifier;

  /// 금색 힘을 내보내지 않는 룬. 이 룬에서 나가는 흐르는 선은 힘을 나를 수 없다.
  bool get isNonEmitting => isCurseLike || isCore || isInert;
}

class Edge {
  final int a, b;

  /// true면 a → b 한 방향으로만 힘이 흐른다.
  final bool directed;

  /// 붉은 선. 힘이 닿으면 실패하고 끊을 수 없다. 정화 룬의 폭발로만 지워진다.
  final bool cursed;

  const Edge(this.a, this.b, {this.directed = false, this.cursed = false});

  bool touches(int i) => a == i || b == i;
  int other(int i) => a == i ? b : a;
}

/// 이을 수 있는 점선 자리. 이으면 방향 없는 보통 선이 된다.
class LinkSlot {
  final int a, b;
  const LinkSlot(this.a, this.b);

  bool touches(int i) => a == i || b == i;
  int other(int i) => a == i ? b : a;
}

/// 검증된 풀이 하나(최소 해 가운데 하나). 해방은 항상 마지막이라 들어 있지 않다.
class Plan {
  final List<int> cuts, links, shells;

  /// 정화: [정화 룬, 터지는 경로 순번, …] 짝으로 납작하게.
  final List<int> launches;
  const Plan({this.cuts = const [], this.links = const [], this.shells = const [], this.launches = const []});
}

/// 유물 안에서의 구간. 도입 → 익히기 → 섞기가 본편(회로의 줄기)이고, 심화 해독은 곁가지다.
enum Phase { intro, learn, mix, deep }

extension PhaseTrack on Phase {
  bool get isMain => this != Phase.deep;
}

class Level {
  final List<RuneNode> nodes;
  final List<Edge> edges;
  final List<LinkSlot> slots;

  /// 기원 룬 인덱스. 지금은 길이 1만 쓴다(다중 기원은 뒤쪽 유물의 새 개념으로 미뤄 둠).
  final List<int> sources;

  /// 핵 인덱스와 필요한 힘.
  final int core, need;

  /// 준비 동작 예산 (= 최소 해).
  final int cuts, links, shells;

  /// 미리 계산해 둔 풀이. 없으면 힌트를 요청할 때 솔버로 구한다.
  final Plan? plan;

  /// 도입 판이 가르치는 개념 id. null이면 구운 판.
  final String? lesson;

  final int chapterId, stageIndex;
  final Phase? phase;

  const Level({
    required this.nodes,
    required this.edges,
    this.slots = const [],
    required this.sources,
    required this.core,
    required this.need,
    this.cuts = 0,
    this.links = 0,
    this.shells = 0,
    this.plan,
    this.lesson,
    this.chapterId = 0,
    this.stageIndex = 0,
    this.phase,
  });

  bool get isTutorial => lesson != null;

  /// 엔진이 쓰는 선 수: 처음 선 뒤에 점선 자리를 이어 붙인다. 자리 j의 선 인덱스 = edges.length + j.
  int get lineCount => edges.length + slots.length;

  Level placedAt(int chapterId, int stageIndex, Phase phase) => Level(
        nodes: nodes,
        edges: edges,
        slots: slots,
        sources: sources,
        core: core,
        need: need,
        cuts: cuts,
        links: links,
        shells: shells,
        plan: plan,
        lesson: lesson,
        chapterId: chapterId,
        stageIndex: stageIndex,
        phase: phase,
      );
}
