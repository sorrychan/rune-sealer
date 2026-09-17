/// 캠페인 구성. 규칙(룬 종류)마다 챕터를 나누고, 챕터 안은 도입 → 익히기 → 섞기 → 마무리.
///
/// 도입은 hand_levels.dart의 튜토리얼을 그대로 쓰고, 나머지는 고정 시드로 생성한다.
/// 새 챕터에 들어가면 난이도가 한 단계 내려갔다가 다시 오른다 (톱니형).
/// 수치는 test/campaign_test.dart가 검사한다.
library;

import '../core/generator.dart';
import '../core/level.dart';
import 'hand_levels.dart';

class ChapterDef {
  final int id;
  final String name;

  /// 이 챕터 도입 구간이 가르치는 개념 (hand_levels의 lesson id).
  final List<String> lessons;
  final List<GenSpec> learn;
  final List<GenSpec> mix;
  final GenSpec finale;

  const ChapterDef({
    required this.id,
    required this.name,
    required this.lessons,
    required this.learn,
    required this.mix,
    required this.finale,
  });
}

const _c = [RuneType.curse];
const _sh = [RuneType.shield];
const _df = [RuneType.deflect];
const _cs = [RuneType.curse, RuneType.shield];

// 익히기·섞기 구간의 난이도 창. 1챕터는 특수 룬이 없어 0.5씩 낮다.
const _learnWin = [(2.5, 3.25), (3.0, 3.75), (3.5, 4.25), (4.0, 4.75), (4.5, 5.5)];
const _mixWin = [(5.0, 5.75), (5.5, 6.5), (6.0, 7.0), (6.5, 7.5)];
const _finaleWin = (7.5, 9.0);

GenSpec _s(
  int n0,
  int n1,
  int m0,
  int m1,
  (double, double) win, {
  List<List<RuneType>> sp = const [],
  double hp2 = 0,
  double hp3 = 0,
  double dir = 0,
  int minCuts = 0,
  int minRings = 0,
  double off = 0,
}) =>
    GenSpec(
      minNodes: n0,
      maxNodes: n1,
      minMoves: m0,
      maxMoves: m1,
      specials: sp,
      hp2: hp2,
      hp3: hp3,
      dir: dir,
      minCuts: minCuts,
      minRings: minRings,
      minScore: win.$1 + off,
      maxScore: win.$2 + off,
    );

(double, double) _l(int i) => _learnWin[i];
(double, double) _m(int i) => _mixWin[i];

final chapters = <ChapterDef>[
  ChapterDef(
    id: 1,
    name: '태양 성소',
    lessons: ['tap', 'ring'],
    learn: [
      _s(4, 5, 2, 2, _l(0), hp2: .3, off: -.5),
      _s(5, 5, 2, 2, _l(1), hp2: .3, off: -.5),
      _s(5, 6, 2, 3, _l(2), hp2: .35, off: -.5),
      _s(5, 6, 2, 3, _l(3), hp2: .4, off: -.5),
      _s(6, 6, 3, 3, _l(4), hp2: .4, off: -.5),
    ],
    mix: [
      _s(6, 7, 3, 3, _m(0), hp2: .4, hp3: .08, minRings: 1, off: -.5),
      _s(6, 7, 3, 3, _m(1), hp2: .4, hp3: .1, minRings: 1, off: -.5),
      _s(7, 7, 3, 4, _m(2), hp2: .4, hp3: .12, minRings: 1, off: -.5),
      _s(7, 8, 3, 4, _m(3), hp2: .4, hp3: .12, minRings: 1, off: -.5),
    ],
    finale: _s(7, 8, 4, 4, _finaleWin, hp2: .4, hp3: .15, minRings: 1, off: -1),
  ),
  ChapterDef(
    id: 2,
    name: '망자의 묘실',
    lessons: ['curse'],
    learn: [
      _s(5, 5, 2, 2, _l(0), sp: [_c], minCuts: 1),
      _s(5, 6, 2, 2, _l(1), sp: [_c], minCuts: 1),
      _s(5, 6, 2, 3, _l(2), sp: [_c], minCuts: 1),
      _s(6, 6, 2, 3, _l(3), sp: [_c], minCuts: 1),
      _s(6, 7, 3, 3, _l(4), sp: [_c, _c], minCuts: 1),
    ],
    mix: [
      _s(6, 6, 3, 3, _m(0), sp: [_c], hp2: .3, minCuts: 1, minRings: 1),
      _s(6, 7, 3, 3, _m(1), sp: [_c], hp2: .35, minCuts: 1, minRings: 1),
      _s(6, 7, 3, 4, _m(2), sp: [_c, _c], hp2: .3, minCuts: 1, minRings: 1),
      _s(7, 7, 3, 4, _m(3), sp: [_c, _c], hp2: .35, minCuts: 1, minRings: 1),
    ],
    finale: _s(7, 8, 4, 5, _finaleWin, sp: [_c, _c], hp2: .35, hp3: .08, minCuts: 2, minRings: 1),
  ),
  ChapterDef(
    id: 3,
    name: '물길의 신전',
    lessons: ['dir'],
    learn: [
      _s(5, 5, 2, 2, _l(0), sp: [_c], dir: .5),
      _s(5, 6, 2, 2, _l(1), sp: [_c], dir: .5),
      _s(5, 6, 2, 3, _l(2), sp: [_c], dir: .5),
      _s(6, 6, 2, 3, _l(3), sp: [_c], dir: .5),
      _s(6, 7, 3, 3, _l(4), sp: [_c], dir: .5),
    ],
    mix: [
      _s(6, 6, 3, 3, _m(0), sp: [_c], hp2: .3, dir: .4, minRings: 1),
      _s(6, 7, 3, 3, _m(1), sp: [_c], hp2: .3, dir: .4, minRings: 1),
      _s(6, 7, 3, 4, _m(2), sp: [_c, _c], hp2: .3, dir: .4, minRings: 1),
      _s(7, 7, 3, 4, _m(3), sp: [_c, _c], hp2: .35, dir: .4, minRings: 1),
    ],
    finale: _s(7, 8, 4, 5, _finaleWin, sp: [_c, _c], hp2: .35, hp3: .08, dir: .4, minCuts: 1, minRings: 1),
  ),
  ChapterDef(
    id: 4,
    name: '청동 요새',
    lessons: ['absorb'],
    learn: [
      _s(5, 5, 2, 2, _l(0), sp: [_sh]),
      _s(5, 6, 2, 2, _l(1), sp: [_sh]),
      _s(5, 6, 2, 3, _l(2), sp: [_sh]),
      _s(6, 6, 2, 3, _l(3), sp: [_sh]),
      _s(6, 7, 3, 3, _l(4), sp: [_sh, _sh]),
    ],
    mix: [
      _s(6, 6, 3, 3, _m(0), sp: [_sh], hp2: .3, minRings: 1),
      _s(6, 7, 3, 3, _m(1), sp: [_sh, _c], hp2: .25, minRings: 1),
      _s(6, 7, 3, 4, _m(2), sp: [_sh, _c], hp2: .3, dir: .3, minRings: 1),
      _s(7, 7, 3, 4, _m(3), sp: [_sh, _c], hp2: .3, dir: .3, minRings: 1),
    ],
    finale: _s(7, 8, 4, 5, _finaleWin, sp: [_sh, _c], hp2: .35, hp3: .08, dir: .3, minCuts: 1, minRings: 1),
  ),
  ChapterDef(
    id: 5,
    name: '별의 관측소',
    lessons: ['deflect'],
    learn: [
      _s(5, 5, 2, 2, _l(0), sp: [_df]),
      _s(5, 6, 2, 2, _l(1), sp: [_df]),
      _s(5, 6, 2, 3, _l(2), sp: [_df]),
      _s(6, 6, 2, 3, _l(3), sp: [_df]),
      _s(6, 7, 3, 3, _l(4), sp: [_df]),
    ],
    mix: [
      _s(6, 6, 3, 3, _m(0), sp: [_df], hp2: .3, minRings: 1),
      _s(6, 7, 3, 3, _m(1), sp: [_df, _c], hp2: .25, minRings: 1),
      _s(6, 7, 3, 4, _m(2), sp: [_df, _cs], hp2: .3, dir: .25, minRings: 1),
      _s(7, 7, 3, 4, _m(3), sp: [_df, _cs], hp2: .3, dir: .25, minRings: 1),
    ],
    finale: _s(7, 8, 4, 5, _finaleWin, sp: [_df, _cs], hp2: .35, hp3: .08, dir: .25, minCuts: 1, minRings: 1),
  ),
];

/// 캠페인의 한 자리. 레벨은 필요할 때 만들어 캐시한다.
class StageRef {
  final ChapterDef chapter;
  final int stageIndex; // 챕터 안 순번 (0부터)
  final Phase phase;
  final Level? _hand;
  final GenSpec? _spec;
  final String _seed;
  Level? _cache;

  StageRef._(this.chapter, this.stageIndex, this.phase, this._hand, this._spec, this._seed);

  Level get level => _cache ??= _build();

  Level _build() {
    final hand = _hand;
    if (hand != null) return hand.placedAt(chapter.id, stageIndex, phase);
    final spec = _spec!;
    for (var v = 0; v < 40; v++) {
      final g = generateFromSpec('$_seed/$v', spec);
      if (g != null) return g.placedAt(chapter.id, stageIndex, phase);
    }
    throw StateError('campaign stage $_seed: no level found');
  }
}

/// 전체 캠페인을 순서대로 편 목록.
final List<StageRef> campaign = () {
  final out = <StageRef>[];
  for (final ch in chapters) {
    var k = 0;
    for (final h in handLevels.where((l) => ch.lessons.contains(l.lesson))) {
      out.add(StageRef._(ch, k++, Phase.intro, h, null, ''));
    }
    for (var i = 0; i < ch.learn.length; i++) {
      out.add(StageRef._(ch, k++, Phase.learn, null, ch.learn[i], 'c${ch.id}-learn-$i'));
    }
    for (var i = 0; i < ch.mix.length; i++) {
      out.add(StageRef._(ch, k++, Phase.mix, null, ch.mix[i], 'c${ch.id}-mix-$i'));
    }
    out.add(StageRef._(ch, k++, Phase.finale, null, ch.finale, 'c${ch.id}-fin-0'));
  }
  return out;
}();

/// [chapterId] 챕터가 캠페인 목록에서 차지하는 범위 [start, end).
(int, int) chapterRange(int chapterId) {
  final start = campaign.indexWhere((s) => s.chapter.id == chapterId);
  final end = campaign.lastIndexWhere((s) => s.chapter.id == chapterId) + 1;
  return (start, end);
}
