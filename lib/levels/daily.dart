/// 오늘의 봉인 (데일리, V2). 날마다 세 판: 미리 구운 풀(v2/daily_data.dart)에서 날짜 번호로 하루치를 고른다.
///
/// 기기의 달력 날짜를 쓰므로 같은 날짜에는 누구나 같은 판을 받는다. 풀이 한 바퀴 돌면 처음으로 돌아간다.
/// 판은 tools/levelgen2/daily2.py 가 캠페인과 같은 조건(섞기 중반 → 섞기 끝 → 심화)으로 구운 것이다.
library;

import 'campaign.dart';
import 'v2/daily_data.dart';

/// 날짜 번호: 2026-01-01 = 0. 시각과 시간대는 보지 않고 달력 날짜만 본다.
int dailyDayOf(DateTime t) => DateTime.utc(t.year, t.month, t.day).difference(DateTime.utc(2026)).inDays;

/// [day]의 판들 (섞기 두 판을 쉬운 것부터, 심화는 마지막).
List<StageRef> dailyRun(int day) {
  final set = dailyDays[day % dailyDays.length];
  return [
    for (var k = 0; k < set.length; k++) StageRef.daily(chapters.firstWhere((c) => c.id == set[k].chapterId), k, set[k]),
  ];
}
