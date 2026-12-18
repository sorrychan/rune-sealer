/// 캠페인 구성 (V2). 유물 하나가 챕터 하나이고, 판마다 그 유물의 봉인을 한 겹씩 푼다.
///
/// 유물 안 순서: 도입(손으로 만든 판) → 익히기 → 섞기 = 본편(회로의 줄기), 그리고 심화 해독(곁가지).
/// 도입 외의 판은 tools/levelgen2 가 대칭 문양으로 미리 구워 v2/campaign_data.dart 에 넣은 것이다.
/// 전체의 약 80%(=본편 분량)를 풀면 다음 유물이 열린다. 나머지 약 20%가 심화 해독이다.
/// 개념 순서는 docs/rune_seal-v2-plan.md 13-3 개정판.
library;

import 'dart:math' as math;

import '../core/v2/level.dart';
import 'v2/campaign_data.dart';
import 'v2/hand_levels.dart';

export 'v2/campaign_data.dart' show BakedStage;

class ChapterDef {
  final int id;

  /// 유물 이름 (가상의 고유명 + 유물 종류).
  final String name;

  /// 이 유물에서 새로 배우는 규칙 한 줄.
  final String rule;

  /// 도입 구간이 가르치는 개념 (도입 판의 lesson id, 이 순서대로 나온다).
  final List<String> lessons;

  const ChapterDef({required this.id, required this.name, required this.rule, required this.lessons});
}

const chapters = <ChapterDef>[
  ChapterDef(id: 1, name: '아우렌의 태양판', rule: '해방과 선 끊기', lessons: ['release', 'cut', 'ring']),
  ChapterDef(id: 2, name: '모르카의 가면', rule: '점선 잇기', lessons: ['link', 'conduit']),
  ChapterDef(id: 3, name: '네리스의 성배', rule: '흐르는 선', lessons: ['dir']),
  ChapterDef(id: 4, name: '브론트의 방패', rule: '방패 저주', lessons: ['absorb']),
  ChapterDef(id: 5, name: '아스텔의 천구', rule: '굴절 룬', lessons: ['deflect']),
  ChapterDef(id: 6, name: '세라의 고치', rule: '수호 룬과 껍데기', lessons: ['shell']),
  ChapterDef(id: 7, name: '루미아의 등불', rule: '붉은 선과 정화 룬', lessons: ['purify']),
];

/// 뒷면(침식)에 쓰이는 개념을 처음 가르치는 유물. V2에는 아직 뒷면 판이 없다(v2-plan 8단계에서 다시 굽는다).
const erodePrereqChapters = [7];

/// 다음 유물이 열리는 데 필요한 비율.
const unlockRatio = 0.8;

/// 유물의 앞면(봉인)과 뒷면(침식). V2는 앞면만 있고, 뒷면 화면 흐름은 판이 생기면 그대로 쓴다.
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

  /// 구운 판의 난이도 점수·대칭 궤도 (도입 판은 null).
  final BakedStage? baked;

  /// 오늘의 봉인(데일리)의 판인가. 캠페인 목록에 들어 있지 않고, 진행은 날짜별로 따로 기록한다 (levels/daily.dart).
  final bool daily;

  StageRef._(this.chapter, this.face, this.stageIndex, this.phase, this.key, Level raw, this.baked)
      : level = raw.placedAt(chapter.id, stageIndex, phase),
        daily = false;

  /// 오늘의 봉인의 [stageIndex]번째 판. [chapter]는 그 판의 규칙 구성을 빌려 온 유물(색에만 쓴다).
  StageRef.daily(this.chapter, this.stageIndex, BakedStage b)
      : face = Face.front,
        phase = b.phase,
        key = 'daily-$stageIndex',
        level = b.level.placedAt(chapter.id, stageIndex, b.phase),
        baked = b,
        daily = true;

  /// 이 판에서 깰 수 있는 봉인 룬의 최대치. 0이면 등급이 없는 판(본편, 오늘의 봉인).
  int get gradeMax => daily ? 0 : (baked?.maxSeals ?? 0);
}

/// 전체 캠페인을 순서대로 편 목록. 유물 안에서는 본편(도입 → 익히기 → 섞기)이 먼저, 심화 해독이 뒤에 온다.
final List<StageRef> campaign = () {
  final out = <StageRef>[];
  for (final ch in chapters) {
    var k = 0, h = 0;
    for (final lesson in ch.lessons) {
      for (final hand in handLevelsV2.where((l) => l.lesson == lesson)) {
        out.add(StageRef._(ch, Face.front, k++, Phase.intro, 'c${ch.id}-intro-${h++}', hand, null));
      }
    }
    for (final phase in [Phase.learn, Phase.mix, Phase.deep]) {
      final list = bakedStages.where((b) => b.chapterId == ch.id && b.phase == phase).toList()..sort((a, b) => a.index.compareTo(b.index));
      for (final b in list) {
        out.add(StageRef._(ch, Face.front, k++, phase, 'c${ch.id}-${phase.name}-${b.index}', b.level, b));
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

/// [chapterId] 유물 앞면의 등급 판(심화 해독 중 최대치가 구워진 판) 위치들. 유물마다 6판.
List<int> gradeStages(int chapterId) {
  final (a, b) = chapterRange(chapterId);
  return [
    for (var i = a; i < b; i++)
      if (campaign[i].gradeMax > 0) i,
  ];
}

/// 뒷면(침식) 판이 있는 유물인가. V2에는 아직 없다.
bool hasErodeFace(int chapterId) {
  final (a, b) = chapterRange(chapterId, Face.erode);
  return b > a;
}

/// 다음 유물을 여는 데 필요한 앞면 클리어 수 (앞면 전체의 약 80%, 내림).
int unlockNeed(int chapterId) {
  final (a, b) = chapterRange(chapterId);
  // 본편(도입·익히기·섞기)만으로 열 수 있어야 한다. 굽기에서 익히기 자리가 덜 찬 유물은 전체의 80%가 본편보다 클 수 있다.
  return math.min(((b - a) * unlockRatio).floor(), chapterTracks(chapterId).$1.length);
}

/// 심화 해독 j번째가 갈라져 나오는 본편 판 위치. 그 판을 풀면 곁가지가 열린다.
int deepAnchor(int chapterId, int j, [Face face = Face.front]) {
  final (main, deep) = chapterTracks(chapterId, face);
  if (main.isEmpty || deep.isEmpty) return -1;
  final pos = (main.length * (j + 1) / deep.length).round() - 1;
  return main[pos.clamp(0, main.length - 1).toInt()];
}

/// 첫 실행(콜드 오픈): 메뉴 없이 곧장 푸는 판 수 — 해방만 / 해방+끊기 1 / 끊기 2 (v2-plan 6단계).
const coldOpenCount = 3;
