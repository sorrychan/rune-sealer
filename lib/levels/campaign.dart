/// 캠페인 구성. 유물 하나가 챕터 하나이고, 판마다 그 유물의 봉인을 한 겹씩 푼다.
///
/// 챕터 안 순서: 도입(손으로 만든 튜토리얼) → 익히기 → 섞기 → 마무리 → 시련(선택).
/// 도입 외의 판은 고정 시드로 생성하며, 새 유물에 들어가면 난이도가 한 단계 내려갔다가 다시 오른다.
/// 판 수를 늘리려면 아래 상수만 바꾸면 된다. 같은 표가 tools/verify/camp.py에 있으니 함께 고칠 것.
/// 수치는 test/campaign_test.dart가 검사한다.
library;

import 'dart:math' as math;

import '../core/generator.dart';
import '../core/level.dart';
import 'hand_levels.dart';

const learnCount = 8;
const mixCount = 8;
const trialCount = 3;

/// 구간별 생성 조건. [GenSpec]에서 룬 수·이동 수·난이도 창을 뺀 나머지.
class Profile {
  final List<List<RuneType>> specials;
  final double hp2, hp3, dir;
  final int minCuts, minRings, cutCap, shellCap, minShells;

  /// 난이도 창 이동량. null이면 챕터 기본값.
  final double? off;

  const Profile({
    this.specials = const [],
    this.hp2 = 0,
    this.hp3 = 0,
    this.dir = 0,
    this.minCuts = 0,
    this.minRings = 0,
    this.cutCap = 3,
    this.shellCap = 0,
    this.minShells = 0,
    this.off,
  });
}

class ChapterDef {
  final int id;

  /// 유물 이름 (가상의 고유명 + 유물 종류).
  final String name;

  /// 이 유물에서 새로 배우는 규칙 한 줄.
  final String rule;

  /// 도입 구간이 가르치는 개념 (hand_levels의 lesson id).
  final List<String> lessons;

  /// 난이도 창 기본 이동량과 룬 수 가산.
  final double off;
  final int nodeOff;

  /// 익히기 앞쪽 / 익히기 마지막 2판 / 섞기 앞 절반 / 섞기 뒤 절반 / 마무리·시련.
  final Profile learn, learnLate, mix, mixLate, finale;

  const ChapterDef({
    required this.id,
    required this.name,
    required this.rule,
    required this.lessons,
    this.off = 0,
    this.nodeOff = 0,
    required this.learn,
    required this.learnLate,
    required this.mix,
    required this.mixLate,
    required this.finale,
  });
}

const _c = [RuneType.curse];
const _sh = [RuneType.shield];
const _df = [RuneType.deflect];
const _wd = [RuneType.warden];
const _cs = [RuneType.curse, RuneType.shield];

const chapters = <ChapterDef>[
  ChapterDef(
    id: 1,
    name: '아우렌의 태양판',
    rule: '연쇄와 봉인 고리',
    lessons: ['tap', 'ring'],
    off: -0.5,
    learn: Profile(hp2: .35),
    learnLate: Profile(hp2: .4),
    mix: Profile(hp2: .4, hp3: .1, minRings: 1),
    mixLate: Profile(hp2: .4, hp3: .12, minRings: 1),
    finale: Profile(hp2: .4, hp3: .15, minRings: 1),
  ),
  ChapterDef(
    id: 2,
    name: '모르카의 가면',
    rule: '저주 룬과 선 끊기',
    lessons: ['curse'],
    learn: Profile(specials: [_c], minCuts: 1),
    learnLate: Profile(specials: [_c], minCuts: 2),
    mix: Profile(specials: [_c], hp2: .3, minCuts: 1, minRings: 1),
    mixLate: Profile(specials: [_c, _c], hp2: .35, minCuts: 1, minRings: 1),
    finale: Profile(specials: [_c, _c], hp2: .35, hp3: .08, minCuts: 2, minRings: 1),
  ),
  ChapterDef(
    id: 3,
    name: '네리스의 성배',
    rule: '흐르는 선',
    lessons: ['dir'],
    learn: Profile(specials: [_c], dir: .5),
    learnLate: Profile(specials: [_c], dir: .5),
    mix: Profile(specials: [_c], hp2: .3, dir: .4, minRings: 1),
    mixLate: Profile(specials: [_c, _c], hp2: .3, dir: .4, minRings: 1),
    finale: Profile(specials: [_c, _c], hp2: .35, hp3: .08, dir: .4, minCuts: 1, minRings: 1),
  ),
  ChapterDef(
    id: 4,
    name: '브론트의 방패',
    rule: '방패 저주',
    lessons: ['absorb'],
    learn: Profile(specials: [_sh]),
    learnLate: Profile(specials: [_sh, _sh]),
    mix: Profile(specials: [_sh], hp2: .3, minRings: 1),
    mixLate: Profile(specials: [_sh, _c], hp2: .3, dir: .3, minRings: 1),
    finale: Profile(specials: [_sh, _c], hp2: .35, hp3: .08, dir: .3, minCuts: 1, minRings: 1),
  ),
  ChapterDef(
    id: 5,
    name: '아스텔의 천구',
    rule: '굴절 룬',
    lessons: ['deflect'],
    learn: Profile(specials: [_df]),
    learnLate: Profile(specials: [_df]),
    mix: Profile(specials: [_df], hp2: .3, minRings: 1),
    mixLate: Profile(specials: [_df, _cs], hp2: .3, dir: .25, minRings: 1),
    finale: Profile(specials: [_df, _cs], hp2: .35, hp3: .08, dir: .25, minCuts: 1, minRings: 1),
  ),
  ChapterDef(
    id: 6,
    name: '세라의 고치',
    rule: '수호 룬과 보호막',
    lessons: ['shell'],
    off: 0.5,
    nodeOff: 1,
    learn: Profile(specials: [_wd, _c], cutCap: 0, shellCap: 1, minShells: 1),
    learnLate: Profile(specials: [_wd, _c, _c], cutCap: 0, shellCap: 2, minShells: 2, off: 1.0),
    mix: Profile(specials: [_wd, _c, _c], hp2: .25, cutCap: 1, shellCap: 1, minShells: 1, minRings: 1, off: 1.0),
    mixLate: Profile(specials: [_wd, _c, _cs], hp2: .3, cutCap: 1, shellCap: 2, minShells: 1, minRings: 1, off: 1.0),
    finale: Profile(specials: [_wd, _c, _cs], hp2: .3, hp3: .08, dir: .25, cutCap: 1, shellCap: 2, minShells: 2, minRings: 1, off: 1.0),
  ),
];

double _ramp(int n, int i, double lo, double hi) => lo + (hi - lo) * i / (n - 1);

GenSpec _spec(int n0, int n1, int m0, int m1, double center, double half, Profile p, double off) {
  final o = p.off ?? off;
  return GenSpec(
    minNodes: n0,
    maxNodes: n1,
    minMoves: m0,
    maxMoves: m1,
    specials: p.specials,
    hp2: p.hp2,
    hp3: p.hp3,
    dir: p.dir,
    minCuts: p.minCuts,
    minRings: p.minRings,
    cutCap: p.cutCap,
    shellCap: p.shellCap,
    minShells: p.minShells,
    minScore: center - half + o,
    maxScore: center + half + o,
  );
}

/// 챕터의 생성 판 조건을 순서대로 (구간, 구간 안 순번, 조건).
List<(Phase, int, GenSpec)> chapterSpecs(ChapterDef ch) {
  final out = <(Phase, int, GenSpec)>[];
  for (var i = 0; i < learnCount; i++) {
    final n0 = 5 + ch.nodeOff + (i * 2) ~/ learnCount;
    final p = i >= learnCount - 2 ? ch.learnLate : ch.learn;
    out.add((Phase.learn, i, _spec(n0, n0 + 1, 2, 3, _ramp(learnCount, i, 2.75, 5.0), 0.5, p, ch.off)));
  }
  for (var i = 0; i < mixCount; i++) {
    final n0 = math.min(7, 6 + ch.nodeOff + (i * 2) ~/ mixCount);
    final p = i >= mixCount ~/ 2 ? ch.mixLate : ch.mix;
    out.add((Phase.mix, i, _spec(n0, math.min(8, n0 + 1), 3, 4, _ramp(mixCount, i, 5.25, 7.0), 0.5, p, ch.off)));
  }
  out.add((Phase.finale, 0, _spec(7, 8, 4, 5, 8.25, 0.75, ch.finale, ch.off * 2)));
  for (var i = 0; i < trialCount; i++) {
    out.add((Phase.trial, i, _spec(7, 8, 3, 5, _ramp(trialCount, i, 7.5, 8.0), 0.75, ch.finale, ch.off * 2)));
  }
  return out;
}

const _phaseTag = {Phase.learn: 'learn', Phase.mix: 'mix', Phase.finale: 'fin', Phase.trial: 'trial'};

/// 시드 변형 번호의 시작점. 앞 번호가 전부 실패하는 판은 여기 적어 두면 첫 로딩이 빨라진다.
/// 틀려도 동작은 같다(이 번호부터 돌며 찾는다). tools/verify/camp.py 출력의 v 값.
const _variantHint = <String, int>{
  'c2-mix-4': 2,
  'c3-mix-5': 2,
  'c3-mix-6': 4,
  'c3-mix-7': 2,
  'c3-fin-0': 1,
  'c4-mix-5': 2,
  'c5-mix-4': 1,
  'c6-mix-0': 3,
  'c6-mix-2': 2,
  'c6-mix-6': 1,
  'c6-trial-1': 1,
};

/// 캠페인의 한 자리. 레벨은 필요할 때 만들어 캐시한다.
class StageRef {
  final ChapterDef chapter;
  final int stageIndex; // 챕터 안 순번 (0부터)
  final Phase phase;

  /// 진행 저장에 쓰는 고정 키. 판 수가 늘어도 기존 판의 키는 바뀌지 않는다.
  final String key;
  final Level? _hand;
  final GenSpec? _spec;
  Level? _cache;

  StageRef._(this.chapter, this.stageIndex, this.phase, this.key, this._hand, this._spec);

  Level get level => _cache ??= _build();

  Level _build() {
    final hand = _hand;
    if (hand != null) return hand.placedAt(chapter.id, stageIndex, phase);
    final spec = _spec!;
    final v0 = _variantHint[key] ?? 0;
    for (var k = 0; k < 40; k++) {
      final g = generateFromSpec('$key/${(v0 + k) % 40}', spec);
      if (g != null) return g.placedAt(chapter.id, stageIndex, phase);
    }
    throw StateError('campaign stage $key: no level found');
  }
}

/// 전체 캠페인을 순서대로 편 목록.
final List<StageRef> campaign = () {
  final out = <StageRef>[];
  for (final ch in chapters) {
    var k = 0;
    var h = 0;
    for (final hand in handLevels.where((l) => ch.lessons.contains(l.lesson))) {
      out.add(StageRef._(ch, k++, Phase.intro, 'c${ch.id}-intro-${h++}', hand, null));
    }
    for (final (phase, i, spec) in chapterSpecs(ch)) {
      out.add(StageRef._(ch, k++, phase, 'c${ch.id}-${_phaseTag[phase]}-$i', null, spec));
    }
  }
  return out;
}();

/// [chapterId] 챕터가 캠페인 목록에서 차지하는 범위 [start, end).
(int, int) chapterRange(int chapterId) {
  final start = campaign.indexWhere((s) => s.chapter.id == chapterId);
  final end = campaign.lastIndexWhere((s) => s.chapter.id == chapterId) + 1;
  return (start, end);
}

/// 챕터의 마무리 판 위치.
int finaleIndex(int chapterId) => campaign.indexWhere((s) => s.chapter.id == chapterId && s.phase == Phase.finale);
