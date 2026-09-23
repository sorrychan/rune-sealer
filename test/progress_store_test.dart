// 저장 기록 이전·등급 검사.
//   flutter test test/progress_store_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/app/progress_store.dart';
import 'package:rune_seal/core/level.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final a = campaign.firstWhere((s) => s.phase == Phase.learn);
  final b = campaign.firstWhere((s) => s.phase == Phase.mix);
  final c = campaign.firstWhere((s) => s.phase == Phase.deep);

  Future<ProgressStore> open(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    final s = ProgressStore();
    await s.init();
    return s;
  }

  test('여유 탭 이전 기록: 클리어한 판은 모두 완벽으로 옮기고 깔끔 기록은 지운다', () async {
    // 이전에는 탭 수 = 최소 해라서 클리어가 곧 최소 탭 클리어였다. 옛 "완벽"(실패·다시 하기·힌트 0)은 a뿐.
    final s = await open({
      'cleared': [a.key, b.key],
      'perfect': [a.key],
      'clean': [a.key, b.key],
      'fails': ['${b.key}:3'],
    });
    expect(s.isPerfect(a), true);
    expect(s.isPerfect(b), true, reason: '실패가 있었어도 최소 탭으로 풀었다');
    expect(s.isPerfect(c), false, reason: '풀지 않은 판은 옮기지 않는다');
    expect(s.isCleared(c), false);
    expect(s.failsOf(b), 3, reason: '실패 기록은 그대로');
    final p = await SharedPreferences.getInstance();
    expect(p.getStringList('perfect')!.toSet(), {a.key, b.key});
    expect(p.containsKey('clean'), false);
    expect(p.getInt('gradeVersion'), ProgressStore.gradeVersion);
  });

  test('이미 옮긴 기록은 다시 옮기지 않는다: 여유 탭으로 해독만 한 판은 완벽이 아니다', () async {
    final s = await open({
      'gradeVersion': ProgressStore.gradeVersion,
      'cleared': [a.key, b.key],
      'perfect': [a.key],
    });
    expect(s.isCleared(b), true);
    expect(s.isPerfect(b), false);
    expect(s.isPerfect(a), true);
  });

  test('새로 설치한 기기: 옮길 것이 없고 판만 기록된다', () async {
    final s = await open({});
    expect(s.isCleared(a), false);
    expect(s.isPerfect(a), false);
    final p = await SharedPreferences.getInstance();
    expect(p.getInt('gradeVersion'), ProgressStore.gradeVersion);
    expect(p.getStringList('perfect'), isEmpty);
  });

  test('완벽은 한 번 얻으면 뒤의 여유 클리어로 지워지지 않는다', () async {
    final s = await open({'gradeVersion': ProgressStore.gradeVersion});
    s.markCleared(a, perfect: false);
    expect(s.isCleared(a), true);
    expect(s.isPerfect(a), false);
    s.markCleared(a, perfect: true);
    s.markCleared(a, perfect: false);
    expect(s.isPerfect(a), true);
    final again = await open({
      'gradeVersion': ProgressStore.gradeVersion,
      'cleared': (await SharedPreferences.getInstance()).getStringList('cleared')!,
      'perfect': (await SharedPreferences.getInstance()).getStringList('perfect')!,
    });
    expect(again.isPerfect(a), true, reason: '다시 열어도 남는다');
  });

  test('여유 탭: 도입·익히기 +1, 섞기·심화·데일리 +2', () {
    expect(tapSlack(Phase.intro), 1);
    expect(tapSlack(Phase.learn), 1);
    expect(tapSlack(Phase.mix), 2);
    expect(tapSlack(Phase.deep), 2);
    expect(tapSlack(null), 2);
  });
}
