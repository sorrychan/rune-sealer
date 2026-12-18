/// 등급 판정. 등급 판(심화 해독)에서 깰 수 있는 봉인 룬을 최대로 깨면 완벽이다.
/// Flutter 의존 없음.
library;

/// 완벽인가. [gradeMax]는 그 판에 구운 최대치(0이면 등급 판이 아니다),
/// [brokenSeals]는 연쇄가 멎었을 때 깨져 있는 봉인 룬 수(`World.brokenSeals`),
/// [sawExactHint]는 3단계 힌트(정확한 풀이)를 봤는가.
bool isFullClear({required int gradeMax, required int brokenSeals, required bool sawExactHint}) =>
    gradeMax > 0 && !sawExactHint && brokenSeals >= gradeMax;
