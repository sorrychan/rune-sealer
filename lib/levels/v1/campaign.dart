/// 캠페인 구성. 유물 하나가 챕터 하나이고, 판마다 그 유물의 봉인을 한 겹씩 푼다.
///
/// 유물 안 순서: 도입(손으로 만든 튜토리얼) → 익히기 → 섞기 = 본편(회로의 줄기), 그리고 심화 해독(곁가지).
/// 도입 외의 판은 tools/levelgen 이 대칭 문양으로 미리 구워 campaign_data.dart 에 넣은 것이다.
/// 전체의 약 80%(=본편 분량)를 풀면 다음 유물이 열린다. 나머지 약 20%가 심화 해독이다.
library;

import '../../core/v1/level.dart';
import 'campaign_data.dart';
import 'hand_levels.dart';

class ChapterDef {
  final int id;

  /// 유물 이름 (가상의 고유명 + 유물 종류).
  final String name;

  /// 이 유물에서 새로 배우는 규칙 한 줄.
  final String rule;

  /// 도입 구간이 가르치는 개념 (hand_levels의 lesson id).
  final List<String> lessons;

  const ChapterDef({required this.id, required this.name, required this.rule, required this.lessons});
}

const chapters = <ChapterDef>[
  ChapterDef(id: 1, name: '아우렌의 태양판', rule: '연쇄와 봉인 고리', lessons: ['tap', 'ring']),
  ChapterDef(id: 2, name: '모르카의 가면', rule: '저주 룬과 선 끊기', lessons: ['curse']),
  ChapterDef(id: 3, name: '네리스의 성배', rule: '흐르는 선', lessons: ['dir']),
  ChapterDef(id: 4, name: '브론트의 방패', rule: '방패 저주', lessons: ['absorb']),
  ChapterDef(id: 5, name: '아스텔의 천구', rule: '굴절 룬', lessons: ['deflect']),
  ChapterDef(id: 6, name: '세라의 고치', rule: '수호 룬과 보호막', lessons: ['shell']),
  ChapterDef(id: 7, name: '루미아의 등불', rule: '침식과 정화 룬', lessons: ['purify']),
];

/// 뒷면(침식)에 쓰이는 개념을 처음 가르치는 유물. 이 유물들을 해금 기준만큼 풀어야 어느 유물의 뒷면이든 열린다.
const erodePrereqChapters = [7];

/// 다음 유물이 열리는 데 필요한 비율.
const unlockRatio = 0.8;

/// 유물의 앞면(봉인)과 뒷면(침식). 뒷면은 같은 문양에 붉은 선과 정화 룬을 얹어 다시 푸는 층이며,
/// 앞면을 [unlockRatio]만큼 풀고 [erodePrereqChapters](정화 룬을 가르치는 유물)도 그만큼 풀면 열린다.
enum Face { front, erode }

/// 캠페인의 한 자리.
class StageRef {
  final ChapterDef chapter;
  final Face face;
  final int stageIndex; // 유물·면 안 순번 (0부터)
  final Phase phase;

  /// 진행 저장에 쓰는 고정 키. 판이 늘어도 기존 판의 키는 바뀌지 않는다.
  final String key;
  final Level level;

  /// 구운 판의 난이도 점수와 검증된 최소 해 (도입 판은 null).
  final BakedStage? baked;

  StageRef._(this.chapter, this.face, this.stageIndex, this.phase, this.key, Level raw, this.baked)
      : level = raw.placedAt(chapter.id, stageIndex, phase);
}

const _phaseTag = {Phase.learn: 'learn', Phase.mix: 'mix', Phase.deep: 'deep'};

/// 전체 캠페인을 순서대로 편 목록: 모든 유물의 앞면이 먼저, 그 뒤에 모든 유물의 뒷면.
/// 유물·면 안에서는 본편(도입 → 익히기 → 섞기)이 먼저, 심화 해독이 뒤에 온다.
/// 뒷면에는 도입이 없다(정화 룬은 VII 유물 앞면에서 배운다). 뒷면 판이 없는 유물(VII)은 뒷면 자체가 없다.
final List<StageRef> campaign = () {
  final out = <StageRef>[];
  for (final face in Face.values) {
    for (final ch in chapters) {
      var k = 0;
      var h = 0;
      final tag = face == Face.front ? '' : 'erode-';
      final lessons = face == Face.front ? ch.lessons : const <String>[];
      for (final hand in handLevels.where((l) => lessons.contains(l.lesson))) {
        out.add(StageRef._(ch, face, k++, Phase.intro, 'c${ch.id}-${tag}intro-${h++}', hand, null));
      }
      final baked = (face == Face.front ? bakedStages[ch.id] : erodedStages[ch.id]) ?? const <BakedStage>[];
      for (final phase in [Phase.learn, Phase.mix, Phase.deep]) {
        var i = 0;
        for (final b in baked.where((b) => b.phase == phase)) {
          out.add(StageRef._(ch, face, k++, phase, 'c${ch.id}-$tag${_phaseTag[phase]}-${i++}', b.level, b));
        }
      }
    }
  }
  return out;
}();

/// [chapterId] 유물의 [face]가 캠페인 목록에서 차지하는 범위 [start, end). 없으면 (0, 0).
(int, int) chapterRange(int chapterId, [Face face = Face.front]) {
  final start = campaign.indexWhere((s) => s.chapter.id == chapterId && s.face == face);
  if (start < 0) return (0, 0);
  final end = campaign.lastIndexWhere((s) => s.chapter.id == chapterId && s.face == face) + 1;
  return (start, end);
}

/// 유물·면의 본편 판 위치들(순서대로)과 심화 해독 판 위치들.
(List<int>, List<int>) chapterTracks(int chapterId, [Face face = Face.front]) {
  final (a, b) = chapterRange(chapterId, face);
  final main = <int>[], deep = <int>[];
  for (var i = a; i < b; i++) {
    (campaign[i].phase.isMain ? main : deep).add(i);
  }
  return (main, deep);
}

/// 뒷면(침식) 판이 있는 유물인가. 정화 룬을 가르치는 유물(VII)은 뒷면이 없다.
bool hasErodeFace(int chapterId) {
  final (a, b) = chapterRange(chapterId, Face.erode);
  return b > a;
}

/// 다음 유물(과 이 유물의 뒷면)을 여는 데 필요한 앞면 클리어 수 (앞면 전체의 약 80%, 내림).
int unlockNeed(int chapterId) {
  final (a, b) = chapterRange(chapterId);
  return ((b - a) * unlockRatio).floor();
}

/// 심화 해독 j번째가 갈라져 나오는 본편 판 위치. 그 판을 풀면 곁가지가 열린다.
/// 본편을 따라 고르게 흩어 놓는다 (마지막 곁가지는 본편 끝).
int deepAnchor(int chapterId, int j, [Face face = Face.front]) {
  final (main, deep) = chapterTracks(chapterId, face);
  if (main.isEmpty || deep.isEmpty) return -1;
  final pos = (main.length * (j + 1) / deep.length).round() - 1;
  return main[pos.clamp(0, main.length - 1).toInt()];
}
