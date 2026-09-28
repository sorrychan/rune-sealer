// GENERATED: tools/levelgen/emit_dart.py 가 만든 파일. 손으로 고치지 말 것.
    // 대칭 문양 생성 → C 솔버로 최소 해·풀이 밀도 계산 → Python 엔진으로 재생 검증한 판들이다.
    // ignore_for_file: lines_longer_than_80_chars
    import '../../core/v1/level.dart';

    /// 미리 구운 캠페인 판 하나.
    class BakedStage {
      final Phase phase;
      final Level level;

      /// 난이도 점수 (구간 안에서 오름차순) 와 풀이 밀도 (성공하는 조합의 비율. 낮을수록 생각이 필요).
      final double score, density;

      /// 문양의 대칭군 (예: dihedral5 = 5각 거울 대칭, cyclic4 = 4회전).
      final String pattern;

      /// 대칭 궤도 번호 (룬별·선별). 같은 번호끼리는 문양의 대칭으로 서로 겹치는 자리다.
      final List<int> nodeOrbit, edgeOrbit;

      /// 검증된 최소 해 (level.plan): 끊을 선, 보호막을 씌울 룬, 누를 룬 순서.
      List<int> get cutSet => level.plan!.cuts;
      List<int> get shellSet => level.plan!.shells;
      List<int> get tapOrder => level.plan!.taps;

      const BakedStage({
        required this.phase,
        required this.level,
        required this.score,
        required this.density,
        required this.pattern,
        required this.nodeOrbit,
        required this.edgeOrbit,
      });
    }

    
/// 앞면(봉인). 유물 id → 판 목록.
const bakedStages = <int, List<BakedStage>>{
  1: [
    BakedStage(
      phase: Phase.learn, score: 4.63, density: 0.1905, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.261, 0.505, hp: 2), RuneNode(0.739, 0.505, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.683, 0.725, hp: 2), RuneNode(0.317, 0.725, hp: 2), RuneNode(0.5, 0.273)],
        edges: [Edge(0, 4), Edge(1, 3), Edge(2, 5), Edge(0, 2), Edge(1, 2), Edge(0, 5), Edge(1, 5), Edge(3, 4)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(tap: 2),
        plan: Plan(taps: [2, 3]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 4.83, density: 0.1786, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.757, hp: 2), RuneNode(0.859, 0.525), RuneNode(0.141, 0.525), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.5, 0.199), RuneNode(0.227, 0.216), RuneNode(0.773, 0.216)],
        edges: [Edge(0, 3), Edge(4, 5), Edge(4, 6), Edge(3, 4), Edge(1, 6), Edge(2, 5), Edge(1, 3), Edge(2, 3)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.09, density: 0.1429, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.288, 0.5, hp: 2), RuneNode(0.712, 0.5, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.826, 0.317), RuneNode(0.174, 0.317), RuneNode(0.174, 0.683), RuneNode(0.826, 0.683)],
        edges: [Edge(0, 2), Edge(1, 2), Edge(0, 4), Edge(1, 3), Edge(1, 6), Edge(0, 5), Edge(3, 6), Edge(4, 5)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(tap: 3),
        plan: Plan(taps: [3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.24, density: 0.2976, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.748, hp: 2), RuneNode(0.285, 0.376, hp: 2), RuneNode(0.715, 0.376, hp: 2), RuneNode(0.204, 0.671), RuneNode(0.796, 0.671), RuneNode(0.5, 0.158), RuneNode(0.5, 0.5, hp: 3)],
        edges: [Edge(0, 6), Edge(1, 6), Edge(2, 6), Edge(0, 3), Edge(0, 4), Edge(1, 5), Edge(1, 3), Edge(2, 4), Edge(2, 5)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.50, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.234, 0.241), RuneNode(0.766, 0.241), RuneNode(0.345, 0.671, hp: 2), RuneNode(0.655, 0.671, hp: 2), RuneNode(0.749, 0.485, hp: 2), RuneNode(0.251, 0.485, hp: 2), RuneNode(0.5, 0.377, hp: 2)],
        edges: [Edge(2, 5), Edge(3, 4), Edge(0, 5), Edge(1, 4), Edge(4, 6), Edge(5, 6), Edge(0, 6), Edge(1, 6), Edge(2, 3)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.83, density: 0.1786, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.703, hp: 2), RuneNode(0.5, 0.178, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.836, 0.411), RuneNode(0.164, 0.411), RuneNode(0.208, 0.744, hp: 2), RuneNode(0.792, 0.744, hp: 2)],
        edges: [Edge(0, 2), Edge(0, 5), Edge(0, 6), Edge(1, 2), Edge(3, 6), Edge(4, 5), Edge(2, 3), Edge(2, 4)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 1, 2, 3, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.71, density: 0.0833, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.785), RuneNode(0.161, 0.534), RuneNode(0.839, 0.534), RuneNode(0.387, 0.619), RuneNode(0.613, 0.619), RuneNode(0.266, 0.198, hp: 2), RuneNode(0.734, 0.198, hp: 2)],
        edges: [Edge(0, 3), Edge(0, 4), Edge(3, 4), Edge(1, 3), Edge(2, 4), Edge(1, 5), Edge(2, 6)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 5, 6]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.83, density: 0.0833, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.772), RuneNode(0.5, 0.303, hp: 3), RuneNode(0.101, 0.49), RuneNode(0.899, 0.49), RuneNode(0.321, 0.523, hp: 3), RuneNode(0.679, 0.523, hp: 3), RuneNode(0.263, 0.82), RuneNode(0.737, 0.82)],
        edges: [Edge(2, 4), Edge(3, 5), Edge(0, 6), Edge(0, 7), Edge(1, 4), Edge(1, 5), Edge(0, 4), Edge(0, 5), Edge(4, 5), Edge(2, 6), Edge(3, 7)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1, 4]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 6.64, density: 0.1091, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.835, 0.693, hp: 2), RuneNode(0.165, 0.693, hp: 2), RuneNode(0.5, 0.114, hp: 2), RuneNode(0.281, 0.374, hp: 2), RuneNode(0.719, 0.374, hp: 2), RuneNode(0.5, 0.752, hp: 2), RuneNode(0.391, 0.563, hp: 2), RuneNode(0.609, 0.563, hp: 2), RuneNode(0.5, 0.374, hp: 2)],
        edges: [Edge(6, 7), Edge(8, 6), Edge(7, 8), Edge(3, 6), Edge(4, 7), Edge(4, 8), Edge(5, 6), Edge(5, 7), Edge(3, 8), Edge(0, 4), Edge(1, 3), Edge(1, 5), Edge(2, 4), Edge(2, 3), Edge(0, 5)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 3),
        plan: Plan(taps: [3, 3, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 6.70, density: 0.1030, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.294, 0.487), RuneNode(0.706, 0.487), RuneNode(0.5, 0.643, hp: 2), RuneNode(0.669, 0.756, hp: 2), RuneNode(0.331, 0.756, hp: 2), RuneNode(0.5, 0.117, hp: 3), RuneNode(0.5, 0.36), RuneNode(0.217, 0.22, hp: 2), RuneNode(0.783, 0.22, hp: 2)],
        edges: [Edge(2, 3), Edge(2, 4), Edge(0, 6), Edge(1, 6), Edge(5, 6), Edge(0, 2), Edge(1, 2), Edge(0, 4), Edge(1, 3), Edge(0, 7), Edge(1, 8), Edge(5, 7), Edge(5, 8)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 5, 5]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 4, 5, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 7.09, density: 0.0667, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.628, 0.746), RuneNode(0.372, 0.746), RuneNode(0.372, 0.254), RuneNode(0.628, 0.254), RuneNode(0.885, 0.5, hp: 2), RuneNode(0.115, 0.5, hp: 2), RuneNode(0.334, 0.5), RuneNode(0.666, 0.5)],
        edges: [Edge(4, 7), Edge(5, 6), Edge(0, 7), Edge(1, 6), Edge(2, 6), Edge(3, 7), Edge(0, 1), Edge(2, 3), Edge(6, 7)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 7.68, density: 0.1051, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.141, hp: 2), RuneNode(0.365, 0.845), RuneNode(0.635, 0.845), RuneNode(0.177, 0.331), RuneNode(0.823, 0.331), RuneNode(0.5, 0.381, hp: 2), RuneNode(0.5, 0.616, hp: 3), RuneNode(0.313, 0.54, hp: 2), RuneNode(0.687, 0.54, hp: 2)],
        edges: [Edge(6, 7), Edge(6, 8), Edge(5, 6), Edge(0, 5), Edge(5, 7), Edge(5, 8), Edge(3, 7), Edge(4, 8), Edge(1, 2), Edge(1, 7), Edge(2, 8)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1, 3]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 4, 5, 5], edgeOrbit: [0, 0, 1, 2, 3, 3, 4, 4, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 7.77, density: 0.0970, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.445, 0.306), RuneNode(0.695, 0.549), RuneNode(0.36, 0.644), RuneNode(0.442, 0.837, hp: 2), RuneNode(0.238, 0.281, hp: 2), RuneNode(0.821, 0.382, hp: 2), RuneNode(0.723, 0.786, hp: 2), RuneNode(0.141, 0.55, hp: 2), RuneNode(0.636, 0.164, hp: 2)],
        edges: [Edge(0, 4), Edge(1, 5), Edge(2, 3), Edge(0, 8), Edge(1, 6), Edge(2, 7), Edge(3, 6), Edge(4, 7), Edge(5, 8), Edge(0, 1), Edge(1, 2), Edge(2, 0)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 3, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.11, density: 0.0727, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.27, 0.799), RuneNode(0.73, 0.799), RuneNode(0.125, 0.575), RuneNode(0.875, 0.575), RuneNode(0.5, 0.365, hp: 2), RuneNode(0.5, 0.605, hp: 2), RuneNode(0.699, 0.428, hp: 2), RuneNode(0.301, 0.428, hp: 2), RuneNode(0.5, 0.873)],
        edges: [Edge(4, 6), Edge(4, 7), Edge(2, 7), Edge(3, 6), Edge(4, 5), Edge(0, 8), Edge(1, 8), Edge(5, 8), Edge(0, 5), Edge(1, 5)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 2, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.44, density: 0.0545, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.737, 0.525), RuneNode(0.263, 0.525), RuneNode(0.247, 0.767), RuneNode(0.753, 0.767), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.29, 0.217, hp: 3), RuneNode(0.71, 0.217, hp: 3), RuneNode(0.5, 0.217), RuneNode(0.5, 0.871, hp: 2)],
        edges: [Edge(5, 7), Edge(6, 7), Edge(0, 4), Edge(1, 4), Edge(0, 3), Edge(1, 2), Edge(2, 8), Edge(3, 8), Edge(4, 7), Edge(0, 6), Edge(1, 5)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1, 5, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.57, density: 0.0485, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.326, 0.409), RuneNode(0.674, 0.409), RuneNode(0.5, 0.876, hp: 3), RuneNode(0.719, 0.772, hp: 3), RuneNode(0.281, 0.772, hp: 3), RuneNode(0.618, 0.118), RuneNode(0.382, 0.118), RuneNode(0.138, 0.617), RuneNode(0.862, 0.617)],
        edges: [Edge(3, 8), Edge(4, 7), Edge(5, 6), Edge(2, 3), Edge(2, 4), Edge(0, 7), Edge(1, 8), Edge(0, 6), Edge(1, 5), Edge(0, 1), Edge(0, 4), Edge(1, 3)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 2, 2, 2]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.78, density: 0.0404, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.323), RuneNode(0.805, 0.702, hp: 2), RuneNode(0.195, 0.702, hp: 2), RuneNode(0.174, 0.298, hp: 3), RuneNode(0.826, 0.298, hp: 3), RuneNode(0.675, 0.513, hp: 2), RuneNode(0.325, 0.513, hp: 2), RuneNode(0.5, 0.659), RuneNode(0.5, 0.891)],
        edges: [Edge(5, 7), Edge(6, 7), Edge(1, 5), Edge(2, 6), Edge(7, 8), Edge(0, 5), Edge(0, 6), Edge(3, 6), Edge(4, 5), Edge(0, 3), Edge(0, 4), Edge(1, 8), Edge(2, 8)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 3, 3, 4]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.84, density: 0.0527, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.512, 0.623), RuneNode(0.388, 0.449), RuneNode(0.6, 0.428), RuneNode(0.843, 0.676, hp: 2), RuneNode(0.176, 0.709, hp: 2), RuneNode(0.481, 0.115, hp: 2), RuneNode(0.508, 0.893), RuneNode(0.156, 0.31), RuneNode(0.836, 0.297), RuneNode(0.693, 0.156, hp: 2), RuneNode(0.702, 0.839, hp: 2), RuneNode(0.106, 0.505, hp: 2)],
        edges: [Edge(6, 10), Edge(7, 11), Edge(8, 9), Edge(0, 1), Edge(1, 2), Edge(2, 0), Edge(3, 10), Edge(4, 11), Edge(5, 9), Edge(0, 6), Edge(1, 7), Edge(2, 8), Edge(0, 4), Edge(1, 5), Edge(2, 3)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 3, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.64, density: 0.0264, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.108, hp: 2), RuneNode(0.5, 0.892, hp: 2), RuneNode(0.381, 0.298, hp: 3), RuneNode(0.619, 0.298, hp: 3), RuneNode(0.619, 0.702, hp: 3), RuneNode(0.381, 0.702, hp: 3), RuneNode(0.222, 0.5), RuneNode(0.778, 0.5), RuneNode(0.171, 0.719), RuneNode(0.829, 0.719), RuneNode(0.829, 0.281), RuneNode(0.171, 0.281)],
        edges: [Edge(2, 11), Edge(3, 10), Edge(4, 9), Edge(5, 8), Edge(0, 2), Edge(0, 3), Edge(1, 4), Edge(1, 5), Edge(6, 8), Edge(7, 9), Edge(7, 10), Edge(6, 11), Edge(2, 3), Edge(4, 5), Edge(2, 6), Edge(3, 7), Edge(4, 7), Edge(5, 6)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 2),
        plan: Plan(taps: [2, 4, 6, 7]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 4, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.71, density: 0.0182, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.106, hp: 2), RuneNode(0.841, 0.697, hp: 2), RuneNode(0.159, 0.697, hp: 2), RuneNode(0.268, 0.366), RuneNode(0.732, 0.366), RuneNode(0.5, 0.768), RuneNode(0.639, 0.58), RuneNode(0.361, 0.58), RuneNode(0.5, 0.34)],
        edges: [Edge(3, 7), Edge(4, 6), Edge(4, 8), Edge(5, 7), Edge(5, 6), Edge(3, 8), Edge(0, 8), Edge(1, 6), Edge(2, 7)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1, 2]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.deep, score: 10.69, density: 0.0665, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.31), RuneNode(0.239, 0.805, hp: 2), RuneNode(0.761, 0.805, hp: 2), RuneNode(0.36, 0.661, hp: 2), RuneNode(0.64, 0.661, hp: 2), RuneNode(0.336, 0.152, hp: 2), RuneNode(0.664, 0.152, hp: 2), RuneNode(0.663, 0.432, hp: 3), RuneNode(0.337, 0.432, hp: 3), RuneNode(0.892, 0.528, hp: 2), RuneNode(0.108, 0.528, hp: 2), RuneNode(0.174, 0.288, hp: 2), RuneNode(0.826, 0.288, hp: 2)],
        edges: [Edge(1, 3), Edge(2, 4), Edge(0, 7), Edge(0, 8), Edge(5, 11), Edge(6, 12), Edge(7, 12), Edge(8, 11), Edge(0, 5), Edge(0, 6), Edge(3, 8), Edge(4, 7), Edge(7, 9), Edge(8, 10), Edge(9, 12), Edge(10, 11), Edge(3, 4), Edge(3, 10), Edge(4, 9), Edge(1, 10), Edge(2, 9), Edge(5, 6)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1, 1, 2, 2, 3]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 9, 10, 10, 11],
    ),
    BakedStage(
      phase: Phase.deep, score: 11.28, density: 0.0489, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.188, 0.68, hp: 2), RuneNode(0.812, 0.68, hp: 2), RuneNode(0.5, 0.14, hp: 2), RuneNode(0.856, 0.499, hp: 2), RuneNode(0.144, 0.499, hp: 2), RuneNode(0.323, 0.809, hp: 2), RuneNode(0.679, 0.192, hp: 2), RuneNode(0.321, 0.192, hp: 2), RuneNode(0.677, 0.809, hp: 2), RuneNode(0.403, 0.556, hp: 2), RuneNode(0.597, 0.556, hp: 2), RuneNode(0.5, 0.388, hp: 2), RuneNode(0.5, 0.726, hp: 2), RuneNode(0.304, 0.387, hp: 2), RuneNode(0.696, 0.387, hp: 2)],
        edges: [Edge(0, 4), Edge(1, 3), Edge(2, 6), Edge(0, 5), Edge(1, 8), Edge(2, 7), Edge(9, 10), Edge(11, 9), Edge(10, 11), Edge(3, 14), Edge(4, 13), Edge(5, 12), Edge(6, 14), Edge(7, 13), Edge(8, 12), Edge(9, 12), Edge(10, 12), Edge(11, 13), Edge(9, 13), Edge(10, 14), Edge(11, 14), Edge(3, 6), Edge(4, 7), Edge(5, 8)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1, 1, 5, 9]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.deep, score: 11.38, density: 0.0450, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.72, 0.803, hp: 3), RuneNode(0.28, 0.803, hp: 3), RuneNode(0.144, 0.384, hp: 3), RuneNode(0.5, 0.126, hp: 3), RuneNode(0.856, 0.384, hp: 3), RuneNode(0.6, 0.637), RuneNode(0.4, 0.637), RuneNode(0.339, 0.448), RuneNode(0.5, 0.331), RuneNode(0.661, 0.448), RuneNode(0.711, 0.209), RuneNode(0.289, 0.209), RuneNode(0.842, 0.611), RuneNode(0.5, 0.859), RuneNode(0.158, 0.611)],
        edges: [Edge(5, 6), Edge(6, 7), Edge(7, 8), Edge(8, 9), Edge(9, 5), Edge(0, 5), Edge(1, 6), Edge(2, 7), Edge(3, 8), Edge(4, 9), Edge(0, 12), Edge(1, 14), Edge(1, 13), Edge(2, 11), Edge(2, 14), Edge(3, 10), Edge(3, 11), Edge(4, 12), Edge(4, 10), Edge(0, 13)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 0, 1, 2, 3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.00, density: 0.0292, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.609, 0.85, hp: 2), RuneNode(0.391, 0.85, hp: 2), RuneNode(0.15, 0.609, hp: 2), RuneNode(0.15, 0.391, hp: 2), RuneNode(0.391, 0.15, hp: 2), RuneNode(0.609, 0.15, hp: 2), RuneNode(0.85, 0.391, hp: 2), RuneNode(0.85, 0.609, hp: 2), RuneNode(0.32, 0.5, hp: 2), RuneNode(0.68, 0.5, hp: 2), RuneNode(0.5, 0.32, hp: 2), RuneNode(0.5, 0.68, hp: 2), RuneNode(0.211, 0.789), RuneNode(0.789, 0.789), RuneNode(0.211, 0.211), RuneNode(0.789, 0.211)],
        edges: [Edge(0, 13), Edge(1, 12), Edge(2, 12), Edge(3, 14), Edge(4, 14), Edge(5, 15), Edge(6, 15), Edge(7, 13), Edge(0, 11), Edge(1, 11), Edge(2, 8), Edge(3, 8), Edge(4, 10), Edge(5, 10), Edge(6, 9), Edge(7, 9), Edge(8, 10), Edge(9, 10), Edge(11, 9), Edge(8, 11), Edge(0, 7), Edge(1, 2), Edge(3, 4), Edge(5, 6)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1, 1, 3, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.20, density: 0.0115, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.625, 0.325), RuneNode(0.675, 0.625), RuneNode(0.375, 0.675), RuneNode(0.325, 0.375), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.85, 0.418, hp: 2), RuneNode(0.582, 0.85, hp: 2), RuneNode(0.15, 0.582, hp: 2), RuneNode(0.418, 0.15, hp: 2), RuneNode(0.228, 0.801), RuneNode(0.199, 0.228), RuneNode(0.772, 0.199), RuneNode(0.801, 0.772), RuneNode(0.385, 0.893, hp: 3), RuneNode(0.107, 0.385, hp: 3), RuneNode(0.615, 0.107, hp: 3), RuneNode(0.893, 0.615, hp: 3)],
        edges: [Edge(9, 13), Edge(10, 14), Edge(11, 15), Edge(12, 16), Edge(0, 11), Edge(1, 12), Edge(2, 9), Edge(3, 10), Edge(5, 16), Edge(6, 13), Edge(7, 14), Edge(8, 15), Edge(0, 4), Edge(1, 4), Edge(2, 4), Edge(3, 4), Edge(0, 15), Edge(1, 16), Edge(2, 13), Edge(3, 14), Edge(0, 5), Edge(1, 6), Edge(2, 7), Edge(3, 8)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1, 5, 6, 7, 8]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.34, density: 0.0083, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.803, 0.653, hp: 2), RuneNode(0.448, 0.836, hp: 2), RuneNode(0.165, 0.554, hp: 2), RuneNode(0.345, 0.198, hp: 2), RuneNode(0.739, 0.259, hp: 2), RuneNode(0.26, 0.807, hp: 2), RuneNode(0.134, 0.367, hp: 2), RuneNode(0.514, 0.111, hp: 2), RuneNode(0.875, 0.393, hp: 2), RuneNode(0.718, 0.823, hp: 2), RuneNode(0.374, 0.39), RuneNode(0.566, 0.346), RuneNode(0.666, 0.515), RuneNode(0.537, 0.663), RuneNode(0.357, 0.586)],
        edges: [Edge(0, 9), Edge(1, 5), Edge(2, 6), Edge(3, 7), Edge(4, 8), Edge(0, 12), Edge(1, 13), Edge(2, 14), Edge(3, 10), Edge(4, 11), Edge(10, 11), Edge(11, 12), Edge(12, 13), Edge(13, 14), Edge(14, 10), Edge(5, 14), Edge(6, 10), Edge(7, 11), Edge(8, 12), Edge(9, 13)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1, 2, 3, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3],
    ),
  ],
  2: [
    BakedStage(
      phase: Phase.learn, score: 5.49, density: 0.3333, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.843, 0.451, type: RuneType.curse), RuneNode(0.157, 0.451), RuneNode(0.5, 0.18, hp: 2), RuneNode(0.5, 0.392), RuneNode(0.628, 0.683), RuneNode(0.372, 0.683)],
        edges: [Edge(2, 3), Edge(4, 5), Edge(0, 4), Edge(1, 5), Edge(3, 4), Edge(3, 5)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 1),
        plan: Plan(cuts: [2], taps: [1, 2]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 3], edgeOrbit: [0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.79, density: 0.2857, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.142, 0.554, type: RuneType.curse), RuneNode(0.858, 0.554, hp: 2), RuneNode(0.5, 0.678), RuneNode(0.614, 0.344), RuneNode(0.386, 0.344), RuneNode(0.323, 0.825), RuneNode(0.677, 0.825)],
        edges: [Edge(3, 4), Edge(2, 5), Edge(2, 6), Edge(0, 4), Edge(1, 3), Edge(2, 3), Edge(2, 4), Edge(5, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 1),
        plan: Plan(cuts: [3], taps: [1, 1]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.79, density: 0.2857, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.779, 0.685), RuneNode(0.221, 0.685), RuneNode(0.266, 0.457, hp: 2), RuneNode(0.734, 0.457, type: RuneType.curse), RuneNode(0.5, 0.858), RuneNode(0.5, 0.29), RuneNode(0.5, 0.5)],
        edges: [Edge(5, 6), Edge(0, 3), Edge(1, 2), Edge(0, 4), Edge(1, 4), Edge(0, 6), Edge(1, 6), Edge(4, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1], taps: [0, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.79, density: 0.2857, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.134, 0.457, hp: 2), RuneNode(0.866, 0.457, type: RuneType.curse), RuneNode(0.637, 0.307), RuneNode(0.363, 0.307), RuneNode(0.314, 0.732), RuneNode(0.686, 0.732), RuneNode(0.5, 0.5)],
        edges: [Edge(2, 6), Edge(3, 6), Edge(0, 3), Edge(1, 2), Edge(2, 3), Edge(4, 6), Edge(5, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3], taps: [0, 0]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.79, density: 0.2857, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.777, 0.723), RuneNode(0.223, 0.723, type: RuneType.curse), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.5, 0.782, hp: 2), RuneNode(0.276, 0.251), RuneNode(0.724, 0.251), RuneNode(0.5, 0.126)],
        edges: [Edge(4, 6), Edge(5, 6), Edge(2, 3), Edge(0, 3), Edge(1, 3), Edge(2, 4), Edge(2, 5)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 4, tap: 0),
        plan: Plan(cuts: [4], taps: [0, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 3, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.59, density: 0.1429, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.32, 0.508), RuneNode(0.68, 0.508), RuneNode(0.5, 0.293, hp: 2), RuneNode(0.701, 0.173, hp: 2), RuneNode(0.299, 0.173, hp: 2), RuneNode(0.788, 0.695, type: RuneType.curse), RuneNode(0.212, 0.695, hp: 2)],
        edges: [Edge(0, 6), Edge(1, 5), Edge(2, 3), Edge(2, 4), Edge(0, 2), Edge(1, 2), Edge(0, 4), Edge(1, 3), Edge(0, 1)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1], taps: [0, 6]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.67, density: 0.2857, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.882, hp: 2), RuneNode(0.5, 0.118, type: RuneType.curse), RuneNode(0.298, 0.5), RuneNode(0.702, 0.5), RuneNode(0.5, 0.337, hp: 2), RuneNode(0.5, 0.663, hp: 2)],
        edges: [Edge(0, 5), Edge(1, 4), Edge(2, 4), Edge(3, 4), Edge(3, 5), Edge(2, 5), Edge(4, 5)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1], taps: [0, 0, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.71, density: 0.1429, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.708, 0.5), RuneNode(0.292, 0.5), RuneNode(0.5, 0.703, hp: 2), RuneNode(0.343, 0.192, hp: 2), RuneNode(0.657, 0.192, hp: 2), RuneNode(0.5, 0.321), RuneNode(0.195, 0.685, type: RuneType.curse), RuneNode(0.805, 0.685, hp: 2)],
        edges: [Edge(3, 5), Edge(4, 5), Edge(0, 7), Edge(1, 6), Edge(0, 5), Edge(1, 5), Edge(0, 2), Edge(1, 2), Edge(0, 4), Edge(1, 3), Edge(3, 4)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3], taps: [0, 7]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.66, density: 0.1071, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.597, 0.838, hp: 2), RuneNode(0.159, 0.416, hp: 2), RuneNode(0.744, 0.247, hp: 2), RuneNode(0.347, 0.589), RuneNode(0.499, 0.323), RuneNode(0.654, 0.588), RuneNode(0.869, 0.435, hp: 2), RuneNode(0.372, 0.852, type: RuneType.curse), RuneNode(0.259, 0.213, type: RuneType.curse)],
        edges: [Edge(0, 7), Edge(1, 8), Edge(2, 6), Edge(0, 5), Edge(1, 3), Edge(2, 4), Edge(3, 4), Edge(4, 5), Edge(5, 3), Edge(0, 3), Edge(1, 4), Edge(2, 5)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 3),
        plan: Plan(cuts: [0, 1], taps: [3, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.00, density: 0.1091, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.317, 0.523), RuneNode(0.571, 0.33), RuneNode(0.612, 0.646), RuneNode(0.828, 0.459, hp: 2), RuneNode(0.371, 0.805, hp: 2), RuneNode(0.301, 0.236, hp: 2), RuneNode(0.479, 0.136, type: RuneType.curse), RuneNode(0.825, 0.664, type: RuneType.curse), RuneNode(0.196, 0.7, hp: 2), RuneNode(0.157, 0.382), RuneNode(0.774, 0.262), RuneNode(0.569, 0.856)],
        edges: [Edge(3, 10), Edge(4, 11), Edge(5, 9), Edge(3, 7), Edge(4, 8), Edge(5, 6), Edge(0, 9), Edge(1, 10), Edge(2, 11), Edge(0, 4), Edge(1, 5), Edge(2, 3), Edge(0, 1), Edge(1, 2), Edge(2, 0)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3, 5], taps: [0, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.21, density: 0.1429, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.843, 0.298, type: RuneType.curse), RuneNode(0.157, 0.298), RuneNode(0.865, 0.59, hp: 2), RuneNode(0.135, 0.59, hp: 2), RuneNode(0.5, 0.242, type: RuneType.curse), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.381, 0.736), RuneNode(0.619, 0.736)],
        edges: [Edge(6, 7), Edge(4, 5), Edge(5, 6), Edge(5, 7), Edge(2, 7), Edge(3, 6), Edge(0, 2), Edge(1, 3)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 1),
        plan: Plan(cuts: [1, 6], taps: [1, 2, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 4], edgeOrbit: [0, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.33, density: 0.1583, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.688), RuneNode(0.5, 0.312), RuneNode(0.177, 0.733, type: RuneType.curse), RuneNode(0.823, 0.733), RuneNode(0.823, 0.267), RuneNode(0.177, 0.267, type: RuneType.curse), RuneNode(0.875, 0.5, hp: 2), RuneNode(0.125, 0.5, hp: 2), RuneNode(0.639, 0.5), RuneNode(0.361, 0.5)],
        edges: [Edge(0, 8), Edge(0, 9), Edge(1, 9), Edge(1, 8), Edge(6, 8), Edge(7, 9), Edge(2, 7), Edge(3, 6), Edge(4, 6), Edge(5, 7), Edge(8, 9)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 6, tap: 0),
        plan: Plan(cuts: [6, 9], taps: [0, 3, 7]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.54, density: 0.1071, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.625, 0.87, hp: 2), RuneNode(0.375, 0.87, type: RuneType.curse), RuneNode(0.375, 0.13, hp: 2), RuneNode(0.625, 0.13, type: RuneType.curse), RuneNode(0.346, 0.371), RuneNode(0.654, 0.371), RuneNode(0.654, 0.629), RuneNode(0.346, 0.629)],
        edges: [Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5), Edge(4, 7), Edge(5, 6), Edge(4, 5), Edge(6, 7)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 3], taps: [0, 0, 2]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 1, 1, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.79, density: 0.0952, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.64, 0.345), RuneNode(0.36, 0.345), RuneNode(0.5, 0.876, type: RuneType.curse), RuneNode(0.787, 0.485, hp: 2), RuneNode(0.213, 0.485, hp: 2), RuneNode(0.838, 0.689, type: RuneType.curse), RuneNode(0.162, 0.689), RuneNode(0.5, 0.638, hp: 2), RuneNode(0.5, 0.137, hp: 2)],
        edges: [Edge(0, 3), Edge(1, 4), Edge(3, 5), Edge(4, 6), Edge(2, 7), Edge(0, 8), Edge(1, 8), Edge(0, 1), Edge(0, 7), Edge(1, 7)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2, 4], taps: [0, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.95, density: 0.0833, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.602, 0.589), RuneNode(0.372, 0.544), RuneNode(0.526, 0.367), RuneNode(0.295, 0.241), RuneNode(0.826, 0.452), RuneNode(0.379, 0.807, type: RuneType.curse), RuneNode(0.793, 0.745, hp: 2), RuneNode(0.141, 0.631, type: RuneType.curse), RuneNode(0.566, 0.123, hp: 2)],
        edges: [Edge(0, 1), Edge(1, 2), Edge(2, 0), Edge(0, 6), Edge(1, 7), Edge(2, 8), Edge(0, 4), Edge(1, 5), Edge(2, 3)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 4, tap: 0),
        plan: Plan(cuts: [4, 7], taps: [0, 6, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.95, density: 0.0833, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.234, 0.692, hp: 2), RuneNode(0.308, 0.234, hp: 2), RuneNode(0.766, 0.308, type: RuneType.curse), RuneNode(0.692, 0.766, type: RuneType.curse), RuneNode(0.546, 0.268), RuneNode(0.732, 0.546), RuneNode(0.454, 0.732), RuneNode(0.268, 0.454), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5), Edge(4, 8), Edge(5, 8), Edge(6, 8), Edge(7, 8), Edge(4, 5), Edge(5, 6), Edge(6, 7), Edge(7, 4)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2, 3], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.95, density: 0.0833, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.256, 0.479), RuneNode(0.521, 0.256), RuneNode(0.744, 0.521), RuneNode(0.479, 0.744), RuneNode(0.822, 0.317, hp: 2), RuneNode(0.683, 0.822, type: RuneType.curse), RuneNode(0.178, 0.683, hp: 2), RuneNode(0.317, 0.178, type: RuneType.curse), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5), Edge(0, 8), Edge(1, 8), Edge(2, 8), Edge(3, 8), Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(3, 0)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 3], taps: [0, 4, 6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.95, density: 0.0833, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.778, 0.454), RuneNode(0.401, 0.763), RuneNode(0.321, 0.283, type: RuneType.curse), RuneNode(0.656, 0.634), RuneNode(0.306, 0.568), RuneNode(0.538, 0.298), RuneNode(0.111, 0.45, type: RuneType.curse), RuneNode(0.738, 0.188, hp: 2), RuneNode(0.651, 0.862, hp: 2)],
        edges: [Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(3, 8), Edge(4, 6), Edge(5, 7), Edge(3, 4), Edge(4, 5), Edge(5, 3)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2, 4], taps: [0, 7, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.48, density: 0.0583, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.164, 0.651, hp: 2), RuneNode(0.836, 0.651, hp: 2), RuneNode(0.5, 0.107, type: RuneType.curse), RuneNode(0.5, 0.368, hp: 2), RuneNode(0.788, 0.394), RuneNode(0.212, 0.394), RuneNode(0.5, 0.828, type: RuneType.curse), RuneNode(0.5, 0.612), RuneNode(0.308, 0.202), RuneNode(0.692, 0.202)],
        edges: [Edge(2, 8), Edge(2, 9), Edge(4, 9), Edge(5, 8), Edge(6, 7), Edge(3, 7), Edge(0, 5), Edge(1, 4), Edge(3, 4), Edge(3, 5), Edge(4, 7), Edge(5, 7)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(cut: 0, tap: 0),
        plan: Plan(cuts: [0, 1, 4], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 3, 4, 5, 6, 6], edgeOrbit: [0, 0, 1, 1, 2, 3, 4, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.49, density: 0.0242, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.727, 0.813, type: RuneType.curse), RuneNode(0.273, 0.813, hp: 2), RuneNode(0.132, 0.381, hp: 2), RuneNode(0.5, 0.113, hp: 2), RuneNode(0.868, 0.381, type: RuneType.curse), RuneNode(0.5, 0.318), RuneNode(0.674, 0.444), RuneNode(0.607, 0.648), RuneNode(0.393, 0.648), RuneNode(0.326, 0.444)],
        edges: [Edge(0, 7), Edge(1, 8), Edge(2, 9), Edge(3, 5), Edge(4, 6), Edge(5, 6), Edge(5, 9), Edge(6, 7), Edge(7, 8), Edge(8, 9)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 1),
        plan: Plan(cuts: [0, 4], taps: [1, 1, 2, 3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.deep, score: 10.75, density: 0.0629, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.785, 0.763, type: RuneType.curse), RuneNode(0.215, 0.763), RuneNode(0.681, 0.157), RuneNode(0.319, 0.157), RuneNode(0.638, 0.465, hp: 2), RuneNode(0.362, 0.465, hp: 2), RuneNode(0.799, 0.307, hp: 3), RuneNode(0.201, 0.307, hp: 3), RuneNode(0.5, 0.858, type: RuneType.curse), RuneNode(0.5, 0.176), RuneNode(0.103, 0.513), RuneNode(0.897, 0.513), RuneNode(0.5, 0.61)],
        edges: [Edge(2, 9), Edge(3, 9), Edge(2, 6), Edge(3, 7), Edge(4, 12), Edge(5, 12), Edge(4, 6), Edge(5, 7), Edge(6, 11), Edge(7, 10), Edge(8, 12), Edge(0, 11), Edge(1, 10), Edge(2, 4), Edge(3, 5), Edge(4, 9), Edge(5, 9)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 10, tap: 1),
        plan: Plan(cuts: [10, 11], taps: [1, 2, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 6, 6, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 7, 7, 8, 8],
    ),
    BakedStage(
      phase: Phase.deep, score: 11.43, density: 0.0350, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.293, 0.5), RuneNode(0.707, 0.5), RuneNode(0.5, 0.293), RuneNode(0.5, 0.707), RuneNode(0.274, 0.726), RuneNode(0.726, 0.726), RuneNode(0.274, 0.274), RuneNode(0.726, 0.274), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.887, 0.5, hp: 2), RuneNode(0.113, 0.5, type: RuneType.curse), RuneNode(0.5, 0.887, type: RuneType.curse), RuneNode(0.5, 0.113, hp: 2)],
        edges: [Edge(0, 10), Edge(1, 9), Edge(2, 12), Edge(3, 11), Edge(0, 8), Edge(1, 8), Edge(2, 8), Edge(3, 8), Edge(0, 4), Edge(1, 5), Edge(2, 6), Edge(3, 4), Edge(1, 7), Edge(0, 6), Edge(3, 5), Edge(2, 7)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 0),
        plan: Plan(cuts: [0, 3], taps: [0, 9, 12]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 11.93, density: 0.0601, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.371, 0.486, hp: 2), RuneNode(0.629, 0.486, hp: 2), RuneNode(0.5, 0.11), RuneNode(0.145, 0.647), RuneNode(0.855, 0.647), RuneNode(0.274, 0.805, type: RuneType.curse), RuneNode(0.726, 0.805), RuneNode(0.247, 0.293, hp: 2), RuneNode(0.753, 0.293, hp: 2), RuneNode(0.5, 0.863, type: RuneType.curse), RuneNode(0.5, 0.298, hp: 2), RuneNode(0.5, 0.657), RuneNode(0.896, 0.454, hp: 2), RuneNode(0.104, 0.454, hp: 2)],
        edges: [Edge(2, 10), Edge(3, 13), Edge(4, 12), Edge(3, 5), Edge(4, 6), Edge(9, 11), Edge(0, 11), Edge(1, 11), Edge(7, 13), Edge(8, 12), Edge(0, 10), Edge(1, 10), Edge(0, 1), Edge(0, 13), Edge(1, 12), Edge(2, 7), Edge(2, 8)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3, 5], taps: [0, 0, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 7, 8, 8], edgeOrbit: [0, 1, 1, 2, 2, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.95, density: 0.0247, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.262, 0.353), RuneNode(0.738, 0.353), RuneNode(0.5, 0.248, hp: 3), RuneNode(0.5, 0.87), RuneNode(0.5, 0.5), RuneNode(0.726, 0.668), RuneNode(0.274, 0.668), RuneNode(0.292, 0.164, type: RuneType.curse), RuneNode(0.708, 0.164), RuneNode(0.855, 0.531, hp: 2), RuneNode(0.145, 0.531, type: RuneType.curse), RuneNode(0.5, 0.681, hp: 2), RuneNode(0.711, 0.851), RuneNode(0.289, 0.851)],
        edges: [Edge(4, 11), Edge(5, 12), Edge(6, 13), Edge(5, 9), Edge(6, 10), Edge(3, 11), Edge(0, 7), Edge(1, 8), Edge(2, 7), Edge(2, 8), Edge(5, 11), Edge(6, 11), Edge(2, 4), Edge(0, 4), Edge(1, 4), Edge(0, 6), Edge(1, 5)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(cut: 4, tap: 0),
        plan: Plan(cuts: [4, 6, 8], taps: [0, 2, 9]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8], edgeOrbit: [0, 1, 1, 2, 2, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.04, density: 0.0253, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.145, 0.58, hp: 2), RuneNode(0.855, 0.58, type: RuneType.curse), RuneNode(0.247, 0.745, hp: 2), RuneNode(0.753, 0.745, hp: 2), RuneNode(0.314, 0.415, hp: 2), RuneNode(0.686, 0.415, hp: 2), RuneNode(0.5, 0.872, hp: 2), RuneNode(0.329, 0.184), RuneNode(0.671, 0.184), RuneNode(0.5, 0.5), RuneNode(0.5, 0.315), RuneNode(0.12, 0.371, type: RuneType.curse), RuneNode(0.88, 0.371), RuneNode(0.5, 0.101, hp: 2), RuneNode(0.5, 0.682, hp: 2)],
        edges: [Edge(9, 14), Edge(9, 10), Edge(6, 14), Edge(7, 13), Edge(8, 13), Edge(0, 2), Edge(1, 3), Edge(4, 11), Edge(5, 12), Edge(4, 9), Edge(5, 9), Edge(4, 10), Edge(5, 10), Edge(10, 13), Edge(4, 7), Edge(5, 8), Edge(2, 14), Edge(3, 14), Edge(7, 11), Edge(8, 12), Edge(2, 6), Edge(3, 6)],
        taps: 4, cuts: 3, shells: 0, hint: Hint(cut: 6, tap: 0),
        plan: Plan(cuts: [6, 7, 18], taps: [0, 0, 2, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5, 6, 7, 7, 8, 9], edgeOrbit: [0, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 9, 10, 10, 11, 11, 12, 12],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.50, density: 0.0071, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.722, 0.274), RuneNode(0.784, 0.641), RuneNode(0.453, 0.813), RuneNode(0.187, 0.552), RuneNode(0.354, 0.219), RuneNode(0.139, 0.365, hp: 2), RuneNode(0.517, 0.115, hp: 2), RuneNode(0.872, 0.397, hp: 2), RuneNode(0.713, 0.822, type: RuneType.curse), RuneNode(0.26, 0.802, type: RuneType.curse), RuneNode(0.548, 0.35), RuneNode(0.658, 0.499), RuneNode(0.55, 0.65), RuneNode(0.373, 0.594), RuneNode(0.372, 0.408)],
        edges: [Edge(10, 11), Edge(11, 12), Edge(12, 13), Edge(13, 14), Edge(14, 10), Edge(0, 10), Edge(1, 11), Edge(2, 12), Edge(3, 13), Edge(4, 14), Edge(0, 7), Edge(1, 8), Edge(2, 9), Edge(3, 5), Edge(4, 6), Edge(0, 11), Edge(1, 12), Edge(2, 13), Edge(3, 14), Edge(4, 10)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(cut: 11, tap: 0),
        plan: Plan(cuts: [11, 12], taps: [0, 5, 6, 7]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3],
    ),
  ],
  3: [
    BakedStage(
      phase: Phase.learn, score: 5.08, density: 0.2000, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.65, 0.863), RuneNode(0.35, 0.863), RuneNode(0.5, 0.397), RuneNode(0.714, 0.188, type: RuneType.curse), RuneNode(0.286, 0.188), RuneNode(0.5, 0.681)],
        edges: [Edge(0, 5, directed: true), Edge(1, 5, directed: true), Edge(5, 2, directed: true), Edge(2, 3), Edge(2, 4), Edge(1, 0, directed: true)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 1),
        plan: Plan(cuts: [3], taps: [1]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.41, density: 0.1667, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.621), RuneNode(0.616, 0.405), RuneNode(0.384, 0.405), RuneNode(0.853, 0.457), RuneNode(0.147, 0.457, type: RuneType.curse), RuneNode(0.694, 0.781), RuneNode(0.306, 0.781)],
        edges: [Edge(1, 2), Edge(1, 3), Edge(2, 4), Edge(0, 1), Edge(0, 2), Edge(5, 0, directed: true), Edge(6, 0, directed: true), Edge(3, 5, directed: true), Edge(4, 6, directed: true)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 6),
        plan: Plan(cuts: [2], taps: [6]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.41, density: 0.1667, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.691, 0.418), RuneNode(0.475, 0.706), RuneNode(0.334, 0.376), RuneNode(0.391, 0.12, type: RuneType.curse), RuneNode(0.883, 0.595), RuneNode(0.226, 0.784), RuneNode(0.5, 0.5)],
        edges: [Edge(6, 0, directed: true), Edge(6, 1, directed: true), Edge(6, 2, directed: true), Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(2, 3, directed: true), Edge(1, 0, directed: true), Edge(2, 1, directed: true), Edge(0, 2, directed: true)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 5, tap: 6),
        plan: Plan(cuts: [5], taps: [6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.35, density: 0.0667, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.139, 0.5), RuneNode(0.861, 0.5, type: RuneType.curse), RuneNode(0.5, 0.225), RuneNode(0.5, 0.775), RuneNode(0.352, 0.5), RuneNode(0.648, 0.5)],
        edges: [Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(4, 2, directed: true), Edge(5, 2, directed: true), Edge(5, 3, directed: true), Edge(4, 3, directed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 5]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.41, density: 0.1667, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.771), RuneNode(0.266, 0.365), RuneNode(0.734, 0.365), RuneNode(0.257, 0.64), RuneNode(0.743, 0.64), RuneNode(0.5, 0.219, type: RuneType.curse), RuneNode(0.5, 0.5)],
        edges: [Edge(6, 0, directed: true), Edge(6, 1, directed: true), Edge(6, 2, directed: true), Edge(0, 3), Edge(0, 4), Edge(1, 5), Edge(1, 3), Edge(2, 4), Edge(2, 5)],
        taps: 1, cuts: 2, shells: 0, hint: Hint(cut: 5, tap: 6),
        plan: Plan(cuts: [5, 8], taps: [6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.71, density: 0.1429, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.63, 0.794, type: RuneType.curse), RuneNode(0.37, 0.794), RuneNode(0.206, 0.63), RuneNode(0.206, 0.37), RuneNode(0.37, 0.206), RuneNode(0.63, 0.206), RuneNode(0.794, 0.37), RuneNode(0.794, 0.63)],
        edges: [Edge(0, 7), Edge(1, 2), Edge(3, 4), Edge(5, 6), Edge(1, 0, directed: true), Edge(3, 2, directed: true), Edge(5, 4, directed: true), Edge(7, 6, directed: true)],
        taps: 1, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 7),
        plan: Plan(cuts: [0, 4], taps: [7]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 0, 0], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.71, density: 0.1429, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.14, 0.363), RuneNode(0.637, 0.14), RuneNode(0.86, 0.637), RuneNode(0.363, 0.86, type: RuneType.curse), RuneNode(0.172, 0.715), RuneNode(0.285, 0.172), RuneNode(0.828, 0.285), RuneNode(0.715, 0.828)],
        edges: [Edge(5, 0, directed: true), Edge(6, 1, directed: true), Edge(7, 2, directed: true), Edge(4, 3, directed: true), Edge(0, 4), Edge(1, 5), Edge(2, 6), Edge(3, 7)],
        taps: 1, cuts: 2, shells: 0, hint: Hint(cut: 3, tap: 7),
        plan: Plan(cuts: [3, 7], taps: [7]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.85, density: 0.0476, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.267, 0.476), RuneNode(0.733, 0.476), RuneNode(0.843, 0.695), RuneNode(0.157, 0.695), RuneNode(0.5, 0.73, type: RuneType.curse), RuneNode(0.5, 0.208), RuneNode(0.5, 0.5)],
        edges: [Edge(6, 4, directed: true), Edge(0, 6, directed: true), Edge(1, 6, directed: true), Edge(3, 0, directed: true), Edge(2, 1, directed: true), Edge(5, 6), Edge(0, 5), Edge(1, 5)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 0, tap: 2),
        plan: Plan(cuts: [0], taps: [2, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4], edgeOrbit: [0, 1, 1, 2, 2, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.21, density: 0.1429, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.657, 0.582), RuneNode(0.343, 0.582), RuneNode(0.388, 0.131, type: RuneType.curse), RuneNode(0.612, 0.131), RuneNode(0.232, 0.273), RuneNode(0.768, 0.273, type: RuneType.curse), RuneNode(0.774, 0.758), RuneNode(0.226, 0.758)],
        edges: [Edge(2, 4, directed: true), Edge(3, 5, directed: true), Edge(0, 6), Edge(1, 7), Edge(2, 3, directed: true), Edge(1, 0, directed: true), Edge(0, 5), Edge(1, 4)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 1),
        plan: Plan(cuts: [1, 6], taps: [1, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.34, density: 0.0595, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.221, 0.5, hp: 2), RuneNode(0.779, 0.5, hp: 2), RuneNode(0.5, 0.221, hp: 2), RuneNode(0.5, 0.779, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.773, 0.773), RuneNode(0.227, 0.773, type: RuneType.curse), RuneNode(0.227, 0.227), RuneNode(0.773, 0.227, type: RuneType.curse)],
        edges: [Edge(6, 0, directed: true), Edge(5, 1, directed: true), Edge(7, 2, directed: true), Edge(6, 3, directed: true), Edge(8, 1, directed: true), Edge(7, 0, directed: true), Edge(5, 3, directed: true), Edge(8, 2, directed: true), Edge(0, 4), Edge(1, 4), Edge(2, 4), Edge(3, 4)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 5, 7]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.66, density: 0.1071, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.815, 0.451), RuneNode(0.185, 0.451, type: RuneType.curse), RuneNode(0.385, 0.797, type: RuneType.curse), RuneNode(0.7, 0.252), RuneNode(0.3, 0.252), RuneNode(0.615, 0.797), RuneNode(0.5, 0.212), RuneNode(0.75, 0.644), RuneNode(0.25, 0.644)],
        edges: [Edge(0, 7), Edge(1, 8), Edge(2, 8), Edge(3, 6), Edge(4, 6), Edge(5, 7), Edge(0, 3, directed: true), Edge(1, 4, directed: true), Edge(2, 5, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 2], taps: [0, 8]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.74, density: 0.1111, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.415, 0.819, type: RuneType.curse), RuneNode(0.171, 0.518), RuneNode(0.382, 0.192, type: RuneType.curse), RuneNode(0.756, 0.292), RuneNode(0.777, 0.679), RuneNode(0.62, 0.14), RuneNode(0.88, 0.503), RuneNode(0.614, 0.862), RuneNode(0.191, 0.721), RuneNode(0.195, 0.274)],
        edges: [Edge(0, 7), Edge(1, 8), Edge(2, 9), Edge(3, 5), Edge(4, 6), Edge(0, 8, directed: true), Edge(1, 9, directed: true), Edge(2, 5, directed: true), Edge(3, 6, directed: true), Edge(4, 7, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 1),
        plan: Plan(cuts: [0, 2], taps: [1, 3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.13, density: 0.0714, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.285, 0.177, type: RuneType.curse), RuneNode(0.823, 0.285, type: RuneType.curse), RuneNode(0.715, 0.823), RuneNode(0.177, 0.715), RuneNode(0.581, 0.143), RuneNode(0.857, 0.581), RuneNode(0.419, 0.857), RuneNode(0.143, 0.419), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 7, directed: true), Edge(1, 4, directed: true), Edge(2, 5, directed: true), Edge(3, 6, directed: true), Edge(0, 4), Edge(1, 5), Edge(2, 6), Edge(3, 7), Edge(4, 8, directed: true), Edge(5, 8, directed: true), Edge(6, 8, directed: true), Edge(7, 8, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 4, tap: 3),
        plan: Plan(cuts: [4, 5], taps: [3, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.13, density: 0.0714, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.344, 0.635), RuneNode(0.656, 0.635), RuneNode(0.361, 0.188, type: RuneType.curse), RuneNode(0.639, 0.188, hp: 2), RuneNode(0.143, 0.614), RuneNode(0.857, 0.614, type: RuneType.curse), RuneNode(0.5, 0.892), RuneNode(0.258, 0.383), RuneNode(0.742, 0.383)],
        edges: [Edge(0, 4), Edge(1, 5), Edge(2, 7), Edge(3, 8), Edge(4, 7, directed: true), Edge(5, 8, directed: true), Edge(7, 0, directed: true), Edge(8, 1, directed: true), Edge(2, 3, directed: true), Edge(0, 6), Edge(1, 6), Edge(0, 1)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 3),
        plan: Plan(cuts: [1, 2], taps: [3, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.47, density: 0.0476, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.714, 0.5, type: RuneType.curse), RuneNode(0.286, 0.5), RuneNode(0.5, 0.85, type: RuneType.curse), RuneNode(0.5, 0.15), RuneNode(0.714, 0.265), RuneNode(0.286, 0.265), RuneNode(0.286, 0.735), RuneNode(0.714, 0.735)],
        edges: [Edge(0, 4), Edge(1, 5), Edge(1, 6), Edge(0, 7), Edge(2, 6, directed: true), Edge(2, 7, directed: true), Edge(3, 4, directed: true), Edge(3, 5, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 3),
        plan: Plan(cuts: [0, 3], taps: [3, 7]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.66, density: 0.1071, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.429, 0.316), RuneNode(0.695, 0.53), RuneNode(0.377, 0.654), RuneNode(0.725, 0.251), RuneNode(0.604, 0.819, type: RuneType.curse), RuneNode(0.172, 0.43), RuneNode(0.13, 0.633, type: RuneType.curse), RuneNode(0.57, 0.113), RuneNode(0.8, 0.754)],
        edges: [Edge(3, 7), Edge(4, 8), Edge(5, 6), Edge(0, 7, directed: true), Edge(1, 8, directed: true), Edge(2, 6, directed: true), Edge(0, 1), Edge(1, 2), Edge(2, 0)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 2, 5], taps: [0, 5]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.93, density: 0.0357, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.158, 0.5, hp: 2), RuneNode(0.842, 0.5, type: RuneType.curse), RuneNode(0.5, 0.835), RuneNode(0.5, 0.165), RuneNode(0.5, 0.5), RuneNode(0.702, 0.197), RuneNode(0.298, 0.197, type: RuneType.curse), RuneNode(0.298, 0.803), RuneNode(0.702, 0.803)],
        edges: [Edge(2, 7), Edge(2, 8), Edge(3, 5), Edge(3, 6), Edge(0, 6, directed: true), Edge(1, 5, directed: true), Edge(1, 8, directed: true), Edge(0, 7, directed: true), Edge(2, 4), Edge(3, 4)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3, 4], taps: [0, 0]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.07, density: 0.0833, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.729, 0.225, type: RuneType.curse), RuneNode(0.624, 0.836), RuneNode(0.147, 0.439), RuneNode(0.435, 0.294), RuneNode(0.711, 0.547), RuneNode(0.354, 0.659), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.894, 0.436, hp: 2), RuneNode(0.359, 0.874, hp: 2), RuneNode(0.247, 0.191, type: RuneType.curse)],
        edges: [Edge(3, 9), Edge(4, 7), Edge(5, 8), Edge(3, 6, directed: true), Edge(4, 6, directed: true), Edge(5, 6, directed: true), Edge(0, 7, directed: true), Edge(1, 8, directed: true), Edge(2, 9, directed: true), Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(2, 3, directed: true)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 0, tap: 1),
        plan: Plan(cuts: [0, 8, 9], taps: [1, 7]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.13, density: 0.0714, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.381, 0.2), RuneNode(0.619, 0.2, type: RuneType.curse), RuneNode(0.82, 0.547, type: RuneType.curse), RuneNode(0.701, 0.753), RuneNode(0.299, 0.753), RuneNode(0.18, 0.547), RuneNode(0.5, 0.698, hp: 2), RuneNode(0.328, 0.401, hp: 2), RuneNode(0.672, 0.401, hp: 2)],
        edges: [Edge(0, 7), Edge(1, 8), Edge(2, 8), Edge(3, 6), Edge(4, 6), Edge(5, 7), Edge(1, 0, directed: true), Edge(3, 2, directed: true), Edge(5, 4, directed: true), Edge(6, 7, directed: true), Edge(6, 8, directed: true), Edge(7, 8, directed: true)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 1, tap: 3),
        plan: Plan(cuts: [1, 2, 7], taps: [3, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.73, density: 0.0083, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.348, 0.291), RuneNode(0.652, 0.291), RuneNode(0.745, 0.58), RuneNode(0.5, 0.758), RuneNode(0.255, 0.58), RuneNode(0.268, 0.819), RuneNode(0.732, 0.819), RuneNode(0.125, 0.378, type: RuneType.curse), RuneNode(0.5, 0.106), RuneNode(0.875, 0.378, type: RuneType.curse)],
        edges: [Edge(7, 0, directed: true), Edge(9, 1, directed: true), Edge(8, 1, directed: true), Edge(6, 2, directed: true), Edge(9, 2, directed: true), Edge(5, 3, directed: true), Edge(6, 3, directed: true), Edge(7, 4, directed: true), Edge(5, 4, directed: true), Edge(8, 0, directed: true), Edge(0, 1, directed: true), Edge(1, 2, directed: true), Edge(2, 3, directed: true), Edge(3, 4, directed: true), Edge(4, 0, directed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 5),
        plan: Plan(taps: [5, 6, 8]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.49, density: 0.0140, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.823), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.152, 0.642, type: RuneType.curse), RuneNode(0.848, 0.642, hp: 2), RuneNode(0.322, 0.722, hp: 2), RuneNode(0.678, 0.722, hp: 2), RuneNode(0.272, 0.172), RuneNode(0.728, 0.172), RuneNode(0.5, 0.123, hp: 3), RuneNode(0.855, 0.421, type: RuneType.curse), RuneNode(0.145, 0.421), RuneNode(0.657, 0.345), RuneNode(0.343, 0.345)],
        edges: [Edge(6, 12), Edge(7, 11), Edge(4, 2, directed: true), Edge(5, 3, directed: true), Edge(0, 4), Edge(0, 5), Edge(9, 11, directed: true), Edge(10, 12, directed: true), Edge(1, 11), Edge(1, 12), Edge(6, 8), Edge(7, 8), Edge(8, 11), Edge(8, 12), Edge(1, 4, directed: true), Edge(1, 5, directed: true), Edge(4, 10), Edge(5, 9)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 2, tap: 1),
        plan: Plan(cuts: [2, 17], taps: [1, 3, 10]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.00, density: 0.0264, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.851), RuneNode(0.196, 0.324), RuneNode(0.804, 0.324, type: RuneType.curse), RuneNode(0.5, 0.359, hp: 2), RuneNode(0.622, 0.57, hp: 2), RuneNode(0.378, 0.57, hp: 2), RuneNode(0.825, 0.688), RuneNode(0.175, 0.688), RuneNode(0.5, 0.125), RuneNode(0.687, 0.814, type: RuneType.curse), RuneNode(0.313, 0.814), RuneNode(0.135, 0.505), RuneNode(0.322, 0.181), RuneNode(0.678, 0.181), RuneNode(0.865, 0.505)],
        edges: [Edge(6, 9), Edge(7, 10), Edge(7, 11), Edge(8, 12), Edge(8, 13), Edge(6, 14), Edge(9, 0, directed: true), Edge(10, 0, directed: true), Edge(11, 1, directed: true), Edge(12, 1, directed: true), Edge(13, 2, directed: true), Edge(14, 2, directed: true), Edge(3, 8), Edge(4, 6), Edge(5, 7), Edge(3, 4, directed: true), Edge(3, 5, directed: true), Edge(4, 5, directed: true)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(cut: 0, tap: 3),
        plan: Plan(cuts: [0, 10, 11], taps: [3, 3, 4]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.29, density: 0.0095, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.557, 0.845), RuneNode(0.155, 0.557), RuneNode(0.443, 0.155, type: RuneType.curse), RuneNode(0.845, 0.443), RuneNode(0.389, 0.619), RuneNode(0.381, 0.389), RuneNode(0.611, 0.381), RuneNode(0.619, 0.611), RuneNode(0.139, 0.367), RuneNode(0.633, 0.139), RuneNode(0.861, 0.633), RuneNode(0.367, 0.861), RuneNode(0.258, 0.174), RuneNode(0.826, 0.258, type: RuneType.curse), RuneNode(0.742, 0.826), RuneNode(0.174, 0.742)],
        edges: [Edge(0, 14), Edge(1, 15), Edge(2, 12), Edge(3, 13), Edge(11, 0, directed: true), Edge(8, 1, directed: true), Edge(9, 2, directed: true), Edge(10, 3, directed: true), Edge(12, 8, directed: true), Edge(13, 9, directed: true), Edge(14, 10, directed: true), Edge(15, 11, directed: true), Edge(4, 5), Edge(5, 6), Edge(6, 7), Edge(7, 4), Edge(0, 7, directed: true), Edge(1, 4, directed: true), Edge(2, 5, directed: true), Edge(3, 6, directed: true), Edge(11, 4, directed: true), Edge(8, 5, directed: true), Edge(9, 6, directed: true), Edge(10, 7, directed: true)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 2, tap: 9),
        plan: Plan(cuts: [2, 3, 6], taps: [9, 12]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.17, density: 0.0118, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.869, 0.365), RuneNode(0.131, 0.365), RuneNode(0.635, 0.869), RuneNode(0.635, 0.131), RuneNode(0.131, 0.635), RuneNode(0.869, 0.635, type: RuneType.curse), RuneNode(0.365, 0.131), RuneNode(0.365, 0.869, type: RuneType.curse), RuneNode(0.5, 0.689), RuneNode(0.311, 0.5), RuneNode(0.5, 0.311), RuneNode(0.689, 0.5), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.316, 0.684), RuneNode(0.684, 0.684), RuneNode(0.316, 0.316), RuneNode(0.684, 0.316)],
        edges: [Edge(13, 8, directed: true), Edge(14, 8, directed: true), Edge(15, 9, directed: true), Edge(13, 9, directed: true), Edge(16, 10, directed: true), Edge(15, 10, directed: true), Edge(14, 11, directed: true), Edge(16, 11, directed: true), Edge(8, 12), Edge(9, 12), Edge(10, 12), Edge(11, 12), Edge(0, 16), Edge(1, 15), Edge(2, 14), Edge(3, 16), Edge(4, 13), Edge(5, 14), Edge(6, 15), Edge(7, 13)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(cut: 17, tap: 0),
        plan: Plan(cuts: [17, 19], taps: [0, 1, 2, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.50, density: 0.0071, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.681, 0.441, type: RuneType.curse), RuneNode(0.319, 0.441, hp: 2), RuneNode(0.612, 0.654, hp: 2), RuneNode(0.5, 0.309, type: RuneType.curse), RuneNode(0.388, 0.654, hp: 2), RuneNode(0.168, 0.608), RuneNode(0.832, 0.608), RuneNode(0.295, 0.218), RuneNode(0.5, 0.849), RuneNode(0.705, 0.218), RuneNode(0.5, 0.111), RuneNode(0.87, 0.38), RuneNode(0.729, 0.815), RuneNode(0.271, 0.815), RuneNode(0.13, 0.38)],
        edges: [Edge(0, 11), Edge(1, 14), Edge(2, 12), Edge(3, 10), Edge(4, 13), Edge(0, 6, directed: true), Edge(1, 5, directed: true), Edge(2, 8, directed: true), Edge(3, 7, directed: true), Edge(4, 5, directed: true), Edge(0, 9, directed: true), Edge(1, 7, directed: true), Edge(2, 6, directed: true), Edge(3, 9, directed: true), Edge(4, 8, directed: true), Edge(5, 13), Edge(6, 12), Edge(7, 14), Edge(8, 13), Edge(9, 10), Edge(5, 14), Edge(6, 11), Edge(7, 10), Edge(8, 12), Edge(9, 11)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 1),
        plan: Plan(cuts: [0, 3], taps: [1, 1, 2, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.51, density: 0.0401, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.69, 0.188), RuneNode(0.856, 0.585), RuneNode(0.529, 0.864, type: RuneType.curse), RuneNode(0.162, 0.641), RuneNode(0.262, 0.222), RuneNode(0.407, 0.634, hp: 2), RuneNode(0.343, 0.453, hp: 2), RuneNode(0.496, 0.337, hp: 2), RuneNode(0.654, 0.446, hp: 2), RuneNode(0.599, 0.63, hp: 2), RuneNode(0.768, 0.795), RuneNode(0.302, 0.846), RuneNode(0.11, 0.418, type: RuneType.curse), RuneNode(0.457, 0.104), RuneNode(0.864, 0.337)],
        edges: [Edge(5, 6), Edge(6, 7), Edge(7, 8), Edge(8, 9), Edge(9, 5), Edge(14, 0, directed: true), Edge(10, 1, directed: true), Edge(11, 2, directed: true), Edge(12, 3, directed: true), Edge(13, 4, directed: true), Edge(5, 11), Edge(6, 12), Edge(7, 13), Edge(8, 14), Edge(9, 10), Edge(7, 0, directed: true), Edge(8, 1, directed: true), Edge(9, 2, directed: true), Edge(5, 3, directed: true), Edge(6, 4, directed: true)],
        taps: 5, cuts: 3, shells: 0, hint: Hint(cut: 7, tap: 5),
        plan: Plan(cuts: [7, 11, 17], taps: [5, 5, 6, 7, 8]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3],
    ),
  ],
  4: [
    BakedStage(
      phase: Phase.learn, score: 6.00, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.729), RuneNode(0.672, 0.416, type: RuneType.shield), RuneNode(0.328, 0.416), RuneNode(0.676, 0.825), RuneNode(0.324, 0.825), RuneNode(0.189, 0.265), RuneNode(0.811, 0.265)],
        edges: [Edge(0, 3), Edge(0, 4), Edge(1, 6), Edge(2, 5), Edge(3, 4), Edge(0, 1), Edge(0, 2)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2], taps: [0, 6]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.00, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.813), RuneNode(0.147, 0.377, type: RuneType.shield), RuneNode(0.853, 0.377), RuneNode(0.332, 0.179), RuneNode(0.668, 0.179), RuneNode(0.316, 0.67), RuneNode(0.684, 0.67)],
        edges: [Edge(0, 5), Edge(0, 6), Edge(1, 3), Edge(2, 4), Edge(1, 5), Edge(2, 6), Edge(5, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2], taps: [0, 3]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.00, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.119), RuneNode(0.176, 0.411, type: RuneType.shield), RuneNode(0.824, 0.411), RuneNode(0.371, 0.36), RuneNode(0.629, 0.36), RuneNode(0.271, 0.739), RuneNode(0.729, 0.739)],
        edges: [Edge(1, 3), Edge(2, 4), Edge(3, 4), Edge(0, 3), Edge(0, 4), Edge(1, 5), Edge(2, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 0, tap: 0),
        plan: Plan(cuts: [0], taps: [0, 5]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.00, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.881, 0.604, type: RuneType.shield), RuneNode(0.119, 0.604), RuneNode(0.732, 0.821), RuneNode(0.268, 0.821), RuneNode(0.5, 0.5), RuneNode(0.342, 0.37), RuneNode(0.658, 0.37)],
        edges: [Edge(4, 5), Edge(4, 6), Edge(0, 2), Edge(1, 3), Edge(5, 6), Edge(0, 6), Edge(1, 5)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 1),
        plan: Plan(cuts: [2], taps: [1, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.00, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.643, 0.676), RuneNode(0.357, 0.676), RuneNode(0.85, 0.326), RuneNode(0.15, 0.326), RuneNode(0.5, 0.828), RuneNode(0.865, 0.629, type: RuneType.shield), RuneNode(0.135, 0.629)],
        edges: [Edge(0, 4), Edge(1, 4), Edge(0, 5), Edge(1, 6), Edge(0, 1), Edge(2, 5), Edge(3, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2], taps: [0, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.00, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.784, 0.345, type: RuneType.shield), RuneNode(0.216, 0.345), RuneNode(0.381, 0.84), RuneNode(0.619, 0.84), RuneNode(0.5, 0.5), RuneNode(0.872, 0.545), RuneNode(0.128, 0.545)],
        edges: [Edge(0, 5), Edge(1, 6), Edge(2, 3), Edge(0, 4), Edge(1, 4), Edge(2, 4), Edge(3, 4)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 0, tap: 1),
        plan: Plan(cuts: [0], taps: [1, 5]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.24, density: 0.2143, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.323, 0.219), RuneNode(0.677, 0.219), RuneNode(0.256, 0.617), RuneNode(0.744, 0.617), RuneNode(0.5, 0.728), RuneNode(0.139, 0.352), RuneNode(0.861, 0.352, type: RuneType.shield)],
        edges: [Edge(1, 6), Edge(2, 7), Edge(0, 5), Edge(3, 5), Edge(4, 5), Edge(0, 3), Edge(0, 4), Edge(3, 6), Edge(4, 7)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1], taps: [0, 2]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 4, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.00, density: 0.2381, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.648, 0.652, type: RuneType.shield), RuneNode(0.352, 0.652), RuneNode(0.5, 0.145), RuneNode(0.171, 0.392), RuneNode(0.829, 0.392), RuneNode(0.5, 0.845), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 6), Edge(1, 6), Edge(0, 5), Edge(1, 5), Edge(0, 4), Edge(1, 3), Edge(5, 6), Edge(2, 6)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 1),
        plan: Plan(cuts: [0, 2], taps: [1, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 7.75, density: 0.0893, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.62, 0.5, hp: 2), RuneNode(0.38, 0.5, hp: 2), RuneNode(0.77, 0.703, type: RuneType.shield), RuneNode(0.23, 0.703, type: RuneType.shield), RuneNode(0.23, 0.297), RuneNode(0.77, 0.297), RuneNode(0.5, 0.33, hp: 2), RuneNode(0.5, 0.67, hp: 2)],
        edges: [Edge(0, 6), Edge(1, 6), Edge(1, 7), Edge(0, 7), Edge(0, 1, directed: true), Edge(7, 2, directed: true), Edge(7, 3, directed: true), Edge(6, 4, directed: true), Edge(6, 5, directed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 7.79, density: 0.0952, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.686, 0.147, type: RuneType.shield), RuneNode(0.713, 0.838), RuneNode(0.101, 0.515), RuneNode(0.88, 0.608, type: RuneType.shield), RuneNode(0.216, 0.775), RuneNode(0.404, 0.117), RuneNode(0.654, 0.613, hp: 2), RuneNode(0.326, 0.577, hp: 2), RuneNode(0.521, 0.311, hp: 2)],
        edges: [Edge(3, 6), Edge(4, 7), Edge(5, 8), Edge(0, 8), Edge(1, 6), Edge(2, 7), Edge(5, 0, directed: true), Edge(3, 1, directed: true), Edge(4, 2, directed: true), Edge(6, 7), Edge(7, 8), Edge(8, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 1),
        plan: Plan(cuts: [3], taps: [1, 4]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.29, density: 0.0848, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.87), RuneNode(0.18, 0.315), RuneNode(0.82, 0.315), RuneNode(0.605, 0.44, hp: 2), RuneNode(0.395, 0.44, hp: 2), RuneNode(0.5, 0.621, hp: 2), RuneNode(0.123, 0.545), RuneNode(0.877, 0.545), RuneNode(0.649, 0.151, type: RuneType.shield), RuneNode(0.273, 0.804), RuneNode(0.727, 0.804, type: RuneType.shield), RuneNode(0.351, 0.151)],
        edges: [Edge(3, 4), Edge(5, 3), Edge(4, 5), Edge(0, 9), Edge(0, 10), Edge(1, 11), Edge(1, 6), Edge(2, 7), Edge(2, 8), Edge(0, 5), Edge(1, 4), Edge(2, 3), Edge(6, 9, directed: true), Edge(7, 10, directed: true), Edge(8, 11, directed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 4, tap: 1),
        plan: Plan(cuts: [4], taps: [1, 4]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.54, density: 0.0556, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.327, 0.213), RuneNode(0.719, 0.247), RuneNode(0.808, 0.63, type: RuneType.curse), RuneNode(0.471, 0.833), RuneNode(0.174, 0.576, type: RuneType.shield), RuneNode(0.237, 0.794), RuneNode(0.139, 0.341), RuneNode(0.54, 0.108), RuneNode(0.885, 0.417), RuneNode(0.698, 0.841)],
        edges: [Edge(0, 6, directed: true), Edge(1, 7, directed: true), Edge(2, 8, directed: true), Edge(3, 9, directed: true), Edge(4, 5, directed: true), Edge(0, 7), Edge(1, 8), Edge(2, 9), Edge(3, 5), Edge(4, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 7, tap: 1),
        plan: Plan(cuts: [7], taps: [1, 3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.54, density: 0.1190, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.5, 0.247), RuneNode(0.753, 0.5), RuneNode(0.5, 0.753), RuneNode(0.247, 0.5), RuneNode(0.269, 0.269), RuneNode(0.731, 0.269, type: RuneType.shield), RuneNode(0.731, 0.731, type: RuneType.shield), RuneNode(0.269, 0.731), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 4), Edge(0, 5), Edge(1, 5), Edge(1, 6), Edge(2, 6), Edge(2, 7), Edge(3, 7), Edge(3, 4), Edge(0, 8, directed: true), Edge(1, 8, directed: true), Edge(2, 8, directed: true), Edge(3, 8, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 3], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.93, density: 0.0357, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.865, type: RuneType.shield), RuneNode(0.184, 0.318), RuneNode(0.816, 0.318), RuneNode(0.843, 0.698), RuneNode(0.157, 0.698), RuneNode(0.5, 0.104, type: RuneType.curse), RuneNode(0.355, 0.584), RuneNode(0.645, 0.584), RuneNode(0.5, 0.333)],
        edges: [Edge(3, 7), Edge(4, 6), Edge(5, 8), Edge(0, 6, directed: true), Edge(0, 7, directed: true), Edge(1, 8, directed: true), Edge(1, 6, directed: true), Edge(2, 7, directed: true), Edge(2, 8, directed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 1),
        plan: Plan(cuts: [2], taps: [1, 2]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.93, density: 0.0357, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.803, 0.406, type: RuneType.curse), RuneNode(0.197, 0.406), RuneNode(0.652, 0.713, hp: 2), RuneNode(0.348, 0.713, type: RuneType.shield), RuneNode(0.387, 0.287), RuneNode(0.613, 0.287), RuneNode(0.5, 0.102), RuneNode(0.5, 0.844), RuneNode(0.5, 0.5)],
        edges: [Edge(2, 7, directed: true), Edge(3, 7, directed: true), Edge(4, 6), Edge(5, 6), Edge(0, 5), Edge(1, 4), Edge(4, 5), Edge(8, 4, directed: true), Edge(8, 5, directed: true), Edge(2, 8, directed: true), Edge(3, 8, directed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 4, tap: 2),
        plan: Plan(cuts: [4], taps: [2, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.33, density: 0.0667, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.5, 0.895, type: RuneType.shield), RuneNode(0.158, 0.302), RuneNode(0.842, 0.303, type: RuneType.curse), RuneNode(0.119, 0.544), RuneNode(0.652, 0.148), RuneNode(0.729, 0.808), RuneNode(0.249, 0.763, hp: 2), RuneNode(0.398, 0.151, hp: 2), RuneNode(0.853, 0.586, hp: 2), RuneNode(0.5, 0.5)],
        edges: [Edge(5, 0, directed: true), Edge(3, 1, directed: true), Edge(4, 2, directed: true), Edge(3, 6), Edge(4, 7), Edge(5, 8), Edge(0, 6, directed: true), Edge(1, 7, directed: true), Edge(2, 8, directed: true), Edge(6, 9), Edge(7, 9), Edge(8, 9)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 3),
        plan: Plan(cuts: [2], taps: [3, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.40, density: 0.1339, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.811, 0.36, hp: 2), RuneNode(0.189, 0.36, type: RuneType.shield), RuneNode(0.378, 0.516), RuneNode(0.622, 0.516), RuneNode(0.5, 0.825), RuneNode(0.613, 0.17, type: RuneType.curse), RuneNode(0.387, 0.17), RuneNode(0.831, 0.688), RuneNode(0.169, 0.688)],
        edges: [Edge(6, 5, directed: true), Edge(2, 3), Edge(0, 3), Edge(1, 2), Edge(8, 2, directed: true), Edge(7, 3, directed: true), Edge(5, 0, directed: true), Edge(6, 1, directed: true), Edge(0, 7), Edge(1, 8), Edge(2, 4), Edge(3, 4), Edge(4, 7), Edge(4, 8)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 0, tap: 2),
        plan: Plan(cuts: [0, 3, 7], taps: [2, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4], edgeOrbit: [0, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.59, density: 0.0476, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.692, 0.766), RuneNode(0.234, 0.692), RuneNode(0.308, 0.234), RuneNode(0.766, 0.308), RuneNode(0.442, 0.711, type: RuneType.shield), RuneNode(0.289, 0.442, type: RuneType.shield), RuneNode(0.558, 0.289), RuneNode(0.711, 0.558), RuneNode(0.5, 0.5, hp: 2)],
        edges: [Edge(0, 7), Edge(1, 4), Edge(2, 5), Edge(3, 6), Edge(4, 8), Edge(5, 8), Edge(6, 8), Edge(7, 8), Edge(4, 0, directed: true), Edge(5, 1, directed: true), Edge(6, 2, directed: true), Edge(7, 3, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 2], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.72, density: 0.0429, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.742, 0.5), RuneNode(0.258, 0.5), RuneNode(0.5, 0.848, hp: 2), RuneNode(0.5, 0.152, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.237, 0.236, type: RuneType.shield), RuneNode(0.763, 0.236, type: RuneType.shield), RuneNode(0.763, 0.764), RuneNode(0.237, 0.764)],
        edges: [Edge(0, 4), Edge(1, 4), Edge(0, 6), Edge(1, 5), Edge(1, 8), Edge(0, 7), Edge(7, 2, directed: true), Edge(8, 2, directed: true), Edge(5, 3, directed: true), Edge(6, 3, directed: true)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1, 3, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.74, density: 0.1111, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.5, 0.113, type: RuneType.shield), RuneNode(0.868, 0.38), RuneNode(0.727, 0.813), RuneNode(0.273, 0.813, type: RuneType.shield), RuneNode(0.132, 0.38), RuneNode(0.39, 0.348, hp: 2), RuneNode(0.61, 0.348, hp: 2), RuneNode(0.679, 0.558, hp: 2), RuneNode(0.5, 0.688, hp: 2), RuneNode(0.321, 0.558, hp: 2)],
        edges: [Edge(6, 5, directed: true), Edge(7, 6, directed: true), Edge(8, 7, directed: true), Edge(9, 8, directed: true), Edge(5, 9, directed: true), Edge(0, 5), Edge(0, 6), Edge(1, 6), Edge(1, 7), Edge(2, 7), Edge(2, 8), Edge(3, 8), Edge(3, 9), Edge(4, 9), Edge(4, 5)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 5, tap: 1),
        plan: Plan(cuts: [5, 11], taps: [1, 2, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.22, density: 0.0273, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.212, 0.334, type: RuneType.shield), RuneNode(0.788, 0.334, type: RuneType.shield), RuneNode(0.5, 0.832, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.283, 0.625), RuneNode(0.717, 0.625), RuneNode(0.5, 0.25), RuneNode(0.761, 0.807), RuneNode(0.239, 0.807, type: RuneType.curse), RuneNode(0.104, 0.572), RuneNode(0.365, 0.121), RuneNode(0.635, 0.121), RuneNode(0.896, 0.572)],
        edges: [Edge(4, 8), Edge(5, 7), Edge(6, 10), Edge(4, 9), Edge(5, 12), Edge(6, 11), Edge(3, 4), Edge(3, 5), Edge(3, 6), Edge(0, 9, directed: true), Edge(1, 12, directed: true), Edge(1, 11, directed: true), Edge(2, 8, directed: true), Edge(2, 7, directed: true), Edge(0, 10, directed: true)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 2),
        plan: Plan(cuts: [0, 12], taps: [2, 2, 3]),
      ),
      nodeOrbit: [0, 0, 0, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.35, density: 0.0242, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.134, 0.332, type: RuneType.shield), RuneNode(0.866, 0.332, type: RuneType.curse), RuneNode(0.326, 0.196, hp: 2), RuneNode(0.674, 0.196, hp: 2), RuneNode(0.294, 0.57), RuneNode(0.706, 0.57), RuneNode(0.5, 0.104), RuneNode(0.221, 0.764, type: RuneType.shield), RuneNode(0.779, 0.764), RuneNode(0.5, 0.812), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.115, 0.541), RuneNode(0.885, 0.541)],
        edges: [Edge(4, 11), Edge(5, 12), Edge(2, 6), Edge(3, 6), Edge(7, 4, directed: true), Edge(8, 5, directed: true), Edge(0, 11, directed: true), Edge(1, 12, directed: true), Edge(4, 10), Edge(5, 10), Edge(0, 2, directed: true), Edge(1, 3, directed: true), Edge(7, 11), Edge(8, 12), Edge(7, 9), Edge(8, 9), Edge(4, 0, directed: true), Edge(5, 1, directed: true), Edge(9, 10), Edge(2, 3)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 12, tap: 2),
        plan: Plan(cuts: [12, 17], taps: [2, 2, 5]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 10],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.44, density: 0.0143, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.68, 0.32, hp: 2), RuneNode(0.32, 0.32, hp: 2), RuneNode(0.68, 0.68, type: RuneType.shield), RuneNode(0.32, 0.68, hp: 2), RuneNode(0.781, 0.5), RuneNode(0.219, 0.5), RuneNode(0.5, 0.781, type: RuneType.curse), RuneNode(0.5, 0.219, type: RuneType.shield), RuneNode(0.5, 0.5), RuneNode(0.673, 0.136), RuneNode(0.327, 0.136), RuneNode(0.864, 0.673), RuneNode(0.864, 0.327), RuneNode(0.327, 0.864), RuneNode(0.673, 0.864), RuneNode(0.136, 0.327), RuneNode(0.136, 0.673)],
        edges: [Edge(0, 9), Edge(1, 10), Edge(2, 11), Edge(0, 12), Edge(3, 13), Edge(2, 14), Edge(1, 15), Edge(3, 16), Edge(4, 11, directed: true), Edge(5, 16, directed: true), Edge(6, 13, directed: true), Edge(7, 10, directed: true), Edge(5, 15, directed: true), Edge(4, 12, directed: true), Edge(7, 9, directed: true), Edge(6, 14, directed: true), Edge(0, 8), Edge(1, 8), Edge(2, 8), Edge(3, 8), Edge(9, 10), Edge(11, 12), Edge(13, 14), Edge(15, 16)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2, 5], taps: [0, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 3, 3, 3, 3, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.11, density: 0.0027, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.162, 0.61), RuneNode(0.838, 0.61), RuneNode(0.291, 0.212, type: RuneType.shield), RuneNode(0.5, 0.856), RuneNode(0.709, 0.212), RuneNode(0.5, 0.142), RuneNode(0.84, 0.389, type: RuneType.curse), RuneNode(0.71, 0.789, type: RuneType.shield), RuneNode(0.29, 0.789), RuneNode(0.16, 0.389), RuneNode(0.407, 0.372), RuneNode(0.593, 0.372), RuneNode(0.65, 0.549), RuneNode(0.5, 0.658), RuneNode(0.35, 0.549)],
        edges: [Edge(10, 11), Edge(11, 12), Edge(12, 13), Edge(13, 14), Edge(14, 10), Edge(0, 14), Edge(1, 12), Edge(2, 10), Edge(3, 13), Edge(4, 11), Edge(8, 0, directed: true), Edge(7, 1, directed: true), Edge(9, 2, directed: true), Edge(8, 3, directed: true), Edge(5, 4, directed: true), Edge(9, 0, directed: true), Edge(6, 1, directed: true), Edge(5, 2, directed: true), Edge(7, 3, directed: true), Edge(6, 4, directed: true)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 7, tap: 5),
        plan: Plan(cuts: [7, 12], taps: [5, 8, 9]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.11, density: 0.0027, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.583, 0.668, hp: 2), RuneNode(0.366, 0.631, hp: 2), RuneNode(0.334, 0.413, hp: 2), RuneNode(0.531, 0.316, hp: 2), RuneNode(0.685, 0.473, hp: 2), RuneNode(0.333, 0.832, type: RuneType.curse), RuneNode(0.133, 0.444), RuneNode(0.44, 0.133, type: RuneType.shield), RuneNode(0.83, 0.329), RuneNode(0.764, 0.761), RuneNode(0.267, 0.237), RuneNode(0.678, 0.197), RuneNode(0.843, 0.576, type: RuneType.shield), RuneNode(0.534, 0.849), RuneNode(0.178, 0.64)],
        edges: [Edge(0, 13, directed: true), Edge(1, 14, directed: true), Edge(2, 10, directed: true), Edge(3, 11, directed: true), Edge(4, 12, directed: true), Edge(13, 5, directed: true), Edge(14, 6, directed: true), Edge(10, 7, directed: true), Edge(11, 8, directed: true), Edge(12, 9, directed: true), Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(3, 4), Edge(4, 0), Edge(0, 12), Edge(1, 13), Edge(2, 14), Edge(3, 10), Edge(4, 11)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 4, tap: 0),
        plan: Plan(cuts: [4, 5], taps: [0, 0, 9]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 16.48, density: 0.0022, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.391, 0.885, type: RuneType.curse), RuneNode(0.115, 0.391, hp: 2), RuneNode(0.609, 0.115, hp: 2), RuneNode(0.885, 0.609, hp: 2), RuneNode(0.867, 0.385, hp: 2), RuneNode(0.615, 0.867, hp: 2), RuneNode(0.133, 0.615, type: RuneType.shield), RuneNode(0.385, 0.133, type: RuneType.shield), RuneNode(0.435, 0.615), RuneNode(0.385, 0.435), RuneNode(0.565, 0.385), RuneNode(0.615, 0.565), RuneNode(0.219, 0.796), RuneNode(0.204, 0.219), RuneNode(0.781, 0.204), RuneNode(0.796, 0.781)],
        edges: [Edge(8, 9), Edge(9, 10), Edge(10, 11), Edge(11, 8), Edge(12, 0, directed: true), Edge(13, 1, directed: true), Edge(14, 2, directed: true), Edge(15, 3, directed: true), Edge(4, 14), Edge(5, 15), Edge(6, 12), Edge(7, 13), Edge(5, 0, directed: true), Edge(6, 1, directed: true), Edge(7, 2, directed: true), Edge(4, 3, directed: true), Edge(0, 8), Edge(1, 9), Edge(2, 10), Edge(3, 11), Edge(8, 12), Edge(9, 13), Edge(10, 14), Edge(11, 15)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(cut: 4, tap: 4),
        plan: Plan(cuts: [4, 12, 16], taps: [4, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
  ],
  5: [
    BakedStage(
      phase: Phase.learn, score: 4.75, density: 0.2667, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.625, 0.653), RuneNode(0.375, 0.653), RuneNode(0.375, 0.347), RuneNode(0.625, 0.347, type: RuneType.deflect), RuneNode(0.193, 0.5), RuneNode(0.807, 0.5)],
        edges: [Edge(0, 5), Edge(1, 4), Edge(2, 4), Edge(3, 5), Edge(0, 1), Edge(2, 3), Edge(0, 3), Edge(1, 2)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3], taps: [0]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1], edgeOrbit: [0, 0, 0, 0, 1, 1, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.41, density: 0.1667, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.274, 0.193), RuneNode(0.726, 0.193), RuneNode(0.654, 0.737), RuneNode(0.346, 0.737), RuneNode(0.5, 0.5, type: RuneType.deflect), RuneNode(0.791, 0.481), RuneNode(0.209, 0.481)],
        edges: [Edge(2, 4), Edge(3, 4), Edge(2, 5), Edge(3, 6), Edge(4, 5), Edge(4, 6), Edge(0, 6), Edge(1, 5), Edge(2, 3)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 0, tap: 2),
        plan: Plan(cuts: [0], taps: [2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.71, density: 0.1429, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.725, 0.5), RuneNode(0.275, 0.5), RuneNode(0.5, 0.725), RuneNode(0.5, 0.275, type: RuneType.deflect), RuneNode(0.239, 0.239), RuneNode(0.761, 0.239), RuneNode(0.761, 0.761), RuneNode(0.239, 0.761)],
        edges: [Edge(0, 5), Edge(1, 4), Edge(2, 6), Edge(3, 5), Edge(1, 7), Edge(0, 6), Edge(3, 4), Edge(2, 7), Edge(0, 2), Edge(1, 2), Edge(3, 1), Edge(0, 3)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3], taps: [0]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.88, density: 0.1111, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.8, 0.673, type: RuneType.deflect), RuneNode(0.2, 0.673), RuneNode(0.5, 0.153), RuneNode(0.5, 0.5), RuneNode(0.184, 0.317), RuneNode(0.816, 0.317), RuneNode(0.5, 0.865)],
        edges: [Edge(0, 3), Edge(1, 3), Edge(2, 3), Edge(0, 5), Edge(1, 4), Edge(1, 6), Edge(2, 5), Edge(2, 4), Edge(0, 6)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 6),
        plan: Plan(cuts: [3], taps: [6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.88, density: 0.1111, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.421, 0.257), RuneNode(0.75, 0.553), RuneNode(0.329, 0.69, type: RuneType.deflect), RuneNode(0.616, 0.791), RuneNode(0.19, 0.455), RuneNode(0.694, 0.254)],
        edges: [Edge(0, 1), Edge(0, 2), Edge(0, 3), Edge(1, 6), Edge(2, 4), Edge(3, 5), Edge(1, 5), Edge(2, 6), Edge(3, 4)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 5, tap: 4),
        plan: Plan(cuts: [5], taps: [4]),
      ),
      nodeOrbit: [0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.35, density: 0.0667, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.837), RuneNode(0.656, 0.627), RuneNode(0.344, 0.627, type: RuneType.deflect), RuneNode(0.5, 0.101), RuneNode(0.302, 0.278), RuneNode(0.698, 0.278)],
        edges: [Edge(0, 1), Edge(0, 2), Edge(3, 4), Edge(3, 5), Edge(1, 2), Edge(1, 5), Edge(2, 4)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 6, tap: 0),
        plan: Plan(cuts: [6], taps: [0]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.45, density: 0.0833, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.393, 0.272), RuneNode(0.728, 0.393, type: RuneType.deflect), RuneNode(0.607, 0.728), RuneNode(0.272, 0.607), RuneNode(0.5, 0.5), RuneNode(0.159, 0.43), RuneNode(0.57, 0.159), RuneNode(0.841, 0.57), RuneNode(0.43, 0.841)],
        edges: [Edge(0, 6), Edge(1, 7), Edge(2, 8), Edge(3, 5), Edge(0, 4), Edge(1, 4), Edge(2, 4), Edge(3, 4), Edge(0, 5), Edge(1, 6), Edge(2, 7), Edge(3, 8)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 1, tap: 6),
        plan: Plan(cuts: [1], taps: [6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.97, density: 0.0476, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.869), RuneNode(0.5, 0.309), RuneNode(0.743, 0.678, type: RuneType.deflect), RuneNode(0.257, 0.678), RuneNode(0.882, 0.504), RuneNode(0.118, 0.504), RuneNode(0.749, 0.33), RuneNode(0.251, 0.33)],
        edges: [Edge(4, 6), Edge(5, 7), Edge(2, 4), Edge(3, 5), Edge(1, 6), Edge(1, 7), Edge(0, 2), Edge(0, 3), Edge(2, 6), Edge(3, 7)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 3),
        plan: Plan(cuts: [2], taps: [3]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 7.75, density: 0.0893, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.248), RuneNode(0.5, 0.752), RuneNode(0.743, 0.5), RuneNode(0.257, 0.5), RuneNode(0.297, 0.295, type: RuneType.deflect), RuneNode(0.703, 0.295, type: RuneType.shield), RuneNode(0.703, 0.705, hp: 2), RuneNode(0.297, 0.705, hp: 2)],
        edges: [Edge(0, 4), Edge(0, 5), Edge(1, 6), Edge(1, 7), Edge(5, 2, directed: true), Edge(4, 3, directed: true), Edge(7, 3, directed: true), Edge(6, 2, directed: true), Edge(0, 2), Edge(0, 3), Edge(1, 3), Edge(1, 2)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 6, 7]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.67, density: 0.0952, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.878), RuneNode(0.5, 0.267), RuneNode(0.702, 0.399, type: RuneType.shield), RuneNode(0.298, 0.399, type: RuneType.deflect), RuneNode(0.664, 0.606, hp: 2), RuneNode(0.336, 0.606, hp: 2), RuneNode(0.239, 0.788), RuneNode(0.761, 0.788)],
        edges: [Edge(4, 7, directed: true), Edge(5, 6, directed: true), Edge(2, 4), Edge(3, 5), Edge(2, 1, directed: true), Edge(3, 1, directed: true), Edge(0, 6), Edge(0, 7), Edge(0, 4), Edge(0, 5), Edge(4, 5)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(cut: 3, tap: 0),
        plan: Plan(cuts: [3], taps: [0, 1, 4]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.00, density: 0.0370, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.289, 0.252), RuneNode(0.671, 0.222), RuneNode(0.817, 0.577), RuneNode(0.525, 0.825), RuneNode(0.199, 0.624), RuneNode(0.469, 0.134, type: RuneType.deflect), RuneNode(0.838, 0.357, type: RuneType.shield), RuneNode(0.74, 0.778), RuneNode(0.31, 0.814), RuneNode(0.142, 0.417)],
        edges: [Edge(5, 0, directed: true), Edge(6, 1, directed: true), Edge(7, 2, directed: true), Edge(8, 3, directed: true), Edge(9, 4, directed: true), Edge(0, 9), Edge(1, 5), Edge(2, 6), Edge(3, 7), Edge(4, 8)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 0, tap: 0),
        plan: Plan(cuts: [0], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.29, density: 0.0848, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.441, 0.663), RuneNode(0.388, 0.367), RuneNode(0.671, 0.47), RuneNode(0.893, 0.43, hp: 2), RuneNode(0.364, 0.875, hp: 2), RuneNode(0.243, 0.195, hp: 2), RuneNode(0.582, 0.116, hp: 2), RuneNode(0.792, 0.763, type: RuneType.curse), RuneNode(0.126, 0.622, type: RuneType.deflect), RuneNode(0.154, 0.385), RuneNode(0.773, 0.258), RuneNode(0.573, 0.857)],
        edges: [Edge(3, 10), Edge(4, 11), Edge(5, 9), Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(2, 3, directed: true), Edge(0, 11), Edge(1, 9), Edge(2, 10), Edge(6, 10), Edge(7, 11), Edge(8, 9), Edge(0, 1, directed: true), Edge(1, 2, directed: true), Edge(2, 0, directed: true), Edge(7, 3, directed: true), Edge(8, 4, directed: true), Edge(6, 5, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 10, tap: 0),
        plan: Plan(cuts: [10, 11], taps: [0, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.73, density: 0.0179, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.165, 0.332), RuneNode(0.835, 0.332, type: RuneType.deflect), RuneNode(0.5, 0.5), RuneNode(0.5, 0.83), RuneNode(0.5, 0.278), RuneNode(0.849, 0.582), RuneNode(0.151, 0.582), RuneNode(0.272, 0.787), RuneNode(0.728, 0.787, type: RuneType.shield)],
        edges: [Edge(2, 4), Edge(3, 7), Edge(3, 8), Edge(5, 8, directed: true), Edge(6, 7, directed: true), Edge(6, 0, directed: true), Edge(5, 1, directed: true), Edge(2, 3), Edge(0, 4), Edge(1, 4), Edge(5, 2, directed: true), Edge(6, 2, directed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 2, tap: 5),
        plan: Plan(cuts: [2], taps: [5, 6]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 4, 4, 5, 5], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.80, density: 0.0185, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.171, 0.375), RuneNode(0.829, 0.375), RuneNode(0.829, 0.625), RuneNode(0.171, 0.625), RuneNode(0.644, 0.784, type: RuneType.curse), RuneNode(0.356, 0.784), RuneNode(0.356, 0.216), RuneNode(0.644, 0.216), RuneNode(0.662, 0.5), RuneNode(0.338, 0.5, type: RuneType.deflect)],
        edges: [Edge(0, 9), Edge(1, 8), Edge(2, 8), Edge(3, 9), Edge(6, 0, directed: true), Edge(7, 1, directed: true), Edge(4, 2, directed: true), Edge(5, 3, directed: true), Edge(0, 3, directed: true), Edge(1, 2, directed: true), Edge(4, 5, directed: true), Edge(6, 7, directed: true), Edge(9, 8, directed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 0, tap: 5),
        plan: Plan(cuts: [0], taps: [5, 6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.88, density: 0.0881, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.249, 0.645, hp: 2), RuneNode(0.751, 0.645, hp: 2), RuneNode(0.5, 0.21, hp: 2), RuneNode(0.846, 0.3), RuneNode(0.154, 0.3), RuneNode(0.5, 0.899), RuneNode(0.5, 0.671, type: RuneType.shield), RuneNode(0.352, 0.414, type: RuneType.deflect), RuneNode(0.648, 0.414)],
        edges: [Edge(3, 8), Edge(4, 7), Edge(5, 6), Edge(0, 6, directed: true), Edge(1, 6, directed: true), Edge(2, 7, directed: true), Edge(0, 7, directed: true), Edge(1, 8, directed: true), Edge(2, 8, directed: true), Edge(0, 4), Edge(1, 3), Edge(2, 3), Edge(0, 5), Edge(1, 5), Edge(2, 4)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2, 3], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.19, density: 0.0119, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.146, 0.321, type: RuneType.shield), RuneNode(0.679, 0.146), RuneNode(0.854, 0.679), RuneNode(0.321, 0.854), RuneNode(0.139, 0.572), RuneNode(0.428, 0.139), RuneNode(0.861, 0.428, type: RuneType.deflect), RuneNode(0.572, 0.861), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(2, 6, directed: true), Edge(3, 7, directed: true), Edge(0, 5, directed: true), Edge(1, 6, directed: true), Edge(2, 7, directed: true), Edge(3, 4, directed: true), Edge(4, 8), Edge(5, 8), Edge(6, 8), Edge(7, 8)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 1),
        plan: Plan(taps: [1, 2, 3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.39, density: 0.0238, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.5, 0.29, type: RuneType.curse), RuneNode(0.71, 0.5), RuneNode(0.5, 0.71, type: RuneType.deflect), RuneNode(0.29, 0.5), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.763, 0.237), RuneNode(0.237, 0.237), RuneNode(0.763, 0.763), RuneNode(0.237, 0.763)],
        edges: [Edge(0, 4), Edge(1, 4), Edge(2, 4), Edge(3, 4), Edge(0, 5, directed: true), Edge(0, 6, directed: true), Edge(1, 7, directed: true), Edge(1, 5, directed: true), Edge(2, 8, directed: true), Edge(2, 7, directed: true), Edge(3, 6, directed: true), Edge(3, 8, directed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(cut: 0, tap: 1),
        plan: Plan(cuts: [0, 2], taps: [1, 3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.46, density: 0.0536, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.212, 0.334), RuneNode(0.788, 0.334, type: RuneType.curse), RuneNode(0.5, 0.832), RuneNode(0.619, 0.166), RuneNode(0.381, 0.166), RuneNode(0.73, 0.77), RuneNode(0.849, 0.564), RuneNode(0.151, 0.564), RuneNode(0.27, 0.77, type: RuneType.deflect)],
        edges: [Edge(4, 3, directed: true), Edge(6, 5, directed: true), Edge(8, 7, directed: true), Edge(0, 4), Edge(1, 3), Edge(1, 6), Edge(2, 5), Edge(2, 8), Edge(0, 7)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 2, tap: 0),
        plan: Plan(cuts: [2, 4, 5], taps: [0, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.73, density: 0.0083, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.694, 0.767), RuneNode(0.306, 0.767), RuneNode(0.187, 0.398, type: RuneType.deflect), RuneNode(0.5, 0.171), RuneNode(0.813, 0.398, type: RuneType.shield), RuneNode(0.288, 0.208), RuneNode(0.712, 0.208), RuneNode(0.843, 0.612), RuneNode(0.5, 0.861), RuneNode(0.157, 0.612)],
        edges: [Edge(0, 7, directed: true), Edge(1, 9, directed: true), Edge(1, 8, directed: true), Edge(2, 5, directed: true), Edge(2, 9, directed: true), Edge(3, 6, directed: true), Edge(3, 5, directed: true), Edge(4, 7, directed: true), Edge(4, 6, directed: true), Edge(0, 8, directed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(tap: 0),
        plan: Plan(taps: [0, 1, 3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.94, density: 0.0069, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.372, 0.176), RuneNode(0.845, 0.551), RuneNode(0.284, 0.773), RuneNode(0.158, 0.508), RuneNode(0.664, 0.2), RuneNode(0.678, 0.792, type: RuneType.deflect), RuneNode(0.5, 0.5), RuneNode(0.837, 0.346, type: RuneType.shield), RuneNode(0.464, 0.869), RuneNode(0.198, 0.285)],
        edges: [Edge(9, 0, directed: true), Edge(7, 1, directed: true), Edge(8, 2, directed: true), Edge(3, 9, directed: true), Edge(4, 7, directed: true), Edge(5, 8, directed: true), Edge(0, 4), Edge(1, 5), Edge(2, 3), Edge(3, 6), Edge(4, 6), Edge(5, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(cut: 5, tap: 1),
        plan: Plan(cuts: [5], taps: [1, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.27, density: 0.0109, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.674, 0.601, type: RuneType.deflect), RuneNode(0.326, 0.601, hp: 2), RuneNode(0.5, 0.299, hp: 2), RuneNode(0.856, 0.56), RuneNode(0.144, 0.56), RuneNode(0.27, 0.778), RuneNode(0.626, 0.162), RuneNode(0.374, 0.162), RuneNode(0.73, 0.778), RuneNode(0.83, 0.309, type: RuneType.deflect), RuneNode(0.17, 0.309, type: RuneType.shield), RuneNode(0.5, 0.881), RuneNode(0.5, 0.5, hp: 2)],
        edges: [Edge(0, 3), Edge(1, 4), Edge(1, 5), Edge(2, 6), Edge(2, 7), Edge(0, 8), Edge(0, 12), Edge(1, 12), Edge(2, 12), Edge(8, 3, directed: true), Edge(5, 4, directed: true), Edge(7, 6, directed: true), Edge(3, 9), Edge(4, 10), Edge(5, 11), Edge(6, 9), Edge(7, 10), Edge(8, 11)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(cut: 0, tap: 2),
        plan: Plan(cuts: [0, 5, 13], taps: [2, 5, 7]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.99, density: 0.0065, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.321, 0.36), RuneNode(0.679, 0.36, type: RuneType.deflect), RuneNode(0.635, 0.827, type: RuneType.deflect), RuneNode(0.365, 0.827), RuneNode(0.5, 0.649, hp: 2), RuneNode(0.804, 0.743), RuneNode(0.196, 0.743), RuneNode(0.614, 0.122), RuneNode(0.386, 0.122, type: RuneType.curse), RuneNode(0.873, 0.495), RuneNode(0.127, 0.495), RuneNode(0.5, 0.317, hp: 2), RuneNode(0.842, 0.283), RuneNode(0.158, 0.283)],
        edges: [Edge(0, 13, directed: true), Edge(1, 12, directed: true), Edge(0, 11), Edge(1, 11), Edge(2, 5), Edge(3, 6), Edge(9, 12), Edge(10, 13), Edge(2, 4), Edge(3, 4), Edge(7, 11), Edge(8, 11), Edge(0, 10), Edge(1, 9), Edge(8, 0, directed: true), Edge(7, 1, directed: true), Edge(5, 9), Edge(6, 10), Edge(2, 3), Edge(4, 5), Edge(4, 6)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 3, 11], taps: [0, 4, 7]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 10, 10],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.19, density: 0.0026, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.5, 0.798, hp: 2), RuneNode(0.217, 0.592, hp: 2), RuneNode(0.325, 0.259, hp: 2), RuneNode(0.675, 0.259, hp: 2), RuneNode(0.783, 0.592, hp: 2), RuneNode(0.87, 0.38, type: RuneType.deflect), RuneNode(0.13, 0.38, type: RuneType.deflect), RuneNode(0.729, 0.815, type: RuneType.curse), RuneNode(0.5, 0.111, hp: 2), RuneNode(0.271, 0.815, hp: 2), RuneNode(0.667, 0.446), RuneNode(0.333, 0.446), RuneNode(0.603, 0.642), RuneNode(0.5, 0.324), RuneNode(0.397, 0.642)],
        edges: [Edge(0, 12), Edge(0, 14), Edge(1, 14), Edge(1, 11), Edge(2, 11), Edge(2, 13), Edge(3, 13), Edge(3, 10), Edge(4, 10), Edge(4, 12), Edge(12, 10, directed: true), Edge(14, 11, directed: true), Edge(14, 12, directed: true), Edge(11, 13, directed: true), Edge(13, 10, directed: true), Edge(0, 7), Edge(0, 9), Edge(1, 9), Edge(1, 6), Edge(2, 6), Edge(2, 8), Edge(3, 8), Edge(3, 5), Edge(4, 5), Edge(4, 7)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 15, tap: 1),
        plan: Plan(cuts: [15, 22, 24], taps: [1, 11]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.68, density: 0.0044, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.606, 0.633, hp: 2), RuneNode(0.367, 0.606, hp: 2), RuneNode(0.394, 0.367, hp: 2), RuneNode(0.633, 0.394, hp: 2), RuneNode(0.185, 0.354), RuneNode(0.646, 0.185), RuneNode(0.815, 0.646, type: RuneType.shield), RuneNode(0.354, 0.815), RuneNode(0.723, 0.817), RuneNode(0.183, 0.723), RuneNode(0.277, 0.183, type: RuneType.deflect), RuneNode(0.817, 0.277), RuneNode(0.54, 0.808), RuneNode(0.192, 0.54, type: RuneType.deflect), RuneNode(0.46, 0.192), RuneNode(0.808, 0.46)],
        edges: [Edge(8, 12), Edge(9, 13), Edge(10, 14), Edge(11, 15), Edge(4, 13), Edge(5, 14), Edge(6, 15), Edge(7, 12), Edge(0, 12), Edge(1, 13), Edge(2, 14), Edge(3, 15), Edge(4, 10), Edge(5, 11), Edge(6, 8), Edge(7, 9), Edge(8, 0, directed: true), Edge(9, 1, directed: true), Edge(10, 2, directed: true), Edge(11, 3, directed: true), Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(3, 0)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(cut: 1, tap: 0),
        plan: Plan(cuts: [1, 6, 12], taps: [0, 4, 11]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.78, density: 0.0015, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.575, 0.856), RuneNode(0.184, 0.681), RuneNode(0.23, 0.256, type: RuneType.deflect), RuneNode(0.649, 0.168, type: RuneType.shield), RuneNode(0.862, 0.539), RuneNode(0.782, 0.743), RuneNode(0.356, 0.843), RuneNode(0.129, 0.47), RuneNode(0.414, 0.138), RuneNode(0.818, 0.307), RuneNode(0.347, 0.427), RuneNode(0.522, 0.332), RuneNode(0.667, 0.469, type: RuneType.deflect), RuneNode(0.581, 0.649), RuneNode(0.383, 0.623)],
        edges: [Edge(10, 11, directed: true), Edge(11, 12, directed: true), Edge(12, 13, directed: true), Edge(13, 14, directed: true), Edge(14, 10, directed: true), Edge(0, 13), Edge(1, 14), Edge(2, 10), Edge(3, 11), Edge(4, 12), Edge(0, 6, directed: true), Edge(1, 7, directed: true), Edge(2, 8, directed: true), Edge(3, 9, directed: true), Edge(4, 5, directed: true), Edge(5, 13), Edge(6, 14), Edge(7, 10), Edge(8, 11), Edge(9, 12), Edge(0, 5), Edge(1, 6), Edge(2, 7), Edge(3, 8), Edge(4, 9)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(cut: 7, tap: 4),
        plan: Plan(cuts: [7, 8, 12], taps: [4, 9]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.deep, score: 17.23, density: 0.0030, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.5, 0.314, hp: 2), RuneNode(0.686, 0.5, hp: 2), RuneNode(0.5, 0.686, hp: 2), RuneNode(0.314, 0.5, hp: 2), RuneNode(0.242, 0.758, type: RuneType.shield), RuneNode(0.758, 0.758), RuneNode(0.242, 0.242, type: RuneType.deflect), RuneNode(0.758, 0.242), RuneNode(0.131, 0.6), RuneNode(0.869, 0.6), RuneNode(0.4, 0.131), RuneNode(0.4, 0.869), RuneNode(0.869, 0.4, type: RuneType.deflect), RuneNode(0.131, 0.4), RuneNode(0.6, 0.869), RuneNode(0.6, 0.131)],
        edges: [Edge(0, 1, directed: true), Edge(0, 2, directed: true), Edge(0, 3, directed: true), Edge(0, 4, directed: true), Edge(5, 9), Edge(6, 10), Edge(7, 11), Edge(5, 12), Edge(8, 13), Edge(7, 14), Edge(6, 15), Edge(8, 16), Edge(9, 14), Edge(10, 13), Edge(11, 16), Edge(12, 15), Edge(1, 11), Edge(1, 16), Edge(2, 13), Edge(2, 10), Edge(3, 15), Edge(3, 12), Edge(4, 9), Edge(4, 14)],
        taps: 4, cuts: 3, shells: 0, hint: Hint(cut: 4, tap: 0),
        plan: Plan(cuts: [4, 8, 13], taps: [0, 1, 2, 4]),
      ),
      nodeOrbit: [0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3],
    ),
  ],
  6: [
    BakedStage(
      phase: Phase.learn, score: 5.41, density: 0.1667, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.835, 0.572), RuneNode(0.165, 0.572), RuneNode(0.5, 0.628), RuneNode(0.285, 0.818, type: RuneType.warden), RuneNode(0.715, 0.818), RuneNode(0.791, 0.264, type: RuneType.curse), RuneNode(0.209, 0.264)],
        edges: [Edge(0, 4), Edge(1, 3), Edge(2, 3), Edge(2, 4), Edge(0, 5), Edge(1, 6), Edge(0, 2), Edge(1, 2)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 5, tap: 0),
        plan: Plan(shells: [5], taps: [0]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.41, density: 0.1667, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.381), RuneNode(0.863, 0.578), RuneNode(0.137, 0.578, type: RuneType.curse), RuneNode(0.5, 0.641), RuneNode(0.5, 0.872, type: RuneType.warden), RuneNode(0.326, 0.188), RuneNode(0.674, 0.188)],
        edges: [Edge(3, 4), Edge(0, 5), Edge(0, 6), Edge(0, 3), Edge(5, 6), Edge(1, 3), Edge(2, 3)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 2, tap: 0),
        plan: Plan(shells: [2], taps: [0]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.71, density: 0.1429, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.148, type: RuneType.warden), RuneNode(0.5, 0.852, type: RuneType.curse), RuneNode(0.167, 0.343), RuneNode(0.833, 0.343), RuneNode(0.833, 0.657), RuneNode(0.167, 0.657), RuneNode(0.5, 0.628), RuneNode(0.5, 0.372)],
        edges: [Edge(0, 7), Edge(1, 6), Edge(6, 7), Edge(2, 5), Edge(3, 4), Edge(2, 7), Edge(3, 7), Edge(4, 6), Edge(5, 6)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 1, tap: 2),
        plan: Plan(shells: [1], taps: [2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.71, density: 0.1429, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.5, 0.892), RuneNode(0.108, 0.5), RuneNode(0.5, 0.108, type: RuneType.warden), RuneNode(0.892, 0.5, type: RuneType.curse), RuneNode(0.345, 0.5), RuneNode(0.655, 0.5), RuneNode(0.5, 0.345), RuneNode(0.5, 0.655)],
        edges: [Edge(4, 6), Edge(5, 6), Edge(7, 5), Edge(4, 7), Edge(0, 7), Edge(1, 4), Edge(2, 6), Edge(3, 5)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 3, tap: 0),
        plan: Plan(shells: [3], taps: [0]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.98, density: 0.1250, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.397, 0.441), RuneNode(0.603, 0.441), RuneNode(0.5, 0.619), RuneNode(0.729, 0.804, type: RuneType.curse), RuneNode(0.271, 0.804), RuneNode(0.122, 0.546), RuneNode(0.351, 0.149), RuneNode(0.649, 0.149), RuneNode(0.878, 0.546, type: RuneType.warden)],
        edges: [Edge(0, 1), Edge(1, 2), Edge(2, 0), Edge(0, 5), Edge(1, 8), Edge(1, 7), Edge(2, 4), Edge(2, 3), Edge(0, 6)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 3, tap: 0),
        plan: Plan(shells: [3], taps: [0]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.98, density: 0.1250, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.892, 0.481, type: RuneType.curse), RuneNode(0.32, 0.849), RuneNode(0.288, 0.17), RuneNode(0.664, 0.515), RuneNode(0.405, 0.635), RuneNode(0.431, 0.35), RuneNode(0.72, 0.296), RuneNode(0.566, 0.792), RuneNode(0.214, 0.411, type: RuneType.warden)],
        edges: [Edge(3, 6), Edge(4, 7), Edge(5, 8), Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(3, 4), Edge(4, 5), Edge(5, 3)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 0, tap: 1),
        plan: Plan(shells: [0], taps: [1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.98, density: 0.1250, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.516, 0.3), RuneNode(0.7, 0.516), RuneNode(0.484, 0.7), RuneNode(0.3, 0.484), RuneNode(0.196, 0.747, type: RuneType.curse), RuneNode(0.253, 0.196), RuneNode(0.804, 0.253), RuneNode(0.747, 0.804, type: RuneType.warden)],
        edges: [Edge(0, 1), Edge(0, 2), Edge(0, 3), Edge(0, 4), Edge(1, 6), Edge(2, 7), Edge(3, 8), Edge(4, 5), Edge(1, 2), Edge(2, 3), Edge(3, 4), Edge(4, 1)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 5, tap: 0),
        plan: Plan(shells: [5], taps: [0]),
      ),
      nodeOrbit: [0, 1, 1, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 5.98, density: 0.1250, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.685, 0.408), RuneNode(0.315, 0.408, type: RuneType.warden), RuneNode(0.5, 0.817), RuneNode(0.853, 0.612), RuneNode(0.147, 0.612, type: RuneType.curse), RuneNode(0.662, 0.142), RuneNode(0.338, 0.142), RuneNode(0.62, 0.638), RuneNode(0.38, 0.638)],
        edges: [Edge(2, 7), Edge(2, 8), Edge(3, 7), Edge(4, 8), Edge(0, 7), Edge(1, 8), Edge(7, 8), Edge(0, 5), Edge(1, 6), Edge(5, 6)],
        taps: 1, cuts: 0, shells: 1, hint: Hint(shell: 4, tap: 0),
        plan: Plan(shells: [4], taps: [0]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.18, density: 0.0754, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.339, 0.5, hp: 2), RuneNode(0.661, 0.5, hp: 2), RuneNode(0.823, 0.676), RuneNode(0.177, 0.676, type: RuneType.curse), RuneNode(0.177, 0.324, type: RuneType.warden), RuneNode(0.823, 0.324), RuneNode(0.5, 0.854, type: RuneType.curse), RuneNode(0.5, 0.146), RuneNode(0.5, 0.646), RuneNode(0.5, 0.354)],
        edges: [Edge(6, 8), Edge(7, 9), Edge(0, 8), Edge(1, 8), Edge(1, 9), Edge(0, 9), Edge(0, 3), Edge(1, 2), Edge(1, 5), Edge(0, 4)],
        taps: 2, cuts: 1, shells: 1, hint: Hint(shell: 3, cut: 0, tap: 0),
        plan: Plan(cuts: [0], shells: [3], taps: [0, 0]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.34, density: 0.0595, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.326, 0.16, type: RuneType.warden), RuneNode(0.84, 0.326), RuneNode(0.674, 0.84, type: RuneType.curse), RuneNode(0.16, 0.674, type: RuneType.curse), RuneNode(0.403, 0.714, hp: 2), RuneNode(0.286, 0.403, hp: 2), RuneNode(0.597, 0.286, hp: 2), RuneNode(0.714, 0.597, hp: 2), RuneNode(0.5, 0.5)],
        edges: [Edge(4, 8), Edge(5, 8), Edge(6, 8), Edge(7, 8), Edge(0, 5), Edge(1, 6), Edge(2, 7), Edge(3, 4), Edge(4, 5), Edge(5, 6), Edge(6, 7), Edge(7, 4)],
        taps: 2, cuts: 1, shells: 1, hint: Hint(shell: 3, cut: 6, tap: 1),
        plan: Plan(cuts: [6], shells: [3], taps: [1, 6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.50, density: 0.0516, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.179, 0.653, type: RuneType.curse), RuneNode(0.821, 0.653, type: RuneType.warden), RuneNode(0.165, 0.396), RuneNode(0.835, 0.396), RuneNode(0.5, 0.136, type: RuneType.shield), RuneNode(0.5, 0.356, hp: 2), RuneNode(0.5, 0.612), RuneNode(0.63, 0.785), RuneNode(0.37, 0.785)],
        edges: [Edge(6, 7), Edge(6, 8), Edge(4, 5), Edge(0, 8), Edge(1, 7), Edge(5, 6), Edge(0, 2), Edge(1, 3), Edge(7, 8), Edge(2, 5), Edge(3, 5)],
        taps: 2, cuts: 1, shells: 1, hint: Hint(shell: 0, cut: 3, tap: 2),
        plan: Plan(cuts: [3], shells: [0], taps: [2, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 5, 5], edgeOrbit: [0, 0, 1, 2, 2, 3, 4, 4, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.93, density: 0.0357, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.282, 0.626, hp: 2), RuneNode(0.718, 0.626, hp: 2), RuneNode(0.5, 0.249, type: RuneType.warden), RuneNode(0.193, 0.323, type: RuneType.curse), RuneNode(0.807, 0.323, type: RuneType.curse), RuneNode(0.5, 0.854), RuneNode(0.632, 0.424), RuneNode(0.368, 0.424), RuneNode(0.5, 0.652)],
        edges: [Edge(3, 7), Edge(4, 6), Edge(5, 8), Edge(0, 7), Edge(1, 6), Edge(2, 6), Edge(0, 8), Edge(1, 8), Edge(2, 7)],
        taps: 3, cuts: 1, shells: 1, hint: Hint(shell: 4, cut: 0, tap: 0),
        plan: Plan(cuts: [0], shells: [4], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.08, density: 0.0312, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.744), RuneNode(0.753, 0.541, type: RuneType.warden), RuneNode(0.247, 0.541), RuneNode(0.728, 0.281, type: RuneType.curse), RuneNode(0.272, 0.281, type: RuneType.curse), RuneNode(0.5, 0.298), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.257, 0.757, hp: 2), RuneNode(0.743, 0.757, hp: 2)],
        edges: [Edge(5, 6), Edge(1, 8), Edge(2, 7), Edge(3, 5), Edge(4, 5), Edge(0, 7), Edge(0, 8), Edge(0, 6), Edge(1, 6), Edge(2, 6)],
        taps: 3, cuts: 1, shells: 1, hint: Hint(shell: 4, cut: 3, tap: 0),
        plan: Plan(cuts: [3], shells: [4], taps: [0, 2, 8]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 4, 5, 5], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.40, density: 0.0214, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.201, 0.5, hp: 2), RuneNode(0.799, 0.5, type: RuneType.warden), RuneNode(0.628, 0.277), RuneNode(0.372, 0.277), RuneNode(0.372, 0.723), RuneNode(0.628, 0.723), RuneNode(0.5, 0.885, type: RuneType.shield), RuneNode(0.5, 0.115, type: RuneType.curse)],
        edges: [Edge(2, 7), Edge(3, 7), Edge(4, 6), Edge(5, 6), Edge(2, 3), Edge(4, 5), Edge(0, 3), Edge(1, 2), Edge(1, 5), Edge(0, 4)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 6, cut: 0, tap: 0),
        plan: Plan(cuts: [0], shells: [6, 7], taps: [0, 0]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.68, density: 0.0185, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.854, 0.5), RuneNode(0.146, 0.5), RuneNode(0.5, 0.854), RuneNode(0.5, 0.146), RuneNode(0.773, 0.227, type: RuneType.curse), RuneNode(0.227, 0.227, type: RuneType.shield), RuneNode(0.773, 0.773, type: RuneType.warden), RuneNode(0.227, 0.773, hp: 2), RuneNode(0.5, 0.5, hp: 2)],
        edges: [Edge(0, 4), Edge(1, 5), Edge(2, 6), Edge(3, 4), Edge(1, 7), Edge(0, 6), Edge(3, 5), Edge(2, 7), Edge(0, 8), Edge(1, 8), Edge(2, 8), Edge(3, 8)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 4, cut: 0, tap: 0),
        plan: Plan(cuts: [0], shells: [4, 5], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.10, density: 0.0143, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.341, 0.689), RuneNode(0.416, 0.267), RuneNode(0.743, 0.543), RuneNode(0.195, 0.385, type: RuneType.curse), RuneNode(0.752, 0.294), RuneNode(0.553, 0.821), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.607, 0.141, type: RuneType.shield), RuneNode(0.757, 0.772, type: RuneType.warden), RuneNode(0.136, 0.586)],
        edges: [Edge(3, 9), Edge(4, 7), Edge(5, 8), Edge(0, 9), Edge(1, 7), Edge(2, 8), Edge(0, 6), Edge(1, 6), Edge(2, 6), Edge(0, 5), Edge(1, 3), Edge(2, 4)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 3, cut: 0, tap: 0),
        plan: Plan(cuts: [0], shells: [3, 7], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.10, density: 0.0143, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.193, 0.731), RuneNode(0.453, 0.118), RuneNode(0.854, 0.651), RuneNode(0.538, 0.751, hp: 2), RuneNode(0.263, 0.408, hp: 2), RuneNode(0.698, 0.341, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.242, 0.195, type: RuneType.shield), RuneNode(0.893, 0.429, type: RuneType.curse), RuneNode(0.365, 0.876, type: RuneType.warden)],
        edges: [Edge(3, 9), Edge(4, 7), Edge(5, 8), Edge(0, 9), Edge(1, 7), Edge(2, 8), Edge(3, 6), Edge(4, 6), Edge(5, 6), Edge(0, 4), Edge(1, 5), Edge(2, 3), Edge(0, 3), Edge(1, 4), Edge(2, 5)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 8, cut: 1, tap: 0),
        plan: Plan(cuts: [1], shells: [8, 8], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.60, density: 0.0093, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.33, 0.581), RuneNode(0.371, 0.363), RuneNode(0.59, 0.335), RuneNode(0.685, 0.535), RuneNode(0.524, 0.687), RuneNode(0.706, 0.17, hp: 2), RuneNode(0.878, 0.594, type: RuneType.curse), RuneNode(0.527, 0.888, hp: 2), RuneNode(0.139, 0.646, type: RuneType.curse), RuneNode(0.25, 0.202, type: RuneType.warden)],
        edges: [Edge(0, 8), Edge(1, 9), Edge(2, 5), Edge(3, 6), Edge(4, 7), Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(3, 4), Edge(4, 0)],
        taps: 3, cuts: 1, shells: 1, hint: Hint(shell: 6, cut: 0, tap: 0),
        plan: Plan(cuts: [0], shells: [6], taps: [0, 5, 7]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 13.19, density: 0.0119, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.828, 0.45), RuneNode(0.172, 0.45), RuneNode(0.379, 0.809, type: RuneType.shield), RuneNode(0.707, 0.241, type: RuneType.curse), RuneNode(0.293, 0.241, type: RuneType.warden), RuneNode(0.621, 0.809), RuneNode(0.396, 0.44, hp: 2), RuneNode(0.604, 0.44, hp: 2), RuneNode(0.5, 0.62, hp: 2)],
        edges: [Edge(6, 7), Edge(7, 8), Edge(8, 6), Edge(0, 7), Edge(1, 6), Edge(2, 8), Edge(3, 7), Edge(4, 6), Edge(5, 8), Edge(0, 3), Edge(1, 4), Edge(2, 5)],
        taps: 3, cuts: 1, shells: 2, hint: Hint(shell: 3, cut: 5, tap: 0),
        plan: Plan(cuts: [5], shells: [3, 3], taps: [0, 1, 6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 14.51, density: 0.0042, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.324, 0.257, hp: 2), RuneNode(0.676, 0.257, hp: 2), RuneNode(0.786, 0.593, hp: 2), RuneNode(0.5, 0.8, hp: 2), RuneNode(0.214, 0.593, hp: 2), RuneNode(0.5, 0.142, type: RuneType.curse), RuneNode(0.84, 0.389), RuneNode(0.71, 0.79, type: RuneType.shield), RuneNode(0.29, 0.79, type: RuneType.warden), RuneNode(0.16, 0.389)],
        edges: [Edge(0, 5), Edge(1, 5), Edge(1, 6), Edge(2, 6), Edge(2, 7), Edge(3, 7), Edge(3, 8), Edge(4, 8), Edge(4, 9), Edge(0, 9), Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(3, 4), Edge(4, 0)],
        taps: 3, cuts: 1, shells: 2, hint: Hint(shell: 5, cut: 0, tap: 0),
        plan: Plan(cuts: [0], shells: [5, 7], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.44, density: 0.0040, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.712), RuneNode(0.316, 0.394), RuneNode(0.684, 0.394, type: RuneType.curse), RuneNode(0.5, 0.217, type: RuneType.curse), RuneNode(0.745, 0.641, type: RuneType.warden), RuneNode(0.255, 0.641, type: RuneType.curse), RuneNode(0.774, 0.219), RuneNode(0.226, 0.219), RuneNode(0.607, 0.878), RuneNode(0.881, 0.403), RuneNode(0.119, 0.403), RuneNode(0.393, 0.878), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 8), Edge(0, 11), Edge(1, 10), Edge(1, 7), Edge(2, 6), Edge(2, 9), Edge(0, 12), Edge(1, 12), Edge(2, 12), Edge(6, 9), Edge(7, 10), Edge(8, 11), Edge(3, 6, directed: true), Edge(3, 7, directed: true), Edge(4, 8, directed: true), Edge(4, 9, directed: true), Edge(5, 10, directed: true), Edge(5, 11, directed: true)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 2, cut: 4, tap: 0),
        plan: Plan(cuts: [4], shells: [2, 2], taps: [0, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.95, density: 0.0026, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.682), RuneNode(0.5, 0.148), RuneNode(0.806, 0.704), RuneNode(0.194, 0.704), RuneNode(0.638, 0.814), RuneNode(0.362, 0.814, type: RuneType.shield), RuneNode(0.5, 0.367), RuneNode(0.728, 0.419, hp: 2), RuneNode(0.272, 0.419, hp: 2), RuneNode(0.295, 0.177, type: RuneType.curse), RuneNode(0.705, 0.177, type: RuneType.warden), RuneNode(0.899, 0.512, type: RuneType.curse), RuneNode(0.101, 0.512, hp: 2)],
        edges: [Edge(4, 0, directed: true), Edge(5, 0, directed: true), Edge(7, 11), Edge(8, 12), Edge(2, 4), Edge(3, 5), Edge(1, 9), Edge(1, 10), Edge(2, 11), Edge(3, 12), Edge(1, 6), Edge(6, 7, directed: true), Edge(6, 8, directed: true), Edge(2, 7), Edge(3, 8), Edge(0, 2), Edge(0, 3)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 9, cut: 2, tap: 0),
        plan: Plan(cuts: [2], shells: [9, 11], taps: [0, 1]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 7, 7, 8, 8],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.05, density: 0.0029, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.897), RuneNode(0.802, 0.299, type: RuneType.warden), RuneNode(0.198, 0.299, type: RuneType.curse), RuneNode(0.5, 0.617), RuneNode(0.691, 0.624), RuneNode(0.309, 0.624), RuneNode(0.602, 0.128, hp: 2), RuneNode(0.398, 0.128, hp: 2), RuneNode(0.11, 0.616, type: RuneType.curse), RuneNode(0.89, 0.616, type: RuneType.curse), RuneNode(0.395, 0.446), RuneNode(0.605, 0.446), RuneNode(0.5, 0.288), RuneNode(0.679, 0.813), RuneNode(0.321, 0.813)],
        edges: [Edge(4, 13), Edge(5, 14), Edge(6, 12), Edge(7, 12), Edge(10, 12), Edge(11, 12), Edge(4, 3, directed: true), Edge(5, 3, directed: true), Edge(0, 13), Edge(0, 14), Edge(4, 11), Edge(5, 10), Edge(4, 9, directed: true), Edge(5, 8, directed: true), Edge(3, 10), Edge(3, 11), Edge(6, 7), Edge(11, 10, directed: true), Edge(1, 6), Edge(2, 7), Edge(13, 14)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 2, cut: 12, tap: 0),
        plan: Plan(cuts: [12], shells: [2, 8], taps: [0, 6]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 10, 10, 11],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.43, density: 0.0023, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.481, 0.218), RuneNode(0.782, 0.481), RuneNode(0.519, 0.782), RuneNode(0.218, 0.519), RuneNode(0.744, 0.815), RuneNode(0.185, 0.744, type: RuneType.warden), RuneNode(0.256, 0.185, type: RuneType.curse), RuneNode(0.815, 0.256), RuneNode(0.376, 0.412, hp: 2), RuneNode(0.588, 0.376, hp: 2), RuneNode(0.624, 0.588, hp: 2), RuneNode(0.412, 0.624, hp: 2), RuneNode(0.32, 0.866), RuneNode(0.134, 0.32), RuneNode(0.68, 0.134, type: RuneType.curse), RuneNode(0.866, 0.68, type: RuneType.shield)],
        edges: [Edge(15, 4, directed: true), Edge(12, 5, directed: true), Edge(13, 6, directed: true), Edge(14, 7, directed: true), Edge(0, 9), Edge(1, 10), Edge(2, 11), Edge(3, 8), Edge(8, 9), Edge(9, 10), Edge(10, 11), Edge(11, 8), Edge(0, 14), Edge(1, 15), Edge(2, 12), Edge(3, 13), Edge(0, 8), Edge(1, 9), Edge(2, 10), Edge(3, 11), Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 6, cut: 2, tap: 0),
        plan: Plan(cuts: [2], shells: [6, 14], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.77, density: 0.0017, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.136, 0.461, type: RuneType.warden), RuneNode(0.864, 0.461, type: RuneType.curse), RuneNode(0.716, 0.204), RuneNode(0.352, 0.835), RuneNode(0.648, 0.835), RuneNode(0.284, 0.204), RuneNode(0.5, 0.138, type: RuneType.curse), RuneNode(0.814, 0.681), RuneNode(0.186, 0.681, type: RuneType.curse), RuneNode(0.669, 0.402, hp: 2), RuneNode(0.331, 0.402, hp: 2), RuneNode(0.5, 0.695, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.656, 0.59), RuneNode(0.344, 0.59), RuneNode(0.5, 0.319)],
        edges: [Edge(12, 13), Edge(12, 14), Edge(12, 15), Edge(15, 6, directed: true), Edge(13, 7, directed: true), Edge(14, 8, directed: true), Edge(9, 13), Edge(10, 14), Edge(11, 14), Edge(9, 15), Edge(10, 15), Edge(11, 13), Edge(10, 0, directed: true), Edge(9, 1, directed: true), Edge(9, 2, directed: true), Edge(11, 3, directed: true), Edge(11, 4, directed: true), Edge(10, 5, directed: true), Edge(0, 5, directed: true), Edge(1, 2, directed: true), Edge(3, 4, directed: true)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 1, cut: 3, tap: 9),
        plan: Plan(cuts: [3], shells: [1, 8], taps: [9, 9]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 4, 4, 4], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.97, density: 0.0013, pattern: 'cyclic5',
      level: Level(
        nodes: [RuneNode(0.317, 0.165), RuneNode(0.762, 0.222, type: RuneType.curse), RuneNode(0.845, 0.664), RuneNode(0.451, 0.879, type: RuneType.curse), RuneNode(0.124, 0.571), RuneNode(0.681, 0.782, type: RuneType.warden), RuneNode(0.288, 0.759), RuneNode(0.188, 0.379, type: RuneType.curse), RuneNode(0.519, 0.166), RuneNode(0.824, 0.415), RuneNode(0.375, 0.339), RuneNode(0.614, 0.332), RuneNode(0.695, 0.557), RuneNode(0.506, 0.703), RuneNode(0.309, 0.569)],
        edges: [Edge(0, 10), Edge(1, 11), Edge(2, 12), Edge(3, 13), Edge(4, 14), Edge(5, 13), Edge(6, 14), Edge(7, 10), Edge(8, 11), Edge(9, 12), Edge(5, 12, directed: true), Edge(6, 13, directed: true), Edge(7, 14, directed: true), Edge(8, 10, directed: true), Edge(9, 11, directed: true)],
        taps: 2, cuts: 1, shells: 2, hint: Hint(shell: 3, cut: 1, tap: 2),
        plan: Plan(cuts: [1], shells: [3, 7], taps: [2, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2],
    ),
  ],
  7: [
    BakedStage(
      phase: Phase.learn, score: 6.64, density: 0.0571, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.388, 0.826, type: RuneType.purifier, path: [1, 4, 6, 2]), RuneNode(0.612, 0.826, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.219, 0.626, hp: 2), RuneNode(0.781, 0.626, hp: 2), RuneNode(0.369, 0.291), RuneNode(0.631, 0.291)],
        edges: [Edge(0, 1), Edge(2, 5), Edge(2, 6), Edge(0, 3, cursed: true), Edge(1, 4, cursed: true), Edge(2, 3), Edge(2, 4), Edge(3, 5), Edge(4, 6)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 0, tap: 1),
        plan: Plan(launches: [0, 0], taps: [1, 2]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.72, density: 0.1143, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.322, 0.5), RuneNode(0.678, 0.5), RuneNode(0.327, 0.855, type: RuneType.purifier, path: [0, 1, 3]), RuneNode(0.673, 0.855, hp: 2), RuneNode(0.673, 0.145, hp: 2), RuneNode(0.327, 0.145, hp: 2)],
        edges: [Edge(2, 3), Edge(4, 5), Edge(0, 2), Edge(1, 3), Edge(1, 4), Edge(0, 5), Edge(0, 1, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 0),
        plan: Plan(launches: [2, 0], taps: [0, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1], edgeOrbit: [0, 0, 1, 1, 1, 1, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.85, density: 0.0476, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.132, 0.495), RuneNode(0.868, 0.495), RuneNode(0.5, 0.387), RuneNode(0.72, 0.354, hp: 2), RuneNode(0.28, 0.354, hp: 2), RuneNode(0.734, 0.686, type: RuneType.purifier, path: [1, 3, 2]), RuneNode(0.266, 0.686)],
        edges: [Edge(0, 4), Edge(1, 3), Edge(2, 3, cursed: true), Edge(2, 4, cursed: true), Edge(0, 6), Edge(1, 5), Edge(3, 5), Edge(4, 6)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 0),
        plan: Plan(launches: [5, 2], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.08, density: 0.0929, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.233, 0.442), RuneNode(0.767, 0.442), RuneNode(0.5, 0.702, hp: 2), RuneNode(0.5, 0.147, hp: 2), RuneNode(0.5, 0.39, hp: 2), RuneNode(0.775, 0.239), RuneNode(0.225, 0.239, type: RuneType.purifier, path: [0, 4, 3, 5])],
        edges: [Edge(0, 6), Edge(1, 5), Edge(3, 4, cursed: true), Edge(0, 4), Edge(1, 4), Edge(3, 5), Edge(3, 6), Edge(2, 4)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 6, tap: 0),
        plan: Plan(launches: [6, 1], taps: [0, 1, 2]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 4, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.51, density: 0.0714, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.631, 0.15, type: RuneType.purifier, path: [1, 5, 6]), RuneNode(0.369, 0.15, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.5, 0.714, hp: 2), RuneNode(0.784, 0.35), RuneNode(0.216, 0.35), RuneNode(0.2, 0.686, hp: 2), RuneNode(0.8, 0.686, hp: 2)],
        edges: [Edge(2, 3), Edge(0, 4, cursed: true), Edge(1, 5, cursed: true), Edge(0, 1), Edge(3, 6), Edge(3, 7), Edge(4, 7), Edge(5, 6), Edge(2, 6), Edge(2, 7)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 0, tap: 1),
        plan: Plan(launches: [0, 0], taps: [1, 1, 2]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 3, 3, 4, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.84, density: 0.0536, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.68), RuneNode(0.5, 0.139, hp: 2), RuneNode(0.681, 0.296, hp: 2), RuneNode(0.319, 0.296, hp: 2), RuneNode(0.229, 0.488), RuneNode(0.771, 0.488), RuneNode(0.788, 0.688, hp: 2), RuneNode(0.212, 0.688, type: RuneType.purifier, path: [4, 3, 1])],
        edges: [Edge(4, 7), Edge(5, 6), Edge(2, 5), Edge(3, 4), Edge(1, 2, cursed: true), Edge(1, 3, cursed: true), Edge(0, 6), Edge(0, 7), Edge(0, 4), Edge(0, 5)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 7, tap: 0),
        plan: Plan(launches: [7, 2], taps: [0, 1, 1]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.12, density: 0.0899, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.5, hp: 3), RuneNode(0.296, 0.618, hp: 2), RuneNode(0.704, 0.618, hp: 2), RuneNode(0.5, 0.264, hp: 2), RuneNode(0.241, 0.351), RuneNode(0.759, 0.351, type: RuneType.purifier, path: [3, 0]), RuneNode(0.5, 0.799)],
        edges: [Edge(0, 1, cursed: true), Edge(0, 2, cursed: true), Edge(0, 3, cursed: true), Edge(1, 4), Edge(2, 5), Edge(3, 5), Edge(1, 6), Edge(2, 6), Edge(3, 4)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 0),
        plan: Plan(launches: [5, 1], taps: [0, 0, 0, 1]),
      ),
      nodeOrbit: [0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 9.19, density: 0.0167, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.61, 0.263), RuneNode(0.39, 0.263), RuneNode(0.795, 0.593), RuneNode(0.205, 0.593), RuneNode(0.5, 0.602), RuneNode(0.5, 0.879, hp: 3), RuneNode(0.844, 0.325), RuneNode(0.156, 0.325, type: RuneType.purifier, path: [3, 4, 2, 6])],
        edges: [Edge(0, 1), Edge(0, 6, cursed: true), Edge(1, 7, cursed: true), Edge(2, 6), Edge(3, 7), Edge(4, 5), Edge(2, 4), Edge(3, 4)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 7, tap: 0),
        plan: Plan(launches: [7, 3], taps: [0, 5, 5]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 2, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 7.67, density: 0.0952, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.771, 0.786, type: RuneType.curse), RuneNode(0.229, 0.786, hp: 2), RuneNode(0.614, 0.429), RuneNode(0.386, 0.429), RuneNode(0.256, 0.229, type: RuneType.purifier, path: [3, 2]), RuneNode(0.744, 0.229, hp: 2), RuneNode(0.5, 0.141, hp: 2), RuneNode(0.5, 0.601)],
        edges: [Edge(2, 7), Edge(3, 7), Edge(2, 3, cursed: true), Edge(2, 5), Edge(3, 4), Edge(4, 6), Edge(5, 6), Edge(2, 6), Edge(3, 6), Edge(0, 7), Edge(1, 7)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 4, cut: 9, tap: 1),
        plan: Plan(cuts: [9], launches: [4, 0], taps: [1, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.28, density: 0.0291, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.321, 0.152, hp: 2), RuneNode(0.679, 0.152, type: RuneType.purifier, path: [5, 9, 2, 3]), RuneNode(0.679, 0.848, hp: 2), RuneNode(0.321, 0.848, hp: 2), RuneNode(0.247, 0.5, hp: 2), RuneNode(0.753, 0.5, hp: 2), RuneNode(0.845, 0.312, type: RuneType.curse), RuneNode(0.155, 0.312), RuneNode(0.155, 0.688), RuneNode(0.845, 0.688)],
        edges: [Edge(4, 7), Edge(5, 6), Edge(5, 9), Edge(4, 8), Edge(0, 7), Edge(1, 6), Edge(2, 9), Edge(3, 8), Edge(0, 4), Edge(1, 5), Edge(2, 5), Edge(3, 4), Edge(0, 1, cursed: true), Edge(2, 3, cursed: true)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 1, cut: 1, tap: 0),
        plan: Plan(cuts: [1], launches: [1, 2], taps: [0, 0, 2]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.55, density: 0.0208, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.864, 0.347, type: RuneType.curse), RuneNode(0.136, 0.347, hp: 2), RuneNode(0.387, 0.666, hp: 2), RuneNode(0.613, 0.666, hp: 2), RuneNode(0.5, 0.368, hp: 2), RuneNode(0.14, 0.621), RuneNode(0.86, 0.621), RuneNode(0.5, 0.147, type: RuneType.purifier, path: [4, 2, 8]), RuneNode(0.5, 0.877)],
        edges: [Edge(4, 7), Edge(2, 3), Edge(2, 8, cursed: true), Edge(3, 8, cursed: true), Edge(2, 5), Edge(3, 6), Edge(0, 6), Edge(1, 5), Edge(2, 4), Edge(3, 4)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 7, cut: 6, tap: 1),
        plan: Plan(cuts: [6], launches: [7, 2], taps: [1, 1, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 5], edgeOrbit: [0, 1, 2, 2, 3, 3, 4, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.69, density: 0.0485, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.166, 0.572), RuneNode(0.834, 0.572), RuneNode(0.209, 0.36, hp: 3), RuneNode(0.791, 0.36, type: RuneType.purifier, path: [7, 2]), RuneNode(0.365, 0.813), RuneNode(0.635, 0.813, type: RuneType.curse), RuneNode(0.5, 0.268), RuneNode(0.5, 0.5), RuneNode(0.311, 0.157), RuneNode(0.689, 0.157)],
        edges: [Edge(0, 2), Edge(1, 3), Edge(6, 8), Edge(6, 9), Edge(2, 8), Edge(3, 9), Edge(6, 7), Edge(4, 5), Edge(0, 4), Edge(1, 5), Edge(2, 7, cursed: true), Edge(3, 7, cursed: true)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(launch: 3, cut: 7, tap: 0),
        plan: Plan(cuts: [7, 9], launches: [3, 0], taps: [0, 1, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 5, 5], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.76, density: 0.0081, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.76, 0.205), RuneNode(0.24, 0.205), RuneNode(0.625, 0.873, type: RuneType.curse), RuneNode(0.885, 0.422), RuneNode(0.115, 0.422), RuneNode(0.375, 0.873), RuneNode(0.5, 0.5), RuneNode(0.5, 0.704, type: RuneType.purifier, path: [6, 8]), RuneNode(0.323, 0.398, hp: 2), RuneNode(0.677, 0.398, hp: 2)],
        edges: [Edge(6, 7, cursed: true), Edge(6, 8, cursed: true), Edge(6, 9, cursed: true), Edge(0, 9), Edge(1, 8), Edge(2, 7), Edge(3, 9), Edge(4, 8), Edge(5, 7), Edge(0, 3), Edge(1, 4), Edge(2, 5)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 7, cut: 11, tap: 0),
        plan: Plan(cuts: [11], launches: [7, 0], taps: [0, 1, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.92, density: 0.0071, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.254, 0.311, type: RuneType.purifier, path: [6, 2]), RuneNode(0.786, 0.381), RuneNode(0.46, 0.807), RuneNode(0.474, 0.172, type: RuneType.curse), RuneNode(0.798, 0.641), RuneNode(0.229, 0.687), RuneNode(0.5, 0.5), RuneNode(0.107, 0.518, hp: 2), RuneNode(0.68, 0.151, hp: 2), RuneNode(0.712, 0.831, hp: 2)],
        edges: [Edge(3, 8), Edge(4, 9), Edge(5, 7), Edge(0, 7), Edge(1, 8), Edge(2, 9), Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(0, 6, cursed: true), Edge(1, 6, cursed: true), Edge(2, 6, cursed: true)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 0, cut: 0, tap: 1),
        plan: Plan(cuts: [0], launches: [0, 0], taps: [1, 7, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.33, density: 0.0095, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.352, 0.5, hp: 3), RuneNode(0.648, 0.5, hp: 3), RuneNode(0.735, 0.282), RuneNode(0.265, 0.282, type: RuneType.curse), RuneNode(0.265, 0.718), RuneNode(0.735, 0.718), RuneNode(0.5, 0.101, type: RuneType.purifier, path: [2, 1, 5]), RuneNode(0.5, 0.899)],
        edges: [Edge(0, 3), Edge(1, 2), Edge(1, 5), Edge(0, 4), Edge(0, 1, cursed: true), Edge(2, 6), Edge(3, 6), Edge(4, 7), Edge(5, 7)],
        taps: 4, cuts: 1, shells: 0, hint: Hint(launch: 6, cut: 0, tap: 0),
        plan: Plan(cuts: [0], launches: [6, 1], taps: [0, 0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.38, density: 0.0042, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.226, 0.623, type: RuneType.curse), RuneNode(0.377, 0.226, hp: 2), RuneNode(0.774, 0.377, hp: 2), RuneNode(0.623, 0.774, hp: 2), RuneNode(0.707, 0.578), RuneNode(0.422, 0.707), RuneNode(0.293, 0.422, type: RuneType.purifier, path: [0, 5, 8, 2]), RuneNode(0.578, 0.293)],
        edges: [Edge(1, 7), Edge(2, 8), Edge(3, 5), Edge(4, 6), Edge(0, 5), Edge(0, 6), Edge(0, 7), Edge(0, 8), Edge(5, 6, cursed: true), Edge(6, 7, cursed: true), Edge(7, 8, cursed: true), Edge(8, 5, cursed: true)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 7, tap: 0),
        plan: Plan(launches: [7, 1], taps: [0, 2, 3, 4]),
      ),
      nodeOrbit: [0, 1, 1, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.96, density: 0.0162, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.213, 0.541, hp: 2), RuneNode(0.787, 0.541, hp: 2), RuneNode(0.834, 0.342, type: RuneType.curse), RuneNode(0.166, 0.342), RuneNode(0.5, 0.779), RuneNode(0.5, 0.5), RuneNode(0.245, 0.78), RuneNode(0.755, 0.78, type: RuneType.purifier, path: [4, 6, 0]), RuneNode(0.358, 0.138), RuneNode(0.642, 0.138)],
        edges: [Edge(0, 3), Edge(1, 2), Edge(0, 6), Edge(1, 7), Edge(4, 6, cursed: true), Edge(4, 7, cursed: true), Edge(4, 5), Edge(2, 9), Edge(3, 8), Edge(8, 9)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(launch: 7, cut: 1, tap: 0),
        plan: Plan(cuts: [1, 7], launches: [7, 0], taps: [0, 0, 1, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 4, 5, 5], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 13.17, density: 0.0070, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.494, 0.627), RuneNode(0.393, 0.431, type: RuneType.purifier, path: [2, 4]), RuneNode(0.613, 0.442), RuneNode(0.192, 0.247), RuneNode(0.873, 0.359), RuneNode(0.435, 0.894), RuneNode(0.571, 0.109, hp: 2), RuneNode(0.803, 0.757, type: RuneType.curse), RuneNode(0.126, 0.634, hp: 2), RuneNode(0.266, 0.78), RuneNode(0.375, 0.157), RuneNode(0.86, 0.563)],
        edges: [Edge(6, 10), Edge(7, 11), Edge(8, 9), Edge(3, 10), Edge(4, 11), Edge(5, 9), Edge(0, 1, cursed: true), Edge(1, 2, cursed: true), Edge(2, 0, cursed: true), Edge(0, 5), Edge(1, 3), Edge(2, 4), Edge(0, 9), Edge(1, 10), Edge(2, 11)],
        taps: 4, cuts: 1, shells: 0, hint: Hint(launch: 1, cut: 1, tap: 0),
        plan: Plan(cuts: [1], launches: [1, 0], taps: [0, 3, 6, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.deep, score: 11.81, density: 0.0068, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.867, 0.523), RuneNode(0.133, 0.523), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.711, 0.231, type: RuneType.curse), RuneNode(0.289, 0.231), RuneNode(0.267, 0.82, hp: 2), RuneNode(0.733, 0.82, type: RuneType.curse), RuneNode(0.5, 0.699), RuneNode(0.87, 0.331), RuneNode(0.13, 0.331), RuneNode(0.5, 0.227), RuneNode(0.295, 0.439), RuneNode(0.705, 0.439, type: RuneType.purifier, path: [2, 10, 4, 9])],
        edges: [Edge(0, 12), Edge(1, 11), Edge(3, 8), Edge(4, 9), Edge(0, 8), Edge(1, 9), Edge(8, 12), Edge(9, 11), Edge(2, 7), Edge(3, 10), Edge(4, 10), Edge(2, 11), Edge(2, 12), Edge(5, 7), Edge(6, 7), Edge(2, 10, cursed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 12, cut: 14, tap: 0),
        plan: Plan(cuts: [14], launches: [12, 1], taps: [0, 5]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 7, 8],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.39, density: 0.0110, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.613, 0.408), RuneNode(0.387, 0.408), RuneNode(0.5, 0.224), RuneNode(0.885, 0.534, type: RuneType.curse), RuneNode(0.115, 0.534, type: RuneType.curse), RuneNode(0.825, 0.34, hp: 2), RuneNode(0.175, 0.34, hp: 2), RuneNode(0.76, 0.806, hp: 2), RuneNode(0.24, 0.806, type: RuneType.purifier, path: [9, 7, 12]), RuneNode(0.5, 0.859), RuneNode(0.299, 0.159), RuneNode(0.701, 0.159), RuneNode(0.618, 0.65), RuneNode(0.382, 0.65)],
        edges: [Edge(3, 5), Edge(4, 6), Edge(7, 12), Edge(8, 13), Edge(2, 10), Edge(2, 11), Edge(0, 2), Edge(1, 2), Edge(0, 5), Edge(1, 6), Edge(0, 1), Edge(12, 13), Edge(9, 12), Edge(9, 13), Edge(0, 12), Edge(1, 13), Edge(7, 9, cursed: true), Edge(8, 9, cursed: true)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(launch: 8, cut: 0, tap: 0),
        plan: Plan(cuts: [0, 1], launches: [8, 0], taps: [0, 5, 6]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 7, 7, 8, 8, 9, 9],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.63, density: 0.0089, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.29, 0.177, type: RuneType.curse), RuneNode(0.71, 0.177), RuneNode(0.5, 0.227), RuneNode(0.374, 0.767, type: RuneType.curse), RuneNode(0.626, 0.767, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.32, 0.546), RuneNode(0.68, 0.546), RuneNode(0.871, 0.612, hp: 2), RuneNode(0.129, 0.612, hp: 2), RuneNode(0.826, 0.318), RuneNode(0.174, 0.318), RuneNode(0.358, 0.365, type: RuneType.purifier, path: [2, 5, 7, 13]), RuneNode(0.642, 0.365, hp: 2)],
        edges: [Edge(0, 11), Edge(1, 10), Edge(6, 12, cursed: true), Edge(7, 13, cursed: true), Edge(5, 6), Edge(5, 7), Edge(2, 12), Edge(2, 13), Edge(6, 9), Edge(7, 8), Edge(3, 6), Edge(4, 7), Edge(2, 5), Edge(8, 10), Edge(9, 11)],
        taps: 5, cuts: 2, shells: 0, hint: Hint(launch: 12, cut: 0, tap: 1),
        plan: Plan(cuts: [0, 10], launches: [12, 2], taps: [1, 2, 4, 4, 9]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 4, 4, 5, 5, 6, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 7, 7],
    ),
  ],
};

/// 뒷면(침식): 같은 문양에 붉은 선과 정화 룬을 얹은 판. 유물 id → 판 목록.
const erodedStages = <int, List<BakedStage>>{
  1: [
    BakedStage(
      phase: Phase.learn, score: 6.81, density: 0.0444, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.261, 0.505, hp: 2), RuneNode(0.739, 0.505, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.683, 0.725, hp: 2), RuneNode(0.317, 0.725, type: RuneType.purifier, path: [0, 2]), RuneNode(0.5, 0.273)],
        edges: [Edge(0, 4), Edge(1, 3), Edge(2, 5, cursed: true), Edge(0, 2), Edge(1, 2), Edge(0, 5), Edge(1, 5), Edge(3, 4)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 4, tap: 2),
        plan: Plan(launches: [4, 1], taps: [2, 3]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.85, density: 0.0476, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.757, hp: 2), RuneNode(0.859, 0.525), RuneNode(0.141, 0.525, type: RuneType.purifier, path: [5, 4, 3]), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.5, 0.199), RuneNode(0.227, 0.216), RuneNode(0.773, 0.216)],
        edges: [Edge(0, 3), Edge(4, 5), Edge(4, 6), Edge(3, 4), Edge(1, 6), Edge(2, 5), Edge(1, 3, cursed: true), Edge(2, 3, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 0),
        plan: Plan(launches: [2, 2], taps: [0, 1]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.60, density: 0.0595, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.703, hp: 2), RuneNode(0.5, 0.178, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.836, 0.411), RuneNode(0.164, 0.411), RuneNode(0.208, 0.744, type: RuneType.purifier, path: [0, 6]), RuneNode(0.792, 0.744, hp: 2)],
        edges: [Edge(0, 2, cursed: true), Edge(0, 5), Edge(0, 6), Edge(1, 2), Edge(3, 6), Edge(4, 5), Edge(2, 3), Edge(2, 4)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 0),
        plan: Plan(launches: [5, 0], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 1, 2, 3, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.12, density: 0.0899, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.748, hp: 2), RuneNode(0.285, 0.376, hp: 2), RuneNode(0.715, 0.376, hp: 2), RuneNode(0.204, 0.671), RuneNode(0.796, 0.671, type: RuneType.purifier, path: [2, 6]), RuneNode(0.5, 0.158), RuneNode(0.5, 0.5, hp: 3)],
        edges: [Edge(0, 6, cursed: true), Edge(1, 6, cursed: true), Edge(2, 6, cursed: true), Edge(0, 3), Edge(0, 4), Edge(1, 5), Edge(1, 3), Edge(2, 4), Edge(2, 5)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 4, tap: 0),
        plan: Plan(launches: [4, 1], taps: [0, 0, 1, 2]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.13, density: 0.0889, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.234, 0.241, type: RuneType.purifier, path: [5, 2, 3, 4]), RuneNode(0.766, 0.241), RuneNode(0.345, 0.671, hp: 2), RuneNode(0.655, 0.671, hp: 2), RuneNode(0.749, 0.485, hp: 2), RuneNode(0.251, 0.485, hp: 2), RuneNode(0.5, 0.377, hp: 2)],
        edges: [Edge(2, 5), Edge(3, 4), Edge(0, 5), Edge(1, 4), Edge(4, 6), Edge(5, 6), Edge(0, 6), Edge(1, 6), Edge(2, 3, cursed: true)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 0, tap: 1),
        plan: Plan(launches: [0, 1], taps: [1, 2, 2, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.19, density: 0.0357, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.288, 0.5, hp: 2), RuneNode(0.712, 0.5, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.826, 0.317, type: RuneType.purifier, path: [6, 1, 2]), RuneNode(0.174, 0.317), RuneNode(0.174, 0.683), RuneNode(0.826, 0.683)],
        edges: [Edge(0, 2, cursed: true), Edge(1, 2, cursed: true), Edge(0, 4), Edge(1, 3), Edge(1, 6), Edge(0, 5), Edge(3, 6), Edge(4, 5)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 1),
        plan: Plan(launches: [3, 2], taps: [1, 1, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 9.32, density: 0.0317, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.785), RuneNode(0.161, 0.534), RuneNode(0.839, 0.534), RuneNode(0.387, 0.619, type: RuneType.purifier, path: [4, 2, 6]), RuneNode(0.613, 0.619), RuneNode(0.266, 0.198, hp: 2), RuneNode(0.734, 0.198, hp: 2)],
        edges: [Edge(0, 3), Edge(0, 4), Edge(3, 4), Edge(1, 3, cursed: true), Edge(2, 4, cursed: true), Edge(1, 5), Edge(2, 6)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 0], taps: [0, 1, 5, 6]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 9.44, density: 0.0317, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.772), RuneNode(0.5, 0.303, hp: 3), RuneNode(0.101, 0.49), RuneNode(0.899, 0.49), RuneNode(0.321, 0.523, hp: 3), RuneNode(0.679, 0.523, hp: 3), RuneNode(0.263, 0.82), RuneNode(0.737, 0.82, type: RuneType.purifier, path: [0, 5])],
        edges: [Edge(2, 4), Edge(3, 5), Edge(0, 6, cursed: true), Edge(0, 7, cursed: true), Edge(1, 4), Edge(1, 5), Edge(0, 4), Edge(0, 5), Edge(4, 5), Edge(2, 6), Edge(3, 7)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 7, tap: 0),
        plan: Plan(launches: [7, 0], taps: [0, 1, 1, 1]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.10, density: 0.0472, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.294, 0.487), RuneNode(0.706, 0.487), RuneNode(0.5, 0.643, hp: 2), RuneNode(0.669, 0.756, type: RuneType.purifier, path: [2, 1]), RuneNode(0.331, 0.756, hp: 2), RuneNode(0.5, 0.117, hp: 3), RuneNode(0.5, 0.36), RuneNode(0.217, 0.22, hp: 2), RuneNode(0.783, 0.22, hp: 2)],
        edges: [Edge(2, 3, cursed: true), Edge(2, 4, cursed: true), Edge(0, 6), Edge(1, 6), Edge(5, 6), Edge(0, 2), Edge(1, 2), Edge(0, 4), Edge(1, 3), Edge(0, 7), Edge(1, 8), Edge(5, 7), Edge(5, 8)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 0], taps: [0, 5, 5]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 4, 5, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 8.60, density: 0.0278, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.628, 0.746), RuneNode(0.372, 0.746, type: RuneType.purifier, path: [0, 7]), RuneNode(0.372, 0.254), RuneNode(0.628, 0.254), RuneNode(0.885, 0.5, hp: 2), RuneNode(0.115, 0.5, hp: 2), RuneNode(0.334, 0.5), RuneNode(0.666, 0.5)],
        edges: [Edge(4, 7), Edge(5, 6), Edge(0, 7), Edge(1, 6), Edge(2, 6), Edge(3, 7), Edge(0, 1), Edge(2, 3), Edge(6, 7, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 1], taps: [0, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.41, density: 0.0364, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.27, 0.799), RuneNode(0.73, 0.799, type: RuneType.purifier, path: [5, 0, 8]), RuneNode(0.125, 0.575), RuneNode(0.875, 0.575), RuneNode(0.5, 0.365, hp: 2), RuneNode(0.5, 0.605, hp: 2), RuneNode(0.699, 0.428, hp: 2), RuneNode(0.301, 0.428, hp: 2), RuneNode(0.5, 0.873)],
        edges: [Edge(4, 6), Edge(4, 7), Edge(2, 7), Edge(3, 6), Edge(4, 5), Edge(0, 8), Edge(1, 8), Edge(5, 8, cursed: true), Edge(0, 5), Edge(1, 5)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 0], taps: [0, 2, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.74, density: 0.0273, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.141, hp: 2), RuneNode(0.365, 0.845), RuneNode(0.635, 0.845), RuneNode(0.177, 0.331), RuneNode(0.823, 0.331, type: RuneType.purifier, path: [8, 5, 0]), RuneNode(0.5, 0.381, hp: 2), RuneNode(0.5, 0.616, hp: 3), RuneNode(0.313, 0.54, hp: 2), RuneNode(0.687, 0.54, hp: 2)],
        edges: [Edge(6, 7), Edge(6, 8), Edge(5, 6, cursed: true), Edge(0, 5), Edge(5, 7, cursed: true), Edge(5, 8, cursed: true), Edge(3, 7), Edge(4, 8), Edge(1, 2), Edge(1, 7), Edge(2, 8)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 4, tap: 0),
        plan: Plan(launches: [4, 1], taps: [0, 0, 1, 3]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 4, 5, 5], edgeOrbit: [0, 0, 1, 2, 3, 3, 4, 4, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.76, density: 0.0267, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.737, 0.525), RuneNode(0.263, 0.525), RuneNode(0.247, 0.767), RuneNode(0.753, 0.767), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.29, 0.217, hp: 3), RuneNode(0.71, 0.217, hp: 3), RuneNode(0.5, 0.217), RuneNode(0.5, 0.871, type: RuneType.purifier, path: [3, 0, 4, 7])],
        edges: [Edge(5, 7), Edge(6, 7), Edge(0, 4), Edge(1, 4), Edge(0, 3), Edge(1, 2), Edge(2, 8), Edge(3, 8), Edge(4, 7, cursed: true), Edge(0, 6), Edge(1, 5)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 8, tap: 0),
        plan: Plan(launches: [8, 2], taps: [0, 1, 5, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.27, density: 0.0172, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.323), RuneNode(0.805, 0.702, type: RuneType.purifier, path: [8, 2]), RuneNode(0.195, 0.702, hp: 2), RuneNode(0.174, 0.298, hp: 3), RuneNode(0.826, 0.298, hp: 3), RuneNode(0.675, 0.513, hp: 2), RuneNode(0.325, 0.513, hp: 2), RuneNode(0.5, 0.659), RuneNode(0.5, 0.891)],
        edges: [Edge(5, 7), Edge(6, 7), Edge(1, 5, cursed: true), Edge(2, 6, cursed: true), Edge(7, 8), Edge(0, 5), Edge(0, 6), Edge(3, 6), Edge(4, 5), Edge(0, 3), Edge(0, 4), Edge(1, 8), Edge(2, 8)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 1], taps: [0, 3, 3, 4]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.67, density: 0.0121, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.326, 0.409), RuneNode(0.674, 0.409), RuneNode(0.5, 0.876, hp: 3), RuneNode(0.719, 0.772, hp: 3), RuneNode(0.281, 0.772, type: RuneType.purifier, path: [2, 3]), RuneNode(0.618, 0.118), RuneNode(0.382, 0.118), RuneNode(0.138, 0.617), RuneNode(0.862, 0.617)],
        edges: [Edge(3, 8, cursed: true), Edge(4, 7, cursed: true), Edge(5, 6), Edge(2, 3, cursed: true), Edge(2, 4, cursed: true), Edge(0, 7), Edge(1, 8), Edge(0, 6), Edge(1, 5), Edge(0, 1), Edge(0, 4), Edge(1, 3)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 4, tap: 0),
        plan: Plan(launches: [4, 1], taps: [0, 2, 2, 2]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 13.65, density: 0.0030, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.108, hp: 2), RuneNode(0.5, 0.892, hp: 2), RuneNode(0.381, 0.298, hp: 3), RuneNode(0.619, 0.298, hp: 3), RuneNode(0.619, 0.702, hp: 3), RuneNode(0.381, 0.702, type: RuneType.purifier, path: [8, 6, 2]), RuneNode(0.222, 0.5), RuneNode(0.778, 0.5), RuneNode(0.171, 0.719), RuneNode(0.829, 0.719), RuneNode(0.829, 0.281), RuneNode(0.171, 0.281)],
        edges: [Edge(2, 11), Edge(3, 10), Edge(4, 9), Edge(5, 8), Edge(0, 2), Edge(0, 3), Edge(1, 4), Edge(1, 5), Edge(6, 8), Edge(7, 9), Edge(7, 10), Edge(6, 11), Edge(2, 3, cursed: true), Edge(4, 5, cursed: true), Edge(2, 6), Edge(3, 7), Edge(4, 7), Edge(5, 6)],
        taps: 5, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 1),
        plan: Plan(launches: [5, 2], taps: [1, 1, 2, 6, 7]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 4, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.41, density: 0.0231, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.31), RuneNode(0.239, 0.805, hp: 2), RuneNode(0.761, 0.805, hp: 2), RuneNode(0.36, 0.661, hp: 2), RuneNode(0.64, 0.661, hp: 2), RuneNode(0.336, 0.152, hp: 2), RuneNode(0.664, 0.152, type: RuneType.purifier, path: [0, 8, 11, 5]), RuneNode(0.663, 0.432, hp: 3), RuneNode(0.337, 0.432, hp: 3), RuneNode(0.892, 0.528, hp: 2), RuneNode(0.108, 0.528, hp: 2), RuneNode(0.174, 0.288, hp: 2), RuneNode(0.826, 0.288, hp: 2)],
        edges: [Edge(1, 3), Edge(2, 4), Edge(0, 7), Edge(0, 8), Edge(5, 11, cursed: true), Edge(6, 12, cursed: true), Edge(7, 12), Edge(8, 11), Edge(0, 5), Edge(0, 6), Edge(3, 8), Edge(4, 7), Edge(7, 9), Edge(8, 10), Edge(9, 12), Edge(10, 11), Edge(3, 4), Edge(3, 10), Edge(4, 9), Edge(1, 10), Edge(2, 9), Edge(5, 6)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(launch: 6, tap: 0),
        plan: Plan(launches: [6, 2], taps: [0, 1, 1, 2, 2, 3]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 9, 10, 10, 11],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.37, density: 0.0294, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.188, 0.68, hp: 2), RuneNode(0.812, 0.68, hp: 2), RuneNode(0.5, 0.14, hp: 2), RuneNode(0.856, 0.499, hp: 2), RuneNode(0.144, 0.499, hp: 2), RuneNode(0.323, 0.809, hp: 2), RuneNode(0.679, 0.192, hp: 2), RuneNode(0.321, 0.192, hp: 2), RuneNode(0.677, 0.809, hp: 2), RuneNode(0.403, 0.556, hp: 2), RuneNode(0.597, 0.556, hp: 2), RuneNode(0.5, 0.388, type: RuneType.purifier, path: [10, 9]), RuneNode(0.5, 0.726, hp: 2), RuneNode(0.304, 0.387, hp: 2), RuneNode(0.696, 0.387, hp: 2)],
        edges: [Edge(0, 4), Edge(1, 3), Edge(2, 6), Edge(0, 5), Edge(1, 8), Edge(2, 7), Edge(9, 10, cursed: true), Edge(11, 9, cursed: true), Edge(10, 11, cursed: true), Edge(3, 14), Edge(4, 13), Edge(5, 12), Edge(6, 14), Edge(7, 13), Edge(8, 12), Edge(9, 12), Edge(10, 12), Edge(11, 13), Edge(9, 13), Edge(10, 14), Edge(11, 14), Edge(3, 6), Edge(4, 7), Edge(5, 8)],
        taps: 8, cuts: 0, shells: 0, hint: Hint(launch: 11, tap: 0),
        plan: Plan(launches: [11, 0], taps: [0, 0, 1, 1, 3, 4, 5, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.88, density: 0.0037, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.609, 0.85, hp: 2), RuneNode(0.391, 0.85, hp: 2), RuneNode(0.15, 0.609, hp: 2), RuneNode(0.15, 0.391, hp: 2), RuneNode(0.391, 0.15, hp: 2), RuneNode(0.609, 0.15, hp: 2), RuneNode(0.85, 0.391, hp: 2), RuneNode(0.85, 0.609, hp: 2), RuneNode(0.32, 0.5, hp: 2), RuneNode(0.68, 0.5, type: RuneType.purifier, path: [11, 8]), RuneNode(0.5, 0.32, hp: 2), RuneNode(0.5, 0.68, hp: 2), RuneNode(0.211, 0.789), RuneNode(0.789, 0.789), RuneNode(0.211, 0.211), RuneNode(0.789, 0.211)],
        edges: [Edge(0, 13), Edge(1, 12), Edge(2, 12), Edge(3, 14), Edge(4, 14), Edge(5, 15), Edge(6, 15), Edge(7, 13), Edge(0, 11), Edge(1, 11), Edge(2, 8), Edge(3, 8), Edge(4, 10), Edge(5, 10), Edge(6, 9), Edge(7, 9), Edge(8, 10, cursed: true), Edge(9, 10, cursed: true), Edge(11, 9, cursed: true), Edge(8, 11, cursed: true), Edge(0, 7), Edge(1, 2), Edge(3, 4), Edge(5, 6)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(launch: 9, tap: 0),
        plan: Plan(launches: [9, 1], taps: [0, 0, 1, 1, 3, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.66, density: 0.0021, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.625, 0.325), RuneNode(0.675, 0.625), RuneNode(0.375, 0.675), RuneNode(0.325, 0.375), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.85, 0.418, hp: 2), RuneNode(0.582, 0.85, hp: 2), RuneNode(0.15, 0.582, hp: 2), RuneNode(0.418, 0.15, hp: 2), RuneNode(0.228, 0.801), RuneNode(0.199, 0.228), RuneNode(0.772, 0.199), RuneNode(0.801, 0.772), RuneNode(0.385, 0.893, hp: 3), RuneNode(0.107, 0.385, hp: 3), RuneNode(0.615, 0.107, type: RuneType.purifier, path: [8, 3, 4]), RuneNode(0.893, 0.615, hp: 3)],
        edges: [Edge(9, 13), Edge(10, 14), Edge(11, 15), Edge(12, 16), Edge(0, 11), Edge(1, 12), Edge(2, 9), Edge(3, 10), Edge(5, 16), Edge(6, 13), Edge(7, 14), Edge(8, 15), Edge(0, 4, cursed: true), Edge(1, 4, cursed: true), Edge(2, 4, cursed: true), Edge(3, 4, cursed: true), Edge(0, 15), Edge(1, 16), Edge(2, 13), Edge(3, 14), Edge(0, 5), Edge(1, 6), Edge(2, 7), Edge(3, 8)],
        taps: 6, cuts: 0, shells: 0, hint: Hint(launch: 15, tap: 0),
        plan: Plan(launches: [15, 2], taps: [0, 1, 5, 6, 7, 8]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
  ],
  2: [
    BakedStage(
      phase: Phase.learn, score: 6.59, density: 0.0833, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.843, 0.451, type: RuneType.curse), RuneNode(0.157, 0.451, type: RuneType.purifier, path: [5, 4, 3]), RuneNode(0.5, 0.18, hp: 2), RuneNode(0.5, 0.392), RuneNode(0.628, 0.683), RuneNode(0.372, 0.683)],
        edges: [Edge(2, 3), Edge(4, 5, cursed: true), Edge(0, 4), Edge(1, 5), Edge(3, 4), Edge(3, 5)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 1], taps: [0, 2]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 3], edgeOrbit: [0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.55, density: 0.0952, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.142, 0.554, type: RuneType.curse), RuneNode(0.858, 0.554, hp: 2), RuneNode(0.5, 0.678), RuneNode(0.614, 0.344), RuneNode(0.386, 0.344), RuneNode(0.323, 0.825, type: RuneType.purifier, path: [6, 2, 3, 4]), RuneNode(0.677, 0.825)],
        edges: [Edge(3, 4), Edge(2, 5, cursed: true), Edge(2, 6, cursed: true), Edge(0, 4), Edge(1, 3), Edge(2, 3), Edge(2, 4), Edge(5, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 5, cut: 3, tap: 1),
        plan: Plan(cuts: [3], launches: [5, 0], taps: [1, 1]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.69, density: 0.0357, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.777, 0.723), RuneNode(0.223, 0.723, type: RuneType.curse), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.5, 0.782, type: RuneType.purifier, path: [2, 5, 6]), RuneNode(0.276, 0.251), RuneNode(0.724, 0.251), RuneNode(0.5, 0.126)],
        edges: [Edge(4, 6), Edge(5, 6), Edge(2, 3), Edge(0, 3), Edge(1, 3), Edge(2, 4, cursed: true), Edge(2, 5, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 0], taps: [0, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 3, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.76, density: 0.0794, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.134, 0.457, hp: 2), RuneNode(0.866, 0.457, type: RuneType.curse), RuneNode(0.637, 0.307), RuneNode(0.363, 0.307), RuneNode(0.314, 0.732), RuneNode(0.686, 0.732, type: RuneType.purifier, path: [6, 3]), RuneNode(0.5, 0.5)],
        edges: [Edge(2, 6), Edge(3, 6), Edge(0, 3), Edge(1, 2), Edge(2, 3, cursed: true), Edge(4, 6), Edge(5, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 5, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [5, 1], taps: [0, 0]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.01, density: 0.0714, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.708, 0.5), RuneNode(0.292, 0.5), RuneNode(0.5, 0.703, hp: 2), RuneNode(0.343, 0.192, hp: 2), RuneNode(0.657, 0.192, type: RuneType.purifier, path: [0, 5, 3]), RuneNode(0.5, 0.321), RuneNode(0.195, 0.685, type: RuneType.curse), RuneNode(0.805, 0.685, hp: 2)],
        edges: [Edge(3, 5, cursed: true), Edge(4, 5, cursed: true), Edge(0, 7), Edge(1, 6), Edge(0, 5), Edge(1, 5), Edge(0, 2), Edge(1, 2), Edge(0, 4), Edge(1, 3), Edge(3, 4)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 4, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [4, 1], taps: [0, 7]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.02, density: 0.0571, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.882, hp: 2), RuneNode(0.5, 0.118, type: RuneType.curse), RuneNode(0.298, 0.5), RuneNode(0.702, 0.5, type: RuneType.purifier, path: [5, 4, 1]), RuneNode(0.5, 0.337, hp: 2), RuneNode(0.5, 0.663, hp: 2)],
        edges: [Edge(0, 5), Edge(1, 4), Edge(2, 4), Edge(3, 4), Edge(3, 5), Edge(2, 5), Edge(4, 5, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 1], taps: [0, 0, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.35, density: 0.0476, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.32, 0.508), RuneNode(0.68, 0.508), RuneNode(0.5, 0.293, hp: 2), RuneNode(0.701, 0.173, hp: 2), RuneNode(0.299, 0.173, type: RuneType.purifier, path: [2, 0]), RuneNode(0.788, 0.695, type: RuneType.curse), RuneNode(0.212, 0.695, hp: 2)],
        edges: [Edge(0, 6), Edge(1, 5), Edge(2, 3), Edge(2, 4), Edge(0, 2), Edge(1, 2), Edge(0, 4), Edge(1, 3), Edge(0, 1, cursed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 4, cut: 1, tap: 0),
        plan: Plan(cuts: [1], launches: [4, 1], taps: [0, 6]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.90, density: 0.0298, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.779, 0.685), RuneNode(0.221, 0.685, type: RuneType.purifier, path: [4, 0]), RuneNode(0.266, 0.457, hp: 2), RuneNode(0.734, 0.457, type: RuneType.curse), RuneNode(0.5, 0.858), RuneNode(0.5, 0.29), RuneNode(0.5, 0.5)],
        edges: [Edge(5, 6), Edge(0, 3), Edge(1, 2), Edge(0, 4), Edge(1, 4), Edge(0, 6, cursed: true), Edge(1, 6, cursed: true), Edge(4, 6)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 1], taps: [0, 2, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.31, density: 0.0167, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.602, 0.589), RuneNode(0.372, 0.544, type: RuneType.purifier, path: [0, 6]), RuneNode(0.526, 0.367), RuneNode(0.295, 0.241), RuneNode(0.826, 0.452), RuneNode(0.379, 0.807, type: RuneType.curse), RuneNode(0.793, 0.745, hp: 2), RuneNode(0.141, 0.631, type: RuneType.curse), RuneNode(0.566, 0.123, hp: 2)],
        edges: [Edge(0, 1, cursed: true), Edge(1, 2, cursed: true), Edge(2, 0, cursed: true), Edge(0, 6), Edge(1, 7), Edge(2, 8), Edge(0, 4), Edge(1, 5), Edge(2, 3)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 0], taps: [0, 6, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.36, density: 0.0143, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.625, 0.87, hp: 2), RuneNode(0.375, 0.87, type: RuneType.curse), RuneNode(0.375, 0.13, hp: 2), RuneNode(0.625, 0.13, type: RuneType.curse), RuneNode(0.346, 0.371), RuneNode(0.654, 0.371, type: RuneType.purifier, path: [4, 7, 6, 0]), RuneNode(0.654, 0.629), RuneNode(0.346, 0.629)],
        edges: [Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5), Edge(4, 7, cursed: true), Edge(5, 6, cursed: true), Edge(4, 5, cursed: true), Edge(6, 7, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 0),
        plan: Plan(launches: [5, 1], taps: [0, 0, 2]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 1, 1, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.44, density: 0.0317, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.843, 0.298, type: RuneType.curse), RuneNode(0.157, 0.298), RuneNode(0.865, 0.59, hp: 2), RuneNode(0.135, 0.59, hp: 2), RuneNode(0.5, 0.242, type: RuneType.curse), RuneNode(0.5, 0.5, type: RuneType.purifier, path: [6, 7]), RuneNode(0.381, 0.736), RuneNode(0.619, 0.736)],
        edges: [Edge(6, 7, cursed: true), Edge(4, 5), Edge(5, 6, cursed: true), Edge(5, 7, cursed: true), Edge(2, 7), Edge(3, 6), Edge(0, 2), Edge(1, 3)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 5, cut: 6, tap: 1),
        plan: Plan(cuts: [6], launches: [5, 0], taps: [1, 2, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 4], edgeOrbit: [0, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.90, density: 0.0263, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.688), RuneNode(0.5, 0.312), RuneNode(0.177, 0.733, type: RuneType.curse), RuneNode(0.823, 0.733), RuneNode(0.823, 0.267), RuneNode(0.177, 0.267, type: RuneType.curse), RuneNode(0.875, 0.5, hp: 2), RuneNode(0.125, 0.5, hp: 2), RuneNode(0.639, 0.5, type: RuneType.purifier, path: [9, 7, 5]), RuneNode(0.361, 0.5)],
        edges: [Edge(0, 8), Edge(0, 9), Edge(1, 9), Edge(1, 8), Edge(6, 8, cursed: true), Edge(7, 9, cursed: true), Edge(2, 7), Edge(3, 6), Edge(4, 6), Edge(5, 7), Edge(8, 9, cursed: true)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 8, tap: 0),
        plan: Plan(launches: [8, 1], taps: [0, 2, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.56, density: 0.0133, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.64, 0.345), RuneNode(0.36, 0.345), RuneNode(0.5, 0.876, type: RuneType.curse), RuneNode(0.787, 0.485, hp: 2), RuneNode(0.213, 0.485, hp: 2), RuneNode(0.838, 0.689, type: RuneType.curse), RuneNode(0.162, 0.689), RuneNode(0.5, 0.638, type: RuneType.purifier, path: [1, 0, 3, 5]), RuneNode(0.5, 0.137, hp: 2)],
        edges: [Edge(0, 3), Edge(1, 4), Edge(3, 5), Edge(4, 6), Edge(2, 7), Edge(0, 8), Edge(1, 8), Edge(0, 1, cursed: true), Edge(0, 7), Edge(1, 7)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 7, cut: 2, tap: 0),
        plan: Plan(cuts: [2], launches: [7, 0], taps: [0, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.97, density: 0.0104, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.164, 0.651, type: RuneType.purifier, path: [5, 3, 7, 6]), RuneNode(0.836, 0.651, hp: 2), RuneNode(0.5, 0.107, type: RuneType.curse), RuneNode(0.5, 0.368, hp: 2), RuneNode(0.788, 0.394), RuneNode(0.212, 0.394), RuneNode(0.5, 0.828, type: RuneType.curse), RuneNode(0.5, 0.612), RuneNode(0.308, 0.202), RuneNode(0.692, 0.202)],
        edges: [Edge(2, 8), Edge(2, 9), Edge(4, 9), Edge(5, 8), Edge(6, 7), Edge(3, 7), Edge(0, 5), Edge(1, 4), Edge(3, 4), Edge(3, 5), Edge(4, 7, cursed: true), Edge(5, 7, cursed: true)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(launch: 0, cut: 0, tap: 1),
        plan: Plan(cuts: [0, 1], launches: [0, 2], taps: [1, 1]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 3, 4, 5, 6, 6], edgeOrbit: [0, 0, 1, 1, 2, 3, 4, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.11, density: 0.0083, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.234, 0.692, hp: 2), RuneNode(0.308, 0.234, hp: 2), RuneNode(0.766, 0.308, type: RuneType.curse), RuneNode(0.692, 0.766, type: RuneType.curse), RuneNode(0.546, 0.268, type: RuneType.purifier, path: [7, 8]), RuneNode(0.732, 0.546), RuneNode(0.454, 0.732), RuneNode(0.268, 0.454), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5), Edge(4, 8, cursed: true), Edge(5, 8, cursed: true), Edge(6, 8, cursed: true), Edge(7, 8, cursed: true), Edge(4, 5), Edge(5, 6), Edge(6, 7), Edge(7, 4)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 4, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [4, 1], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.11, density: 0.0083, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.256, 0.479), RuneNode(0.521, 0.256, type: RuneType.purifier, path: [8, 2]), RuneNode(0.744, 0.521), RuneNode(0.479, 0.744), RuneNode(0.822, 0.317, hp: 2), RuneNode(0.683, 0.822, type: RuneType.curse), RuneNode(0.178, 0.683, hp: 2), RuneNode(0.317, 0.178, type: RuneType.curse), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5), Edge(0, 8, cursed: true), Edge(1, 8, cursed: true), Edge(2, 8, cursed: true), Edge(3, 8, cursed: true), Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(3, 0)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 1, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [1, 0], taps: [0, 4, 6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.47, density: 0.0061, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.778, 0.454), RuneNode(0.401, 0.763), RuneNode(0.321, 0.283, type: RuneType.curse), RuneNode(0.656, 0.634), RuneNode(0.306, 0.568), RuneNode(0.538, 0.298, type: RuneType.purifier, path: [4, 6]), RuneNode(0.111, 0.45, type: RuneType.curse), RuneNode(0.738, 0.188, hp: 2), RuneNode(0.651, 0.862, hp: 2)],
        edges: [Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(3, 8), Edge(4, 6), Edge(5, 7), Edge(3, 4, cursed: true), Edge(4, 5, cursed: true), Edge(5, 3, cursed: true)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 0),
        plan: Plan(launches: [5, 0], taps: [0, 7, 7, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.73, density: 0.0031, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.293, 0.5), RuneNode(0.707, 0.5), RuneNode(0.5, 0.293), RuneNode(0.5, 0.707, type: RuneType.purifier, path: [8, 2, 12]), RuneNode(0.274, 0.726), RuneNode(0.726, 0.726), RuneNode(0.274, 0.274), RuneNode(0.726, 0.274), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.887, 0.5, hp: 2), RuneNode(0.113, 0.5, type: RuneType.curse), RuneNode(0.5, 0.887, type: RuneType.curse), RuneNode(0.5, 0.113, hp: 2)],
        edges: [Edge(0, 10), Edge(1, 9), Edge(2, 12), Edge(3, 11), Edge(0, 8, cursed: true), Edge(1, 8, cursed: true), Edge(2, 8, cursed: true), Edge(3, 8, cursed: true), Edge(0, 4), Edge(1, 5), Edge(2, 6), Edge(3, 4), Edge(1, 7), Edge(0, 6), Edge(3, 5), Edge(2, 7)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 3, cut: 0, tap: 0),
        plan: Plan(cuts: [0], launches: [3, 0], taps: [0, 9, 12]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.99, density: 0.0025, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.785, 0.763, type: RuneType.curse), RuneNode(0.215, 0.763), RuneNode(0.681, 0.157), RuneNode(0.319, 0.157), RuneNode(0.638, 0.465, hp: 2), RuneNode(0.362, 0.465, hp: 2), RuneNode(0.799, 0.307, hp: 3), RuneNode(0.201, 0.307, hp: 3), RuneNode(0.5, 0.858, type: RuneType.curse), RuneNode(0.5, 0.176), RuneNode(0.103, 0.513), RuneNode(0.897, 0.513, type: RuneType.purifier, path: [6, 4, 2, 9]), RuneNode(0.5, 0.61)],
        edges: [Edge(2, 9), Edge(3, 9), Edge(2, 6), Edge(3, 7), Edge(4, 12), Edge(5, 12), Edge(4, 6), Edge(5, 7), Edge(6, 11), Edge(7, 10), Edge(8, 12), Edge(0, 11), Edge(1, 10), Edge(2, 4), Edge(3, 5), Edge(4, 9, cursed: true), Edge(5, 9, cursed: true)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 11, cut: 10, tap: 1),
        plan: Plan(cuts: [10], launches: [11, 3], taps: [1, 2, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 6, 6, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 7, 7, 8, 8],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.52, density: 0.0098, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.371, 0.486, hp: 2), RuneNode(0.629, 0.486, hp: 2), RuneNode(0.5, 0.11), RuneNode(0.145, 0.647), RuneNode(0.855, 0.647), RuneNode(0.274, 0.805, type: RuneType.curse), RuneNode(0.726, 0.805), RuneNode(0.247, 0.293, hp: 2), RuneNode(0.753, 0.293, hp: 2), RuneNode(0.5, 0.863, type: RuneType.curse), RuneNode(0.5, 0.298, type: RuneType.purifier, path: [1, 11, 9]), RuneNode(0.5, 0.657), RuneNode(0.896, 0.454, hp: 2), RuneNode(0.104, 0.454, hp: 2)],
        edges: [Edge(2, 10), Edge(3, 13), Edge(4, 12), Edge(3, 5), Edge(4, 6), Edge(9, 11), Edge(0, 11, cursed: true), Edge(1, 11, cursed: true), Edge(7, 13), Edge(8, 12), Edge(0, 10), Edge(1, 10), Edge(0, 1), Edge(0, 13), Edge(1, 12), Edge(2, 7), Edge(2, 8)],
        taps: 5, cuts: 1, shells: 0, hint: Hint(launch: 10, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [10, 1], taps: [0, 0, 2, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 7, 8, 8], edgeOrbit: [0, 1, 1, 2, 2, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.11, density: 0.0059, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.262, 0.353), RuneNode(0.738, 0.353), RuneNode(0.5, 0.248, hp: 3), RuneNode(0.5, 0.87), RuneNode(0.5, 0.5), RuneNode(0.726, 0.668), RuneNode(0.274, 0.668), RuneNode(0.292, 0.164, type: RuneType.curse), RuneNode(0.708, 0.164), RuneNode(0.855, 0.531, hp: 2), RuneNode(0.145, 0.531, type: RuneType.curse), RuneNode(0.5, 0.681, hp: 2), RuneNode(0.711, 0.851), RuneNode(0.289, 0.851, type: RuneType.purifier, path: [6, 11])],
        edges: [Edge(4, 11), Edge(5, 12), Edge(6, 13), Edge(5, 9), Edge(6, 10), Edge(3, 11), Edge(0, 7), Edge(1, 8), Edge(2, 7), Edge(2, 8), Edge(5, 11, cursed: true), Edge(6, 11, cursed: true), Edge(2, 4), Edge(0, 4), Edge(1, 4), Edge(0, 6), Edge(1, 5)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(launch: 13, cut: 4, tap: 0),
        plan: Plan(cuts: [4, 6, 8], launches: [13, 1], taps: [0, 2, 9]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8], edgeOrbit: [0, 1, 1, 2, 2, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.94, density: 0.0032, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.145, 0.58, hp: 2), RuneNode(0.855, 0.58, type: RuneType.curse), RuneNode(0.247, 0.745, hp: 2), RuneNode(0.753, 0.745, type: RuneType.purifier, path: [14, 2]), RuneNode(0.314, 0.415, hp: 2), RuneNode(0.686, 0.415, hp: 2), RuneNode(0.5, 0.872, hp: 2), RuneNode(0.329, 0.184), RuneNode(0.671, 0.184), RuneNode(0.5, 0.5), RuneNode(0.5, 0.315), RuneNode(0.12, 0.371, type: RuneType.curse), RuneNode(0.88, 0.371), RuneNode(0.5, 0.101, hp: 2), RuneNode(0.5, 0.682, hp: 2)],
        edges: [Edge(9, 14), Edge(9, 10), Edge(6, 14), Edge(7, 13), Edge(8, 13), Edge(0, 2), Edge(1, 3), Edge(4, 11), Edge(5, 12), Edge(4, 9), Edge(5, 9), Edge(4, 10), Edge(5, 10), Edge(10, 13), Edge(4, 7), Edge(5, 8), Edge(2, 14, cursed: true), Edge(3, 14, cursed: true), Edge(7, 11), Edge(8, 12), Edge(2, 6), Edge(3, 6)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(launch: 3, cut: 7, tap: 0),
        plan: Plan(cuts: [7, 18], launches: [3, 0], taps: [0, 0, 2, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5, 6, 7, 7, 8, 9], edgeOrbit: [0, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 9, 10, 10, 11, 11, 12, 12],
    ),
  ],
  3: [
    BakedStage(
      phase: Phase.learn, score: 6.51, density: 0.0417, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.691, 0.418), RuneNode(0.475, 0.706), RuneNode(0.334, 0.376, type: RuneType.purifier, path: [6, 0, 1]), RuneNode(0.391, 0.12, type: RuneType.curse), RuneNode(0.883, 0.595), RuneNode(0.226, 0.784), RuneNode(0.5, 0.5)],
        edges: [Edge(6, 0, directed: true, cursed: true), Edge(6, 1, directed: true, cursed: true), Edge(6, 2, directed: true, cursed: true), Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(2, 3, directed: true), Edge(1, 0, directed: true), Edge(2, 1, directed: true), Edge(0, 2, directed: true)],
        taps: 1, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 6),
        plan: Plan(launches: [2, 0], taps: [6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.64, density: 0.0800, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.65, 0.863, type: RuneType.purifier, path: [1, 5, 2, 3]), RuneNode(0.35, 0.863), RuneNode(0.5, 0.397), RuneNode(0.714, 0.188, type: RuneType.curse), RuneNode(0.286, 0.188), RuneNode(0.5, 0.681)],
        edges: [Edge(0, 5, directed: true, cursed: true), Edge(1, 5, directed: true, cursed: true), Edge(5, 2, directed: true), Edge(2, 3), Edge(2, 4), Edge(1, 0, directed: true)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(launch: 0, cut: 3, tap: 1),
        plan: Plan(cuts: [3], launches: [0, 0], taps: [1]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3], edgeOrbit: [0, 0, 1, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.14, density: 0.0571, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.621), RuneNode(0.616, 0.405), RuneNode(0.384, 0.405), RuneNode(0.853, 0.457, type: RuneType.purifier, path: [1, 0, 2, 4]), RuneNode(0.147, 0.457, type: RuneType.curse), RuneNode(0.694, 0.781), RuneNode(0.306, 0.781)],
        edges: [Edge(1, 2), Edge(1, 3), Edge(2, 4), Edge(0, 1), Edge(0, 2), Edge(5, 0, directed: true, cursed: true), Edge(6, 0, directed: true, cursed: true), Edge(3, 5, directed: true), Edge(4, 6, directed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 2], taps: [0, 5]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.90, density: 0.0267, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.139, 0.5, type: RuneType.purifier, path: [4, 2, 5, 3]), RuneNode(0.861, 0.5, type: RuneType.curse), RuneNode(0.5, 0.225), RuneNode(0.5, 0.775), RuneNode(0.352, 0.5), RuneNode(0.648, 0.5)],
        edges: [Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(4, 2, directed: true, cursed: true), Edge(5, 2, directed: true, cursed: true), Edge(5, 3, directed: true, cursed: true), Edge(4, 3, directed: true, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 0, tap: 4),
        plan: Plan(launches: [0, 0], taps: [4, 5]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.31, density: 0.0208, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.771), RuneNode(0.266, 0.365, type: RuneType.purifier, path: [5, 2, 6]), RuneNode(0.734, 0.365), RuneNode(0.257, 0.64), RuneNode(0.743, 0.64), RuneNode(0.5, 0.219, type: RuneType.curse), RuneNode(0.5, 0.5)],
        edges: [Edge(6, 0, directed: true, cursed: true), Edge(6, 1, directed: true, cursed: true), Edge(6, 2, directed: true, cursed: true), Edge(0, 3), Edge(0, 4), Edge(1, 5), Edge(1, 3), Edge(2, 4), Edge(2, 5)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(launch: 1, cut: 8, tap: 6),
        plan: Plan(cuts: [8], launches: [1, 2], taps: [6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 9.21, density: 0.0095, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.267, 0.476), RuneNode(0.733, 0.476), RuneNode(0.843, 0.695), RuneNode(0.157, 0.695), RuneNode(0.5, 0.73, type: RuneType.curse), RuneNode(0.5, 0.208, type: RuneType.purifier, path: [1, 6, 0, 3]), RuneNode(0.5, 0.5)],
        edges: [Edge(6, 4, directed: true), Edge(0, 6, directed: true, cursed: true), Edge(1, 6, directed: true, cursed: true), Edge(3, 0, directed: true), Edge(2, 1, directed: true), Edge(5, 6), Edge(0, 5), Edge(1, 5)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 2),
        plan: Plan(launches: [5, 1], taps: [2, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4], edgeOrbit: [0, 1, 1, 2, 2, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.31, density: 0.0167, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.285, 0.177, type: RuneType.curse), RuneNode(0.823, 0.285, type: RuneType.curse), RuneNode(0.715, 0.823), RuneNode(0.177, 0.715), RuneNode(0.581, 0.143, type: RuneType.purifier, path: [1, 5, 8, 6]), RuneNode(0.857, 0.581), RuneNode(0.419, 0.857), RuneNode(0.143, 0.419), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 7, directed: true), Edge(1, 4, directed: true), Edge(2, 5, directed: true), Edge(3, 6, directed: true), Edge(0, 4), Edge(1, 5), Edge(2, 6), Edge(3, 7), Edge(4, 8, directed: true, cursed: true), Edge(5, 8, directed: true, cursed: true), Edge(6, 8, directed: true, cursed: true), Edge(7, 8, directed: true, cursed: true)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(launch: 4, cut: 5, tap: 3),
        plan: Plan(cuts: [5], launches: [4, 2], taps: [3]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.54, density: 0.0324, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.344, 0.635), RuneNode(0.656, 0.635), RuneNode(0.361, 0.188, type: RuneType.curse), RuneNode(0.639, 0.188, hp: 2), RuneNode(0.143, 0.614), RuneNode(0.857, 0.614, type: RuneType.curse), RuneNode(0.5, 0.892, type: RuneType.purifier, path: [1, 8]), RuneNode(0.258, 0.383), RuneNode(0.742, 0.383)],
        edges: [Edge(0, 4), Edge(1, 5), Edge(2, 7), Edge(3, 8), Edge(4, 7, directed: true), Edge(5, 8, directed: true), Edge(7, 0, directed: true), Edge(8, 1, directed: true), Edge(2, 3, directed: true), Edge(0, 6, cursed: true), Edge(1, 6, cursed: true), Edge(0, 1, cursed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 6, cut: 2, tap: 0),
        plan: Plan(cuts: [2], launches: [6, 0], taps: [0, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.31, density: 0.0357, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.657, 0.582), RuneNode(0.343, 0.582), RuneNode(0.388, 0.131, type: RuneType.curse), RuneNode(0.612, 0.131), RuneNode(0.232, 0.273), RuneNode(0.768, 0.273, type: RuneType.curse), RuneNode(0.774, 0.758, type: RuneType.purifier, path: [0, 1]), RuneNode(0.226, 0.758)],
        edges: [Edge(2, 4, directed: true), Edge(3, 5, directed: true), Edge(0, 6, cursed: true), Edge(1, 7, cursed: true), Edge(2, 3, directed: true), Edge(1, 0, directed: true, cursed: true), Edge(0, 5), Edge(1, 4)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(launch: 6, cut: 1, tap: 1),
        plan: Plan(cuts: [1, 6], launches: [6, 1], taps: [1, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.85, density: 0.0104, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.381, 0.2), RuneNode(0.619, 0.2, type: RuneType.curse), RuneNode(0.82, 0.547, type: RuneType.curse), RuneNode(0.701, 0.753, type: RuneType.purifier, path: [2, 8, 6]), RuneNode(0.299, 0.753), RuneNode(0.18, 0.547), RuneNode(0.5, 0.698, hp: 2), RuneNode(0.328, 0.401, hp: 2), RuneNode(0.672, 0.401, hp: 2)],
        edges: [Edge(0, 7), Edge(1, 8), Edge(2, 8), Edge(3, 6), Edge(4, 6), Edge(5, 7), Edge(1, 0, directed: true), Edge(3, 2, directed: true), Edge(5, 4, directed: true), Edge(6, 7, directed: true, cursed: true), Edge(6, 8, directed: true, cursed: true), Edge(7, 8, directed: true, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 1], taps: [0, 5, 6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.11, density: 0.0083, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.221, 0.5, type: RuneType.purifier, path: [4, 2, 8]), RuneNode(0.779, 0.5, hp: 2), RuneNode(0.5, 0.221, hp: 2), RuneNode(0.5, 0.779, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.773, 0.773), RuneNode(0.227, 0.773, type: RuneType.curse), RuneNode(0.227, 0.227), RuneNode(0.773, 0.227, type: RuneType.curse)],
        edges: [Edge(6, 0, directed: true), Edge(5, 1, directed: true), Edge(7, 2, directed: true), Edge(6, 3, directed: true), Edge(8, 1, directed: true), Edge(7, 0, directed: true), Edge(5, 3, directed: true), Edge(8, 2, directed: true), Edge(0, 4, cursed: true), Edge(1, 4, cursed: true), Edge(2, 4, cursed: true), Edge(3, 4, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 0, tap: 1),
        plan: Plan(launches: [0, 0], taps: [1, 5, 7]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.24, density: 0.0074, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.429, 0.316, type: RuneType.purifier, path: [1, 2, 6, 5]), RuneNode(0.695, 0.53), RuneNode(0.377, 0.654), RuneNode(0.725, 0.251), RuneNode(0.604, 0.819, type: RuneType.curse), RuneNode(0.172, 0.43), RuneNode(0.13, 0.633, type: RuneType.curse), RuneNode(0.57, 0.113), RuneNode(0.8, 0.754)],
        edges: [Edge(3, 7), Edge(4, 8), Edge(5, 6), Edge(0, 7, directed: true), Edge(1, 8, directed: true), Edge(2, 6, directed: true), Edge(0, 1, cursed: true), Edge(1, 2, cursed: true), Edge(2, 0, cursed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 0, cut: 1, tap: 1),
        plan: Plan(cuts: [1], launches: [0, 1], taps: [1, 3]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.69, density: 0.0056, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.729, 0.225, type: RuneType.curse), RuneNode(0.624, 0.836), RuneNode(0.147, 0.439), RuneNode(0.435, 0.294, type: RuneType.purifier, path: [6, 4, 0]), RuneNode(0.711, 0.547), RuneNode(0.354, 0.659), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.894, 0.436, hp: 2), RuneNode(0.359, 0.874, hp: 2), RuneNode(0.247, 0.191, type: RuneType.curse)],
        edges: [Edge(3, 9), Edge(4, 7), Edge(5, 8), Edge(3, 6, directed: true, cursed: true), Edge(4, 6, directed: true, cursed: true), Edge(5, 6, directed: true, cursed: true), Edge(0, 7, directed: true), Edge(1, 8, directed: true), Edge(2, 9, directed: true), Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(2, 3, directed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 3, cut: 8, tap: 1),
        plan: Plan(cuts: [8], launches: [3, 0], taps: [1, 7]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.37, density: 0.0028, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.158, 0.5, hp: 2), RuneNode(0.842, 0.5, type: RuneType.curse), RuneNode(0.5, 0.835, type: RuneType.purifier, path: [4, 3]), RuneNode(0.5, 0.165), RuneNode(0.5, 0.5), RuneNode(0.702, 0.197), RuneNode(0.298, 0.197, type: RuneType.curse), RuneNode(0.298, 0.803), RuneNode(0.702, 0.803)],
        edges: [Edge(2, 7), Edge(2, 8), Edge(3, 5), Edge(3, 6), Edge(0, 6, directed: true), Edge(1, 5, directed: true), Edge(1, 8, directed: true), Edge(0, 7, directed: true), Edge(2, 4, cursed: true), Edge(3, 4, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 0),
        plan: Plan(launches: [2, 1], taps: [0, 0, 8]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 15.13, density: 0.0007, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.348, 0.291), RuneNode(0.652, 0.291), RuneNode(0.745, 0.58, type: RuneType.purifier, path: [1, 0]), RuneNode(0.5, 0.758), RuneNode(0.255, 0.58), RuneNode(0.268, 0.819), RuneNode(0.732, 0.819), RuneNode(0.125, 0.378, type: RuneType.curse), RuneNode(0.5, 0.106), RuneNode(0.875, 0.378, type: RuneType.curse)],
        edges: [Edge(7, 0, directed: true), Edge(9, 1, directed: true), Edge(8, 1, directed: true), Edge(6, 2, directed: true), Edge(9, 2, directed: true), Edge(5, 3, directed: true), Edge(6, 3, directed: true), Edge(7, 4, directed: true), Edge(5, 4, directed: true), Edge(8, 0, directed: true), Edge(0, 1, directed: true, cursed: true), Edge(1, 2, directed: true, cursed: true), Edge(2, 3, directed: true, cursed: true), Edge(3, 4, directed: true, cursed: true), Edge(4, 0, directed: true, cursed: true)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 5),
        plan: Plan(launches: [2, 1], taps: [5, 6, 7, 8]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.deep, score: 14.91, density: 0.0026, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.823), RuneNode(0.5, 0.5, type: RuneType.purifier, path: [5, 9, 11, 7]), RuneNode(0.152, 0.642, type: RuneType.curse), RuneNode(0.848, 0.642, hp: 2), RuneNode(0.322, 0.722, hp: 2), RuneNode(0.678, 0.722, hp: 2), RuneNode(0.272, 0.172), RuneNode(0.728, 0.172), RuneNode(0.5, 0.123, hp: 3), RuneNode(0.855, 0.421, type: RuneType.curse), RuneNode(0.145, 0.421), RuneNode(0.657, 0.345), RuneNode(0.343, 0.345)],
        edges: [Edge(6, 12), Edge(7, 11), Edge(4, 2, directed: true), Edge(5, 3, directed: true), Edge(0, 4), Edge(0, 5), Edge(9, 11, directed: true), Edge(10, 12, directed: true), Edge(1, 11, cursed: true), Edge(1, 12, cursed: true), Edge(6, 8), Edge(7, 8), Edge(8, 11), Edge(8, 12), Edge(1, 4, directed: true), Edge(1, 5, directed: true), Edge(4, 10), Edge(5, 9)],
        taps: 4, cuts: 1, shells: 0, hint: Hint(launch: 1, cut: 2, tap: 0),
        plan: Plan(cuts: [2], launches: [1, 0], taps: [0, 3, 4, 5]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.54, density: 0.0009, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.557, 0.845), RuneNode(0.155, 0.557), RuneNode(0.443, 0.155, type: RuneType.curse), RuneNode(0.845, 0.443), RuneNode(0.389, 0.619), RuneNode(0.381, 0.389), RuneNode(0.611, 0.381), RuneNode(0.619, 0.611), RuneNode(0.139, 0.367), RuneNode(0.633, 0.139), RuneNode(0.861, 0.633), RuneNode(0.367, 0.861), RuneNode(0.258, 0.174), RuneNode(0.826, 0.258, type: RuneType.curse), RuneNode(0.742, 0.826, type: RuneType.purifier, path: [10, 3, 6, 5]), RuneNode(0.174, 0.742)],
        edges: [Edge(0, 14), Edge(1, 15), Edge(2, 12), Edge(3, 13), Edge(11, 0, directed: true), Edge(8, 1, directed: true), Edge(9, 2, directed: true), Edge(10, 3, directed: true), Edge(12, 8, directed: true), Edge(13, 9, directed: true), Edge(14, 10, directed: true), Edge(15, 11, directed: true), Edge(4, 5), Edge(5, 6), Edge(6, 7), Edge(7, 4), Edge(0, 7, directed: true), Edge(1, 4, directed: true), Edge(2, 5, directed: true), Edge(3, 6, directed: true), Edge(11, 4, directed: true, cursed: true), Edge(8, 5, directed: true, cursed: true), Edge(9, 6, directed: true, cursed: true), Edge(10, 7, directed: true, cursed: true)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 14, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [14, 3], taps: [0, 9, 10]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 15.61, density: 0.0101, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.851), RuneNode(0.196, 0.324), RuneNode(0.804, 0.324, type: RuneType.curse), RuneNode(0.5, 0.359, type: RuneType.purifier, path: [4, 5]), RuneNode(0.622, 0.57, hp: 2), RuneNode(0.378, 0.57, hp: 2), RuneNode(0.825, 0.688), RuneNode(0.175, 0.688), RuneNode(0.5, 0.125), RuneNode(0.687, 0.814, type: RuneType.curse), RuneNode(0.313, 0.814), RuneNode(0.135, 0.505), RuneNode(0.322, 0.181), RuneNode(0.678, 0.181), RuneNode(0.865, 0.505)],
        edges: [Edge(6, 9), Edge(7, 10), Edge(7, 11), Edge(8, 12), Edge(8, 13), Edge(6, 14), Edge(9, 0, directed: true), Edge(10, 0, directed: true), Edge(11, 1, directed: true), Edge(12, 1, directed: true), Edge(13, 2, directed: true), Edge(14, 2, directed: true), Edge(3, 8), Edge(4, 6), Edge(5, 7), Edge(3, 4, directed: true, cursed: true), Edge(3, 5, directed: true, cursed: true), Edge(4, 5, directed: true, cursed: true)],
        taps: 4, cuts: 3, shells: 0, hint: Hint(launch: 3, cut: 0, tap: 4),
        plan: Plan(cuts: [0, 10, 11], launches: [3, 0], taps: [4, 4, 5, 8]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 16.21, density: 0.0031, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.869, 0.365), RuneNode(0.131, 0.365), RuneNode(0.635, 0.869), RuneNode(0.635, 0.131), RuneNode(0.131, 0.635), RuneNode(0.869, 0.635, type: RuneType.curse), RuneNode(0.365, 0.131), RuneNode(0.365, 0.869, type: RuneType.curse), RuneNode(0.5, 0.689), RuneNode(0.311, 0.5), RuneNode(0.5, 0.311, type: RuneType.purifier, path: [12, 11]), RuneNode(0.689, 0.5), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.316, 0.684), RuneNode(0.684, 0.684), RuneNode(0.316, 0.316), RuneNode(0.684, 0.316)],
        edges: [Edge(13, 8, directed: true), Edge(14, 8, directed: true), Edge(15, 9, directed: true), Edge(13, 9, directed: true), Edge(16, 10, directed: true), Edge(15, 10, directed: true), Edge(14, 11, directed: true), Edge(16, 11, directed: true), Edge(8, 12, cursed: true), Edge(9, 12, cursed: true), Edge(10, 12, cursed: true), Edge(11, 12, cursed: true), Edge(0, 16), Edge(1, 15), Edge(2, 14), Edge(3, 16), Edge(4, 13), Edge(5, 14), Edge(6, 15), Edge(7, 13)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(launch: 10, cut: 17, tap: 0),
        plan: Plan(cuts: [17, 19], launches: [10, 0], taps: [0, 1, 2, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
  ],
  4: [
    BakedStage(
      phase: Phase.learn, score: 6.55, density: 0.0952, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.881, 0.604, type: RuneType.shield), RuneNode(0.119, 0.604), RuneNode(0.732, 0.821), RuneNode(0.268, 0.821), RuneNode(0.5, 0.5), RuneNode(0.342, 0.37, type: RuneType.purifier, path: [6, 0, 2]), RuneNode(0.658, 0.37)],
        edges: [Edge(4, 5, cursed: true), Edge(4, 6, cursed: true), Edge(0, 2), Edge(1, 3), Edge(5, 6), Edge(0, 6), Edge(1, 5)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 0),
        plan: Plan(launches: [5, 0], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.76, density: 0.0794, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.648, 0.652, type: RuneType.shield), RuneNode(0.352, 0.652, type: RuneType.purifier, path: [6, 2]), RuneNode(0.5, 0.145), RuneNode(0.171, 0.392), RuneNode(0.829, 0.392), RuneNode(0.5, 0.845), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 6), Edge(1, 6), Edge(0, 5), Edge(1, 5), Edge(0, 4), Edge(1, 3), Edge(5, 6), Edge(2, 6, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 0], taps: [0, 3]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.10, density: 0.0595, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.643, 0.676), RuneNode(0.357, 0.676), RuneNode(0.85, 0.326), RuneNode(0.15, 0.326), RuneNode(0.5, 0.828), RuneNode(0.865, 0.629, type: RuneType.shield), RuneNode(0.135, 0.629, type: RuneType.purifier, path: [1, 4, 0])],
        edges: [Edge(0, 4), Edge(1, 4), Edge(0, 5), Edge(1, 6), Edge(0, 1, cursed: true), Edge(2, 5), Edge(3, 6)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 6, tap: 0),
        plan: Plan(launches: [6, 2], taps: [0, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.10, density: 0.0595, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.784, 0.345, type: RuneType.shield), RuneNode(0.216, 0.345, type: RuneType.purifier, path: [4, 2, 3]), RuneNode(0.381, 0.84), RuneNode(0.619, 0.84), RuneNode(0.5, 0.5), RuneNode(0.872, 0.545), RuneNode(0.128, 0.545)],
        edges: [Edge(0, 5), Edge(1, 6), Edge(2, 3), Edge(0, 4), Edge(1, 4), Edge(2, 4, cursed: true), Edge(3, 4, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 0], taps: [0, 6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.35, density: 0.0476, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.813), RuneNode(0.147, 0.377, type: RuneType.shield), RuneNode(0.853, 0.377, type: RuneType.purifier, path: [6, 0, 5, 1]), RuneNode(0.332, 0.179), RuneNode(0.668, 0.179), RuneNode(0.316, 0.67), RuneNode(0.684, 0.67)],
        edges: [Edge(0, 5), Edge(0, 6), Edge(1, 3), Edge(2, 4), Edge(1, 5), Edge(2, 6), Edge(5, 6, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 0),
        plan: Plan(launches: [2, 2], taps: [0, 4]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.81, density: 0.0357, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.323, 0.219), RuneNode(0.677, 0.219), RuneNode(0.256, 0.617), RuneNode(0.744, 0.617, type: RuneType.purifier, path: [0, 3, 6, 1]), RuneNode(0.5, 0.728), RuneNode(0.139, 0.352), RuneNode(0.861, 0.352, type: RuneType.shield)],
        edges: [Edge(1, 6), Edge(2, 7), Edge(0, 5, cursed: true), Edge(3, 5), Edge(4, 5), Edge(0, 3), Edge(0, 4), Edge(3, 6), Edge(4, 7)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 4, tap: 0),
        plan: Plan(launches: [4, 0], taps: [0, 2]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 4, 4], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.81, density: 0.0762, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.729), RuneNode(0.672, 0.416, type: RuneType.shield), RuneNode(0.328, 0.416), RuneNode(0.676, 0.825), RuneNode(0.324, 0.825), RuneNode(0.189, 0.265, type: RuneType.purifier, path: [2, 0, 3, 4]), RuneNode(0.811, 0.265)],
        edges: [Edge(0, 3), Edge(0, 4), Edge(1, 6), Edge(2, 5), Edge(3, 4, cursed: true), Edge(0, 1), Edge(0, 2)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 5, cut: 2, tap: 0),
        plan: Plan(cuts: [2], launches: [5, 2], taps: [0, 6]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.35, density: 0.0476, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.119, type: RuneType.purifier, path: [4, 2, 6]), RuneNode(0.176, 0.411, type: RuneType.shield), RuneNode(0.824, 0.411), RuneNode(0.371, 0.36), RuneNode(0.629, 0.36), RuneNode(0.271, 0.739), RuneNode(0.729, 0.739)],
        edges: [Edge(1, 3), Edge(2, 4), Edge(3, 4, cursed: true), Edge(0, 3), Edge(0, 4), Edge(1, 5), Edge(2, 6)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 0, cut: 0, tap: 2),
        plan: Plan(cuts: [0], launches: [0, 0], taps: [2, 5]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.98, density: 0.0093, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.803, 0.406, type: RuneType.curse), RuneNode(0.197, 0.406), RuneNode(0.652, 0.713, hp: 2), RuneNode(0.348, 0.713, type: RuneType.shield), RuneNode(0.387, 0.287), RuneNode(0.613, 0.287, type: RuneType.purifier, path: [6, 4]), RuneNode(0.5, 0.102), RuneNode(0.5, 0.844), RuneNode(0.5, 0.5)],
        edges: [Edge(2, 7, directed: true), Edge(3, 7, directed: true), Edge(4, 6, cursed: true), Edge(5, 6, cursed: true), Edge(0, 5), Edge(1, 4), Edge(4, 5), Edge(8, 4, directed: true, cursed: true), Edge(8, 5, directed: true, cursed: true), Edge(2, 8, directed: true), Edge(3, 8, directed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 5, tap: 2),
        plan: Plan(launches: [5, 1], taps: [2, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 5], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.98, density: 0.0198, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.62, 0.5, hp: 2), RuneNode(0.38, 0.5, hp: 2), RuneNode(0.77, 0.703, type: RuneType.shield), RuneNode(0.23, 0.703, type: RuneType.shield), RuneNode(0.23, 0.297, type: RuneType.purifier, path: [6, 0]), RuneNode(0.77, 0.297), RuneNode(0.5, 0.33, hp: 2), RuneNode(0.5, 0.67, hp: 2)],
        edges: [Edge(0, 6), Edge(1, 6), Edge(1, 7), Edge(0, 7), Edge(0, 1, directed: true, cursed: true), Edge(7, 2, directed: true), Edge(7, 3, directed: true), Edge(6, 4, directed: true), Edge(6, 5, directed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 4, tap: 0),
        plan: Plan(launches: [4, 1], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.15, density: 0.0212, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.5, 0.895, type: RuneType.shield), RuneNode(0.158, 0.302), RuneNode(0.842, 0.303, type: RuneType.curse), RuneNode(0.119, 0.544), RuneNode(0.652, 0.148, type: RuneType.purifier, path: [2, 8, 9]), RuneNode(0.729, 0.808), RuneNode(0.249, 0.763, hp: 2), RuneNode(0.398, 0.151, hp: 2), RuneNode(0.853, 0.586, hp: 2), RuneNode(0.5, 0.5)],
        edges: [Edge(5, 0, directed: true), Edge(3, 1, directed: true), Edge(4, 2, directed: true), Edge(3, 6), Edge(4, 7), Edge(5, 8), Edge(0, 6, directed: true), Edge(1, 7, directed: true), Edge(2, 8, directed: true), Edge(6, 9, cursed: true), Edge(7, 9, cursed: true), Edge(8, 9, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 4, tap: 3),
        plan: Plan(launches: [4, 2], taps: [3, 5, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.44, density: 0.0063, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.811, 0.36, type: RuneType.purifier, path: [3, 2, 4]), RuneNode(0.189, 0.36, type: RuneType.shield), RuneNode(0.378, 0.516), RuneNode(0.622, 0.516), RuneNode(0.5, 0.825), RuneNode(0.613, 0.17, type: RuneType.curse), RuneNode(0.387, 0.17), RuneNode(0.831, 0.688), RuneNode(0.169, 0.688)],
        edges: [Edge(6, 5, directed: true), Edge(2, 3, cursed: true), Edge(0, 3), Edge(1, 2), Edge(8, 2, directed: true, cursed: true), Edge(7, 3, directed: true, cursed: true), Edge(5, 0, directed: true), Edge(6, 1, directed: true), Edge(0, 7), Edge(1, 8), Edge(2, 4), Edge(3, 4), Edge(4, 7), Edge(4, 8)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(launch: 0, cut: 0, tap: 6),
        plan: Plan(cuts: [0], launches: [0, 1], taps: [6]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4], edgeOrbit: [0, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.52, density: 0.0139, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.686, 0.147, type: RuneType.shield), RuneNode(0.713, 0.838), RuneNode(0.101, 0.515), RuneNode(0.88, 0.608, type: RuneType.shield), RuneNode(0.216, 0.775), RuneNode(0.404, 0.117), RuneNode(0.654, 0.613, hp: 2), RuneNode(0.326, 0.577, hp: 2), RuneNode(0.521, 0.311, type: RuneType.purifier, path: [6, 3])],
        edges: [Edge(3, 6), Edge(4, 7), Edge(5, 8), Edge(0, 8), Edge(1, 6), Edge(2, 7), Edge(5, 0, directed: true), Edge(3, 1, directed: true), Edge(4, 2, directed: true), Edge(6, 7, cursed: true), Edge(7, 8, cursed: true), Edge(8, 6, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 8, tap: 1),
        plan: Plan(launches: [8, 0], taps: [1, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.52, density: 0.0139, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.5, 0.247), RuneNode(0.753, 0.5), RuneNode(0.5, 0.753), RuneNode(0.247, 0.5, type: RuneType.purifier, path: [4, 0]), RuneNode(0.269, 0.269), RuneNode(0.731, 0.269, type: RuneType.shield), RuneNode(0.731, 0.731, type: RuneType.shield), RuneNode(0.269, 0.731), RuneNode(0.5, 0.5)],
        edges: [Edge(0, 4), Edge(0, 5), Edge(1, 5), Edge(1, 6), Edge(2, 6), Edge(2, 7), Edge(3, 7), Edge(3, 4), Edge(0, 8, directed: true, cursed: true), Edge(1, 8, directed: true, cursed: true), Edge(2, 8, directed: true, cursed: true), Edge(3, 8, directed: true, cursed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 3, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [3, 1], taps: [0, 2]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.20, density: 0.0085, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.5, 0.113, type: RuneType.shield), RuneNode(0.868, 0.38), RuneNode(0.727, 0.813), RuneNode(0.273, 0.813, type: RuneType.shield), RuneNode(0.132, 0.38), RuneNode(0.39, 0.348, hp: 2), RuneNode(0.61, 0.348, hp: 2), RuneNode(0.679, 0.558, hp: 2), RuneNode(0.5, 0.688, type: RuneType.purifier, path: [9, 5, 6, 1]), RuneNode(0.321, 0.558, hp: 2)],
        edges: [Edge(6, 5, directed: true, cursed: true), Edge(7, 6, directed: true, cursed: true), Edge(8, 7, directed: true, cursed: true), Edge(9, 8, directed: true, cursed: true), Edge(5, 9, directed: true, cursed: true), Edge(0, 5), Edge(0, 6), Edge(1, 6), Edge(1, 7), Edge(2, 7), Edge(2, 8), Edge(3, 8), Edge(3, 9), Edge(4, 9), Edge(4, 5)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 8, tap: 0),
        plan: Plan(launches: [8, 1], taps: [0, 1, 2]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.54, density: 0.0186, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.5, 0.87), RuneNode(0.18, 0.315), RuneNode(0.82, 0.315), RuneNode(0.605, 0.44, hp: 2), RuneNode(0.395, 0.44, hp: 2), RuneNode(0.5, 0.621, type: RuneType.purifier, path: [3, 2]), RuneNode(0.123, 0.545), RuneNode(0.877, 0.545), RuneNode(0.649, 0.151, type: RuneType.shield), RuneNode(0.273, 0.804), RuneNode(0.727, 0.804, type: RuneType.shield), RuneNode(0.351, 0.151)],
        edges: [Edge(3, 4, cursed: true), Edge(5, 3, cursed: true), Edge(4, 5, cursed: true), Edge(0, 9), Edge(0, 10), Edge(1, 11), Edge(1, 6), Edge(2, 7), Edge(2, 8), Edge(0, 5), Edge(1, 4), Edge(2, 3), Edge(6, 9, directed: true), Edge(7, 10, directed: true), Edge(8, 11, directed: true)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 5, cut: 4, tap: 1),
        plan: Plan(cuts: [4], launches: [5, 0], taps: [1, 2, 3]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.34, density: 0.0068, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.742, 0.5), RuneNode(0.258, 0.5), RuneNode(0.5, 0.848, type: RuneType.purifier, path: [7, 0, 4]), RuneNode(0.5, 0.152, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.237, 0.236, type: RuneType.shield), RuneNode(0.763, 0.236, type: RuneType.shield), RuneNode(0.763, 0.764), RuneNode(0.237, 0.764)],
        edges: [Edge(0, 4, cursed: true), Edge(1, 4, cursed: true), Edge(0, 6), Edge(1, 5), Edge(1, 8), Edge(0, 7), Edge(7, 2, directed: true), Edge(8, 2, directed: true), Edge(5, 3, directed: true), Edge(6, 3, directed: true)],
        taps: 4, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 0),
        plan: Plan(launches: [2, 2], taps: [0, 1, 3, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.51, density: 0.0137, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.134, 0.332, type: RuneType.shield), RuneNode(0.866, 0.332, type: RuneType.curse), RuneNode(0.326, 0.196, hp: 2), RuneNode(0.674, 0.196, hp: 2), RuneNode(0.294, 0.57), RuneNode(0.706, 0.57), RuneNode(0.5, 0.104), RuneNode(0.221, 0.764, type: RuneType.shield), RuneNode(0.779, 0.764), RuneNode(0.5, 0.812), RuneNode(0.5, 0.5, type: RuneType.purifier, path: [5, 12, 8]), RuneNode(0.115, 0.541), RuneNode(0.885, 0.541)],
        edges: [Edge(4, 11), Edge(5, 12), Edge(2, 6), Edge(3, 6), Edge(7, 4, directed: true), Edge(8, 5, directed: true), Edge(0, 11, directed: true), Edge(1, 12, directed: true), Edge(4, 10, cursed: true), Edge(5, 10, cursed: true), Edge(0, 2, directed: true), Edge(1, 3, directed: true), Edge(7, 11), Edge(8, 12), Edge(7, 9), Edge(8, 9), Edge(4, 0, directed: true), Edge(5, 1, directed: true), Edge(9, 10, cursed: true), Edge(2, 3)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 10, cut: 12, tap: 1),
        plan: Plan(cuts: [12], launches: [10, 0], taps: [1, 3, 4]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 10],
    ),
    BakedStage(
      phase: Phase.deep, score: 12.69, density: 0.0049, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.212, 0.334, type: RuneType.shield), RuneNode(0.788, 0.334, type: RuneType.shield), RuneNode(0.5, 0.832, hp: 2), RuneNode(0.5, 0.5, type: RuneType.purifier, path: [4, 8, 2, 7]), RuneNode(0.283, 0.625), RuneNode(0.717, 0.625), RuneNode(0.5, 0.25), RuneNode(0.761, 0.807), RuneNode(0.239, 0.807, type: RuneType.curse), RuneNode(0.104, 0.572), RuneNode(0.365, 0.121), RuneNode(0.635, 0.121), RuneNode(0.896, 0.572)],
        edges: [Edge(4, 8), Edge(5, 7), Edge(6, 10), Edge(4, 9), Edge(5, 12), Edge(6, 11), Edge(3, 4, cursed: true), Edge(3, 5, cursed: true), Edge(3, 6, cursed: true), Edge(0, 9, directed: true), Edge(1, 12, directed: true), Edge(1, 11, directed: true), Edge(2, 8, directed: true), Edge(2, 7, directed: true), Edge(0, 10, directed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 2),
        plan: Plan(launches: [3, 0], taps: [2, 2, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 18.25, density: 0.0003, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.391, 0.885, type: RuneType.curse), RuneNode(0.115, 0.391, hp: 2), RuneNode(0.609, 0.115, hp: 2), RuneNode(0.885, 0.609, hp: 2), RuneNode(0.867, 0.385, hp: 2), RuneNode(0.615, 0.867, hp: 2), RuneNode(0.133, 0.615, type: RuneType.shield), RuneNode(0.385, 0.133, type: RuneType.shield), RuneNode(0.435, 0.615), RuneNode(0.385, 0.435), RuneNode(0.565, 0.385, type: RuneType.purifier, path: [11, 8, 9, 1]), RuneNode(0.615, 0.565), RuneNode(0.219, 0.796), RuneNode(0.204, 0.219), RuneNode(0.781, 0.204), RuneNode(0.796, 0.781)],
        edges: [Edge(8, 9, cursed: true), Edge(9, 10, cursed: true), Edge(10, 11, cursed: true), Edge(11, 8, cursed: true), Edge(12, 0, directed: true), Edge(13, 1, directed: true), Edge(14, 2, directed: true), Edge(15, 3, directed: true), Edge(4, 14), Edge(5, 15), Edge(6, 12), Edge(7, 13), Edge(5, 0, directed: true), Edge(6, 1, directed: true), Edge(7, 2, directed: true), Edge(4, 3, directed: true), Edge(0, 8), Edge(1, 9), Edge(2, 10), Edge(3, 11), Edge(8, 12), Edge(9, 13), Edge(10, 14), Edge(11, 15)],
        taps: 5, cuts: 0, shells: 0, hint: Hint(launch: 10, tap: 0),
        plan: Plan(launches: [10, 1], taps: [0, 2, 4, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
  ],
  5: [
    BakedStage(
      phase: Phase.learn, score: 7.58, density: 0.2000, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.837), RuneNode(0.656, 0.627), RuneNode(0.344, 0.627, type: RuneType.deflect), RuneNode(0.5, 0.101), RuneNode(0.302, 0.278), RuneNode(0.698, 0.278, type: RuneType.purifier, path: [3, 4, 2])],
        edges: [Edge(0, 1), Edge(0, 2), Edge(3, 4, cursed: true), Edge(3, 5, cursed: true), Edge(1, 2), Edge(1, 5), Edge(2, 4)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(launch: 5, cut: 1, tap: 0),
        plan: Plan(cuts: [1, 4], launches: [5, 0], taps: [0, 3]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.97, density: 0.0667, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.274, 0.193), RuneNode(0.726, 0.193), RuneNode(0.654, 0.737), RuneNode(0.346, 0.737), RuneNode(0.5, 0.5, type: RuneType.deflect), RuneNode(0.791, 0.481), RuneNode(0.209, 0.481, type: RuneType.purifier, path: [4, 3, 2])],
        edges: [Edge(2, 4), Edge(3, 4), Edge(2, 5), Edge(3, 6), Edge(4, 5), Edge(4, 6), Edge(0, 6), Edge(1, 5), Edge(2, 3, cursed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 6, cut: 1, tap: 0),
        plan: Plan(cuts: [1], launches: [6, 1], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.80, density: 0.0857, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.869), RuneNode(0.5, 0.309), RuneNode(0.743, 0.678, type: RuneType.deflect), RuneNode(0.257, 0.678), RuneNode(0.882, 0.504), RuneNode(0.118, 0.504), RuneNode(0.749, 0.33), RuneNode(0.251, 0.33, type: RuneType.purifier, path: [3, 0, 2, 4])],
        edges: [Edge(4, 6, cursed: true), Edge(5, 7, cursed: true), Edge(2, 4), Edge(3, 5), Edge(1, 6), Edge(1, 7), Edge(0, 2), Edge(0, 3), Edge(2, 6), Edge(3, 7)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(launch: 7, cut: 2, tap: 0),
        plan: Plan(cuts: [2, 6], launches: [7, 3], taps: [0, 1]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.87, density: 0.0333, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.441, 0.663), RuneNode(0.388, 0.367), RuneNode(0.671, 0.47), RuneNode(0.893, 0.43, hp: 2), RuneNode(0.364, 0.875, hp: 2), RuneNode(0.243, 0.195, hp: 2), RuneNode(0.582, 0.116, type: RuneType.purifier, path: [10, 3, 2]), RuneNode(0.792, 0.763, type: RuneType.curse), RuneNode(0.126, 0.622, type: RuneType.deflect), RuneNode(0.154, 0.385), RuneNode(0.773, 0.258), RuneNode(0.573, 0.857)],
        edges: [Edge(3, 10), Edge(4, 11), Edge(5, 9), Edge(0, 4, directed: true), Edge(1, 5, directed: true), Edge(2, 3, directed: true), Edge(0, 11), Edge(1, 9), Edge(2, 10), Edge(6, 10), Edge(7, 11), Edge(8, 9), Edge(0, 1, directed: true, cursed: true), Edge(1, 2, directed: true, cursed: true), Edge(2, 0, directed: true, cursed: true), Edge(7, 3, directed: true), Edge(8, 4, directed: true), Edge(6, 5, directed: true)],
        taps: 1, cuts: 2, shells: 0, hint: Hint(launch: 6, cut: 10, tap: 1),
        plan: Plan(cuts: [10, 11], launches: [6, 2], taps: [1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.90, density: 0.0214, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.248), RuneNode(0.5, 0.752), RuneNode(0.743, 0.5), RuneNode(0.257, 0.5, type: RuneType.purifier, path: [4, 0, 2, 6]), RuneNode(0.297, 0.295, type: RuneType.deflect), RuneNode(0.703, 0.295, type: RuneType.shield), RuneNode(0.703, 0.705, hp: 2), RuneNode(0.297, 0.705, hp: 2)],
        edges: [Edge(0, 4), Edge(0, 5), Edge(1, 6), Edge(1, 7), Edge(5, 2, directed: true), Edge(4, 3, directed: true), Edge(7, 3, directed: true), Edge(6, 2, directed: true), Edge(0, 2, cursed: true), Edge(0, 3, cursed: true), Edge(1, 3, cursed: true), Edge(1, 2, cursed: true)],
        taps: 3, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 2], taps: [0, 6, 7]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.03, density: 0.0089, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.165, 0.332), RuneNode(0.835, 0.332, type: RuneType.deflect), RuneNode(0.5, 0.5), RuneNode(0.5, 0.83, type: RuneType.purifier, path: [2, 5, 8]), RuneNode(0.5, 0.278), RuneNode(0.849, 0.582), RuneNode(0.151, 0.582), RuneNode(0.272, 0.787), RuneNode(0.728, 0.787, type: RuneType.shield)],
        edges: [Edge(2, 4, cursed: true), Edge(3, 7), Edge(3, 8), Edge(5, 8, directed: true), Edge(6, 7, directed: true), Edge(6, 0, directed: true), Edge(5, 1, directed: true), Edge(2, 3), Edge(0, 4), Edge(1, 4), Edge(5, 2, directed: true, cursed: true), Edge(6, 2, directed: true, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 5),
        plan: Plan(launches: [3, 0], taps: [5, 6]),
      ),
      nodeOrbit: [0, 0, 1, 2, 3, 4, 4, 5, 5], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.69, density: 0.0056, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.171, 0.375, type: RuneType.purifier, path: [6, 7, 1, 8]), RuneNode(0.829, 0.375), RuneNode(0.829, 0.625), RuneNode(0.171, 0.625), RuneNode(0.644, 0.784, type: RuneType.curse), RuneNode(0.356, 0.784), RuneNode(0.356, 0.216), RuneNode(0.644, 0.216), RuneNode(0.662, 0.5), RuneNode(0.338, 0.5, type: RuneType.deflect)],
        edges: [Edge(0, 9), Edge(1, 8), Edge(2, 8), Edge(3, 9), Edge(6, 0, directed: true), Edge(7, 1, directed: true), Edge(4, 2, directed: true), Edge(5, 3, directed: true), Edge(0, 3, directed: true, cursed: true), Edge(1, 2, directed: true, cursed: true), Edge(4, 5, directed: true), Edge(6, 7, directed: true), Edge(9, 8, directed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 0, tap: 5),
        plan: Plan(launches: [0, 2], taps: [5, 6]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.03, density: 0.0190, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.878), RuneNode(0.5, 0.267), RuneNode(0.702, 0.399, type: RuneType.shield), RuneNode(0.298, 0.399, type: RuneType.deflect), RuneNode(0.664, 0.606, type: RuneType.purifier, path: [5, 6, 0, 7]), RuneNode(0.336, 0.606, hp: 2), RuneNode(0.239, 0.788), RuneNode(0.761, 0.788)],
        edges: [Edge(4, 7, directed: true), Edge(5, 6, directed: true), Edge(2, 4), Edge(3, 5), Edge(2, 1, directed: true), Edge(3, 1, directed: true), Edge(0, 6), Edge(0, 7), Edge(0, 4, cursed: true), Edge(0, 5, cursed: true), Edge(4, 5)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 4, cut: 3, tap: 0),
        plan: Plan(cuts: [3], launches: [4, 0], taps: [0, 1, 5]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 16.44, density: 0.0011, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.674, 0.601, type: RuneType.deflect), RuneNode(0.326, 0.601, hp: 2), RuneNode(0.5, 0.299, hp: 2), RuneNode(0.856, 0.56, type: RuneType.purifier, path: [9, 6, 2]), RuneNode(0.144, 0.56), RuneNode(0.27, 0.778), RuneNode(0.626, 0.162), RuneNode(0.374, 0.162), RuneNode(0.73, 0.778), RuneNode(0.83, 0.309, type: RuneType.deflect), RuneNode(0.17, 0.309, type: RuneType.shield), RuneNode(0.5, 0.881), RuneNode(0.5, 0.5, hp: 2)],
        edges: [Edge(0, 3), Edge(1, 4), Edge(1, 5), Edge(2, 6), Edge(2, 7), Edge(0, 8), Edge(0, 12), Edge(1, 12), Edge(2, 12), Edge(8, 3, directed: true, cursed: true), Edge(5, 4, directed: true, cursed: true), Edge(7, 6, directed: true, cursed: true), Edge(3, 9), Edge(4, 10), Edge(5, 11), Edge(6, 9), Edge(7, 10), Edge(8, 11)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(launch: 3, cut: 5, tap: 1),
        plan: Plan(cuts: [5, 13], launches: [3, 1], taps: [1, 4, 7]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2, 3], edgeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 18.68, density: 0.0006, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.5, 0.314, hp: 2), RuneNode(0.686, 0.5, type: RuneType.purifier, path: [0, 3, 15, 12]), RuneNode(0.5, 0.686, hp: 2), RuneNode(0.314, 0.5, hp: 2), RuneNode(0.242, 0.758, type: RuneType.shield), RuneNode(0.758, 0.758), RuneNode(0.242, 0.242, type: RuneType.deflect), RuneNode(0.758, 0.242), RuneNode(0.131, 0.6), RuneNode(0.869, 0.6), RuneNode(0.4, 0.131), RuneNode(0.4, 0.869), RuneNode(0.869, 0.4, type: RuneType.deflect), RuneNode(0.131, 0.4), RuneNode(0.6, 0.869), RuneNode(0.6, 0.131)],
        edges: [Edge(0, 1, directed: true, cursed: true), Edge(0, 2, directed: true, cursed: true), Edge(0, 3, directed: true, cursed: true), Edge(0, 4, directed: true, cursed: true), Edge(5, 9), Edge(6, 10), Edge(7, 11), Edge(5, 12), Edge(8, 13), Edge(7, 14), Edge(6, 15), Edge(8, 16), Edge(9, 14), Edge(10, 13), Edge(11, 16), Edge(12, 15), Edge(1, 11), Edge(1, 16), Edge(2, 13), Edge(2, 10), Edge(3, 15), Edge(3, 12), Edge(4, 9), Edge(4, 14)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(launch: 2, cut: 4, tap: 0),
        plan: Plan(cuts: [4, 8], launches: [2, 0], taps: [0, 1, 3, 4]),
      ),
      nodeOrbit: [0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.deep, score: 18.83, density: 0.0011, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.606, 0.633, hp: 2), RuneNode(0.367, 0.606, hp: 2), RuneNode(0.394, 0.367, type: RuneType.purifier, path: [1, 0, 8]), RuneNode(0.633, 0.394, hp: 2), RuneNode(0.185, 0.354), RuneNode(0.646, 0.185), RuneNode(0.815, 0.646, type: RuneType.shield), RuneNode(0.354, 0.815), RuneNode(0.723, 0.817), RuneNode(0.183, 0.723), RuneNode(0.277, 0.183, type: RuneType.deflect), RuneNode(0.817, 0.277), RuneNode(0.54, 0.808), RuneNode(0.192, 0.54, type: RuneType.deflect), RuneNode(0.46, 0.192), RuneNode(0.808, 0.46)],
        edges: [Edge(8, 12), Edge(9, 13), Edge(10, 14), Edge(11, 15), Edge(4, 13), Edge(5, 14), Edge(6, 15), Edge(7, 12), Edge(0, 12), Edge(1, 13), Edge(2, 14), Edge(3, 15), Edge(4, 10), Edge(5, 11), Edge(6, 8), Edge(7, 9), Edge(8, 0, directed: true), Edge(9, 1, directed: true), Edge(10, 2, directed: true), Edge(11, 3, directed: true), Edge(0, 1, cursed: true), Edge(1, 2, cursed: true), Edge(2, 3, cursed: true), Edge(3, 0, cursed: true)],
        taps: 4, cuts: 3, shells: 0, hint: Hint(launch: 2, cut: 1, tap: 0),
        plan: Plan(cuts: [1, 2, 6], launches: [2, 1], taps: [0, 1, 4, 5]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 20.31, density: 0.0001, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.321, 0.36), RuneNode(0.679, 0.36, type: RuneType.deflect), RuneNode(0.635, 0.827, type: RuneType.deflect), RuneNode(0.365, 0.827), RuneNode(0.5, 0.649, hp: 2), RuneNode(0.804, 0.743), RuneNode(0.196, 0.743), RuneNode(0.614, 0.122), RuneNode(0.386, 0.122, type: RuneType.curse), RuneNode(0.873, 0.495, type: RuneType.purifier, path: [5, 4, 3, 2]), RuneNode(0.127, 0.495), RuneNode(0.5, 0.317, hp: 2), RuneNode(0.842, 0.283), RuneNode(0.158, 0.283)],
        edges: [Edge(0, 13, directed: true), Edge(1, 12, directed: true), Edge(0, 11), Edge(1, 11), Edge(2, 5), Edge(3, 6), Edge(9, 12), Edge(10, 13), Edge(2, 4), Edge(3, 4), Edge(7, 11), Edge(8, 11), Edge(0, 10), Edge(1, 9), Edge(8, 0, directed: true), Edge(7, 1, directed: true), Edge(5, 9), Edge(6, 10), Edge(2, 3), Edge(4, 5, cursed: true), Edge(4, 6, cursed: true)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(launch: 9, cut: 1, tap: 0),
        plan: Plan(cuts: [1, 4, 11], launches: [9, 1], taps: [0, 11, 12]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 10, 10],
    ),
    BakedStage(
      phase: Phase.deep, score: 21.43, density: 0.0001, pattern: 'dihedral5',
      level: Level(
        nodes: [RuneNode(0.5, 0.798, hp: 2), RuneNode(0.217, 0.592, hp: 2), RuneNode(0.325, 0.259, hp: 2), RuneNode(0.675, 0.259, type: RuneType.purifier, path: [8, 2, 13, 10]), RuneNode(0.783, 0.592, hp: 2), RuneNode(0.87, 0.38, type: RuneType.deflect), RuneNode(0.13, 0.38, type: RuneType.deflect), RuneNode(0.729, 0.815, type: RuneType.curse), RuneNode(0.5, 0.111, hp: 2), RuneNode(0.271, 0.815, hp: 2), RuneNode(0.667, 0.446), RuneNode(0.333, 0.446), RuneNode(0.603, 0.642), RuneNode(0.5, 0.324), RuneNode(0.397, 0.642)],
        edges: [Edge(0, 12), Edge(0, 14), Edge(1, 14), Edge(1, 11), Edge(2, 11), Edge(2, 13), Edge(3, 13), Edge(3, 10), Edge(4, 10), Edge(4, 12), Edge(12, 10, directed: true, cursed: true), Edge(14, 11, directed: true, cursed: true), Edge(14, 12, directed: true, cursed: true), Edge(11, 13, directed: true, cursed: true), Edge(13, 10, directed: true, cursed: true), Edge(0, 7), Edge(0, 9), Edge(1, 9), Edge(1, 6), Edge(2, 6), Edge(2, 8), Edge(3, 8), Edge(3, 5), Edge(4, 5), Edge(4, 7)],
        taps: 4, cuts: 3, shells: 0, hint: Hint(launch: 3, cut: 15, tap: 0),
        plan: Plan(cuts: [15, 18, 24], launches: [3, 2], taps: [0, 4, 8, 11]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2],
    ),
  ],
  6: [
    BakedStage(
      phase: Phase.learn, score: 6.03, density: 0.1667, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.5, 0.148, type: RuneType.warden), RuneNode(0.5, 0.852, type: RuneType.curse), RuneNode(0.167, 0.343), RuneNode(0.833, 0.343), RuneNode(0.833, 0.657, type: RuneType.purifier, path: [3, 7, 2, 5]), RuneNode(0.167, 0.657), RuneNode(0.5, 0.628), RuneNode(0.5, 0.372)],
        edges: [Edge(0, 7), Edge(1, 6), Edge(6, 7, cursed: true), Edge(2, 5), Edge(3, 4), Edge(2, 7), Edge(3, 7), Edge(4, 6), Edge(5, 6)],
        taps: 1, cuts: 1, shells: 0, hint: Hint(launch: 4, cut: 1, tap: 2),
        plan: Plan(cuts: [1], launches: [4, 1], taps: [2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 1, 2, 2, 3, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 6.99, density: 0.1905, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.685, 0.408, type: RuneType.purifier, path: [5, 6]), RuneNode(0.315, 0.408, type: RuneType.warden), RuneNode(0.5, 0.817), RuneNode(0.853, 0.612), RuneNode(0.147, 0.612, type: RuneType.curse), RuneNode(0.662, 0.142), RuneNode(0.338, 0.142), RuneNode(0.62, 0.638), RuneNode(0.38, 0.638)],
        edges: [Edge(2, 7), Edge(2, 8), Edge(3, 7), Edge(4, 8), Edge(0, 7), Edge(1, 8), Edge(7, 8), Edge(0, 5), Edge(1, 6), Edge(5, 6, cursed: true)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 0, cut: 3, tap: 2),
        plan: Plan(cuts: [3], launches: [0, 0], taps: [2, 5]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3, 4, 4], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 4, 4, 5],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.22, density: 0.0533, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.835, 0.572), RuneNode(0.165, 0.572, type: RuneType.purifier, path: [2, 4, 0, 5]), RuneNode(0.5, 0.628), RuneNode(0.285, 0.818, type: RuneType.warden), RuneNode(0.715, 0.818), RuneNode(0.791, 0.264, type: RuneType.curse), RuneNode(0.209, 0.264)],
        edges: [Edge(0, 4), Edge(1, 3), Edge(2, 3), Edge(2, 4), Edge(0, 5), Edge(1, 6), Edge(0, 2, cursed: true), Edge(1, 2, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 1, tap: 0),
        plan: Plan(launches: [1, 2], taps: [0, 6]),
      ),
      nodeOrbit: [0, 0, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.30, density: 0.0500, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.381), RuneNode(0.863, 0.578), RuneNode(0.137, 0.578, type: RuneType.curse), RuneNode(0.5, 0.641, type: RuneType.purifier, path: [0, 5, 6]), RuneNode(0.5, 0.872, type: RuneType.warden), RuneNode(0.326, 0.188), RuneNode(0.674, 0.188)],
        edges: [Edge(3, 4), Edge(0, 5, cursed: true), Edge(0, 6, cursed: true), Edge(0, 3), Edge(5, 6), Edge(1, 3), Edge(2, 3)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 0),
        plan: Plan(launches: [3, 0], taps: [0, 1]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 4, 4], edgeOrbit: [0, 1, 1, 2, 3, 4, 4],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.34, density: 0.0595, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.397, 0.441), RuneNode(0.603, 0.441), RuneNode(0.5, 0.619, type: RuneType.purifier, path: [1, 7]), RuneNode(0.729, 0.804, type: RuneType.curse), RuneNode(0.271, 0.804), RuneNode(0.122, 0.546), RuneNode(0.351, 0.149), RuneNode(0.649, 0.149), RuneNode(0.878, 0.546, type: RuneType.warden)],
        edges: [Edge(0, 1, cursed: true), Edge(1, 2, cursed: true), Edge(2, 0, cursed: true), Edge(0, 5), Edge(1, 8), Edge(1, 7), Edge(2, 4), Edge(2, 3), Edge(0, 6)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 0),
        plan: Plan(launches: [2, 0], taps: [0, 4]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.34, density: 0.0595, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.892, 0.481, type: RuneType.curse), RuneNode(0.32, 0.849), RuneNode(0.288, 0.17), RuneNode(0.664, 0.515, type: RuneType.purifier, path: [5, 2]), RuneNode(0.405, 0.635), RuneNode(0.431, 0.35), RuneNode(0.72, 0.296), RuneNode(0.566, 0.792), RuneNode(0.214, 0.411, type: RuneType.warden)],
        edges: [Edge(3, 6), Edge(4, 7), Edge(5, 8), Edge(0, 3), Edge(1, 4), Edge(2, 5), Edge(3, 4, cursed: true), Edge(4, 5, cursed: true), Edge(5, 3, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 3, tap: 1),
        plan: Plan(launches: [3, 0], taps: [1, 6]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 7.72, density: 0.0429, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.5, 0.5), RuneNode(0.516, 0.3), RuneNode(0.7, 0.516, type: RuneType.purifier, path: [1, 0, 3, 4]), RuneNode(0.484, 0.7), RuneNode(0.3, 0.484), RuneNode(0.196, 0.747, type: RuneType.curse), RuneNode(0.253, 0.196), RuneNode(0.804, 0.253), RuneNode(0.747, 0.804, type: RuneType.warden)],
        edges: [Edge(0, 1), Edge(0, 2), Edge(0, 3), Edge(0, 4), Edge(1, 6), Edge(2, 7), Edge(3, 8), Edge(4, 5), Edge(1, 2, cursed: true), Edge(2, 3, cursed: true), Edge(3, 4, cursed: true), Edge(4, 1, cursed: true)],
        taps: 2, cuts: 0, shells: 0, hint: Hint(launch: 2, tap: 0),
        plan: Plan(launches: [2, 3], taps: [0, 7]),
      ),
      nodeOrbit: [0, 1, 1, 1, 1, 2, 2, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.learn, score: 8.47, density: 0.0476, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.5, 0.892), RuneNode(0.108, 0.5), RuneNode(0.5, 0.108, type: RuneType.warden), RuneNode(0.892, 0.5, type: RuneType.curse), RuneNode(0.345, 0.5), RuneNode(0.655, 0.5), RuneNode(0.5, 0.345), RuneNode(0.5, 0.655, type: RuneType.purifier, path: [5, 6, 4])],
        edges: [Edge(4, 6, cursed: true), Edge(5, 6, cursed: true), Edge(7, 5, cursed: true), Edge(4, 7, cursed: true), Edge(0, 7), Edge(1, 4), Edge(2, 6), Edge(3, 5)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 7, cut: 7, tap: 0),
        plan: Plan(cuts: [7], launches: [7, 1], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 9.17, density: 0.0446, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.179, 0.653, type: RuneType.curse), RuneNode(0.821, 0.653, type: RuneType.warden), RuneNode(0.165, 0.396), RuneNode(0.835, 0.396), RuneNode(0.5, 0.136, type: RuneType.shield), RuneNode(0.5, 0.356, hp: 2), RuneNode(0.5, 0.612), RuneNode(0.63, 0.785), RuneNode(0.37, 0.785, type: RuneType.purifier, path: [0, 2, 5])],
        edges: [Edge(6, 7), Edge(6, 8), Edge(4, 5), Edge(0, 8), Edge(1, 7), Edge(5, 6, cursed: true), Edge(0, 2), Edge(1, 3), Edge(7, 8), Edge(2, 5), Edge(3, 5)],
        taps: 2, cuts: 1, shells: 0, hint: Hint(launch: 8, cut: 6, tap: 2),
        plan: Plan(cuts: [6], launches: [8, 2], taps: [2, 3]),
      ),
      nodeOrbit: [0, 0, 1, 1, 2, 3, 4, 5, 5], edgeOrbit: [0, 0, 1, 2, 2, 3, 4, 4, 5, 6, 6],
    ),
    BakedStage(
      phase: Phase.mix, score: 10.92, density: 0.0259, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.341, 0.689), RuneNode(0.416, 0.267), RuneNode(0.743, 0.543), RuneNode(0.195, 0.385, type: RuneType.curse), RuneNode(0.752, 0.294), RuneNode(0.553, 0.821), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.607, 0.141, type: RuneType.shield), RuneNode(0.757, 0.772, type: RuneType.warden), RuneNode(0.136, 0.586, type: RuneType.purifier, path: [0, 6, 2, 4])],
        edges: [Edge(3, 9), Edge(4, 7), Edge(5, 8), Edge(0, 9), Edge(1, 7), Edge(2, 8), Edge(0, 6, cursed: true), Edge(1, 6, cursed: true), Edge(2, 6, cursed: true), Edge(0, 5), Edge(1, 3), Edge(2, 4)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(launch: 9, cut: 1, tap: 0),
        plan: Plan(cuts: [1, 10], launches: [9, 1], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.33, density: 0.0181, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.339, 0.5, hp: 2), RuneNode(0.661, 0.5, hp: 2), RuneNode(0.823, 0.676), RuneNode(0.177, 0.676, type: RuneType.curse), RuneNode(0.177, 0.324, type: RuneType.warden), RuneNode(0.823, 0.324), RuneNode(0.5, 0.854, type: RuneType.curse), RuneNode(0.5, 0.146), RuneNode(0.5, 0.646, type: RuneType.purifier, path: [1, 9]), RuneNode(0.5, 0.354)],
        edges: [Edge(6, 8), Edge(7, 9), Edge(0, 8, cursed: true), Edge(1, 8, cursed: true), Edge(1, 9, cursed: true), Edge(0, 9, cursed: true), Edge(0, 3), Edge(1, 2), Edge(1, 5), Edge(0, 4)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 8, cut: 6, tap: 0),
        plan: Plan(cuts: [6], launches: [8, 1], taps: [0, 0, 1]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 3, 3], edgeOrbit: [0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.36, density: 0.0159, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.326, 0.16, type: RuneType.warden), RuneNode(0.84, 0.326), RuneNode(0.674, 0.84, type: RuneType.curse), RuneNode(0.16, 0.674, type: RuneType.curse), RuneNode(0.403, 0.714, hp: 2), RuneNode(0.286, 0.403, hp: 2), RuneNode(0.597, 0.286, type: RuneType.purifier, path: [5, 4]), RuneNode(0.714, 0.597, hp: 2), RuneNode(0.5, 0.5)],
        edges: [Edge(4, 8), Edge(5, 8), Edge(6, 8), Edge(7, 8), Edge(0, 5), Edge(1, 6), Edge(2, 7), Edge(3, 4), Edge(4, 5, cursed: true), Edge(5, 6, cursed: true), Edge(6, 7, cursed: true), Edge(7, 4, cursed: true)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 6, cut: 6, tap: 1),
        plan: Plan(cuts: [6], launches: [6, 1], taps: [1, 3, 4]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.64, density: 0.0298, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.744), RuneNode(0.753, 0.541, type: RuneType.warden), RuneNode(0.247, 0.541), RuneNode(0.728, 0.281, type: RuneType.curse), RuneNode(0.272, 0.281, type: RuneType.curse), RuneNode(0.5, 0.298), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.257, 0.757, type: RuneType.purifier, path: [2, 6, 0]), RuneNode(0.743, 0.757, hp: 2)],
        edges: [Edge(5, 6, cursed: true), Edge(1, 8), Edge(2, 7), Edge(3, 5), Edge(4, 5), Edge(0, 7), Edge(0, 8), Edge(0, 6), Edge(1, 6), Edge(2, 6)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(launch: 7, cut: 3, tap: 0),
        plan: Plan(cuts: [3, 4], launches: [7, 1], taps: [0, 2, 8]),
      ),
      nodeOrbit: [0, 1, 1, 2, 2, 3, 4, 5, 5], edgeOrbit: [0, 1, 1, 2, 2, 3, 3, 4, 5, 5],
    ),
    BakedStage(
      phase: Phase.mix, score: 11.80, density: 0.0120, pattern: 'cyclic3',
      level: Level(
        nodes: [RuneNode(0.193, 0.731), RuneNode(0.453, 0.118, type: RuneType.purifier, path: [5, 6, 3, 2]), RuneNode(0.854, 0.651), RuneNode(0.538, 0.751, hp: 2), RuneNode(0.263, 0.408, hp: 2), RuneNode(0.698, 0.341, hp: 2), RuneNode(0.5, 0.5), RuneNode(0.242, 0.195, type: RuneType.shield), RuneNode(0.893, 0.429, type: RuneType.curse), RuneNode(0.365, 0.876, type: RuneType.warden)],
        edges: [Edge(3, 9), Edge(4, 7), Edge(5, 8), Edge(0, 9), Edge(1, 7), Edge(2, 8), Edge(3, 6, cursed: true), Edge(4, 6, cursed: true), Edge(5, 6, cursed: true), Edge(0, 4), Edge(1, 5), Edge(2, 3), Edge(0, 3), Edge(1, 4), Edge(2, 5)],
        taps: 2, cuts: 2, shells: 0, hint: Hint(launch: 1, cut: 2, tap: 0),
        plan: Plan(cuts: [2, 5], launches: [1, 1], taps: [0, 2]),
      ),
      nodeOrbit: [0, 0, 0, 1, 1, 1, 2, 3, 3, 3], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4],
    ),
    BakedStage(
      phase: Phase.mix, score: 12.16, density: 0.0071, pattern: 'dihedral2',
      level: Level(
        nodes: [RuneNode(0.201, 0.5, hp: 2), RuneNode(0.799, 0.5, type: RuneType.warden), RuneNode(0.628, 0.277), RuneNode(0.372, 0.277, type: RuneType.purifier, path: [0, 4, 5, 6]), RuneNode(0.372, 0.723), RuneNode(0.628, 0.723), RuneNode(0.5, 0.885, type: RuneType.shield), RuneNode(0.5, 0.115, type: RuneType.curse)],
        edges: [Edge(2, 7), Edge(3, 7), Edge(4, 6), Edge(5, 6), Edge(2, 3, cursed: true), Edge(4, 5, cursed: true), Edge(0, 3), Edge(1, 2), Edge(1, 5), Edge(0, 4)],
        taps: 3, cuts: 1, shells: 0, hint: Hint(launch: 3, cut: 0, tap: 0),
        plan: Plan(cuts: [0], launches: [3, 1], taps: [0, 0, 2]),
      ),
      nodeOrbit: [0, 0, 1, 1, 1, 1, 2, 2], edgeOrbit: [0, 0, 0, 0, 1, 1, 2, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.mix, score: 13.44, density: 0.0149, pattern: 'dihedral4',
      level: Level(
        nodes: [RuneNode(0.854, 0.5), RuneNode(0.146, 0.5), RuneNode(0.5, 0.854, type: RuneType.purifier, path: [8, 0, 4]), RuneNode(0.5, 0.146), RuneNode(0.773, 0.227, type: RuneType.curse), RuneNode(0.227, 0.227, type: RuneType.shield), RuneNode(0.773, 0.773, type: RuneType.warden), RuneNode(0.227, 0.773, hp: 2), RuneNode(0.5, 0.5, hp: 2)],
        edges: [Edge(0, 4), Edge(1, 5), Edge(2, 6), Edge(3, 4), Edge(1, 7), Edge(0, 6), Edge(3, 5), Edge(2, 7), Edge(0, 8, cursed: true), Edge(1, 8, cursed: true), Edge(2, 8, cursed: true), Edge(3, 8, cursed: true)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(launch: 2, cut: 0, tap: 0),
        plan: Plan(cuts: [0, 1, 3], launches: [2, 0], taps: [0, 1, 7]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2], edgeOrbit: [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1],
    ),
    BakedStage(
      phase: Phase.mix, score: 14.76, density: 0.0020, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.828, 0.45), RuneNode(0.172, 0.45), RuneNode(0.379, 0.809, type: RuneType.shield), RuneNode(0.707, 0.241, type: RuneType.curse), RuneNode(0.293, 0.241, type: RuneType.warden), RuneNode(0.621, 0.809), RuneNode(0.396, 0.44, type: RuneType.purifier, path: [8, 5, 2]), RuneNode(0.604, 0.44, hp: 2), RuneNode(0.5, 0.62, hp: 2)],
        edges: [Edge(6, 7, cursed: true), Edge(7, 8, cursed: true), Edge(8, 6, cursed: true), Edge(0, 7), Edge(1, 6), Edge(2, 8), Edge(3, 7), Edge(4, 6), Edge(5, 8), Edge(0, 3), Edge(1, 4), Edge(2, 5)],
        taps: 3, cuts: 2, shells: 0, hint: Hint(launch: 6, cut: 6, tap: 0),
        plan: Plan(cuts: [6, 9], launches: [6, 0], taps: [0, 1, 2]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1], edgeOrbit: [0, 0, 0, 1, 1, 1, 1, 1, 1, 2, 2, 2],
    ),
    BakedStage(
      phase: Phase.deep, score: 13.82, density: 0.0143, pattern: 'cyclic4',
      level: Level(
        nodes: [RuneNode(0.481, 0.218), RuneNode(0.782, 0.481), RuneNode(0.519, 0.782), RuneNode(0.218, 0.519), RuneNode(0.744, 0.815), RuneNode(0.185, 0.744, type: RuneType.warden), RuneNode(0.256, 0.185, type: RuneType.curse), RuneNode(0.815, 0.256), RuneNode(0.376, 0.412, hp: 2), RuneNode(0.588, 0.376, hp: 2), RuneNode(0.624, 0.588, type: RuneType.purifier, path: [9, 0, 8]), RuneNode(0.412, 0.624, hp: 2), RuneNode(0.32, 0.866), RuneNode(0.134, 0.32), RuneNode(0.68, 0.134, type: RuneType.curse), RuneNode(0.866, 0.68, type: RuneType.shield)],
        edges: [Edge(15, 4, directed: true), Edge(12, 5, directed: true), Edge(13, 6, directed: true), Edge(14, 7, directed: true), Edge(0, 9), Edge(1, 10), Edge(2, 11), Edge(3, 8), Edge(8, 9, cursed: true), Edge(9, 10, cursed: true), Edge(10, 11, cursed: true), Edge(11, 8, cursed: true), Edge(0, 14), Edge(1, 15), Edge(2, 12), Edge(3, 13), Edge(0, 8), Edge(1, 9), Edge(2, 10), Edge(3, 11), Edge(0, 6), Edge(1, 7), Edge(2, 4), Edge(3, 5)],
        taps: 2, cuts: 3, shells: 0, hint: Hint(launch: 10, cut: 2, tap: 0),
        plan: Plan(cuts: [2, 12, 20], launches: [10, 2], taps: [0, 1]),
      ),
      nodeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3], edgeOrbit: [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5],
    ),
    BakedStage(
      phase: Phase.deep, score: 16.24, density: 0.0031, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.682), RuneNode(0.5, 0.148), RuneNode(0.806, 0.704), RuneNode(0.194, 0.704), RuneNode(0.638, 0.814), RuneNode(0.362, 0.814, type: RuneType.shield), RuneNode(0.5, 0.367), RuneNode(0.728, 0.419, hp: 2), RuneNode(0.272, 0.419, type: RuneType.purifier, path: [3, 0, 4]), RuneNode(0.295, 0.177, type: RuneType.curse), RuneNode(0.705, 0.177, type: RuneType.warden), RuneNode(0.899, 0.512, type: RuneType.curse), RuneNode(0.101, 0.512, hp: 2)],
        edges: [Edge(4, 0, directed: true), Edge(5, 0, directed: true), Edge(7, 11), Edge(8, 12), Edge(2, 4), Edge(3, 5), Edge(1, 9), Edge(1, 10), Edge(2, 11), Edge(3, 12), Edge(1, 6), Edge(6, 7, directed: true), Edge(6, 8, directed: true), Edge(2, 7), Edge(3, 8), Edge(0, 2, cursed: true), Edge(0, 3, cursed: true)],
        taps: 3, cuts: 3, shells: 0, hint: Hint(launch: 8, cut: 2, tap: 0),
        plan: Plan(cuts: [2, 6, 8], launches: [8, 1], taps: [0, 1, 12]),
      ),
      nodeOrbit: [0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 7], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 7, 7, 8, 8],
    ),
    BakedStage(
      phase: Phase.deep, score: 17.00, density: 0.0020, pattern: 'mirror1',
      level: Level(
        nodes: [RuneNode(0.5, 0.897), RuneNode(0.802, 0.299, type: RuneType.warden), RuneNode(0.198, 0.299, type: RuneType.curse), RuneNode(0.5, 0.617), RuneNode(0.691, 0.624), RuneNode(0.309, 0.624), RuneNode(0.602, 0.128, hp: 2), RuneNode(0.398, 0.128, hp: 2), RuneNode(0.11, 0.616, type: RuneType.curse), RuneNode(0.89, 0.616, type: RuneType.curse), RuneNode(0.395, 0.446), RuneNode(0.605, 0.446), RuneNode(0.5, 0.288, type: RuneType.purifier, path: [7, 2]), RuneNode(0.679, 0.813), RuneNode(0.321, 0.813)],
        edges: [Edge(4, 13), Edge(5, 14), Edge(6, 12), Edge(7, 12), Edge(10, 12), Edge(11, 12), Edge(4, 3, directed: true), Edge(5, 3, directed: true), Edge(0, 13), Edge(0, 14), Edge(4, 11), Edge(5, 10), Edge(4, 9, directed: true), Edge(5, 8, directed: true), Edge(3, 10), Edge(3, 11), Edge(6, 7, cursed: true), Edge(11, 10, directed: true), Edge(1, 6), Edge(2, 7), Edge(13, 14)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(launch: 12, cut: 12, tap: 0),
        plan: Plan(cuts: [12, 13], launches: [12, 0], taps: [0, 2, 6, 6]),
      ),
      nodeOrbit: [0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 8, 8], edgeOrbit: [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 10, 10, 11],
    ),
    BakedStage(
      phase: Phase.deep, score: 18.38, density: 0.0007, pattern: 'dihedral3',
      level: Level(
        nodes: [RuneNode(0.136, 0.461, type: RuneType.warden), RuneNode(0.864, 0.461, type: RuneType.curse), RuneNode(0.716, 0.204), RuneNode(0.352, 0.835), RuneNode(0.648, 0.835), RuneNode(0.284, 0.204), RuneNode(0.5, 0.138, type: RuneType.curse), RuneNode(0.814, 0.681), RuneNode(0.186, 0.681, type: RuneType.curse), RuneNode(0.669, 0.402, hp: 2), RuneNode(0.331, 0.402, hp: 2), RuneNode(0.5, 0.695, hp: 2), RuneNode(0.5, 0.5, hp: 2), RuneNode(0.656, 0.59), RuneNode(0.344, 0.59), RuneNode(0.5, 0.319, type: RuneType.purifier, path: [12, 13])],
        edges: [Edge(12, 13, cursed: true), Edge(12, 14, cursed: true), Edge(12, 15, cursed: true), Edge(15, 6, directed: true), Edge(13, 7, directed: true), Edge(14, 8, directed: true), Edge(9, 13), Edge(10, 14), Edge(11, 14), Edge(9, 15), Edge(10, 15), Edge(11, 13), Edge(10, 0, directed: true), Edge(9, 1, directed: true), Edge(9, 2, directed: true), Edge(11, 3, directed: true), Edge(11, 4, directed: true), Edge(10, 5, directed: true), Edge(0, 5, directed: true), Edge(1, 2, directed: true), Edge(3, 4, directed: true)],
        taps: 4, cuts: 2, shells: 0, hint: Hint(launch: 15, cut: 5, tap: 9),
        plan: Plan(cuts: [5, 13], launches: [15, 0], taps: [9, 9, 10, 10]),
      ),
      nodeOrbit: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 4, 4, 4], edgeOrbit: [0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4],
    ),
  ],
};

