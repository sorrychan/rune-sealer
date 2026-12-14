// 저장 기록(V2 키)·등급·해금 검사.
//   flutter test test/progress_store_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/app/progress_store.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final a = campaign.firstWhere((s) => s.phase == Phase.learn);
  final b = campaign.firstWhere((s) => s.phase == Phase.mix);

  Future<ProgressStore> open(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    final s = ProgressStore();
    await s.init();
    return s;
  }

  test('V1 기록(접두어 없는 키)은 읽지 않고, 설정은 그대로 쓴다', () async {
    final s = await open({
      'cleared': [a.key, b.key],
      'perfect': [a.key],
      'titleSeen': true,
      'seen': ['tap'],
      'soundOn': false,
    });
    expect(s.isCleared(a), false);
    expect(s.isPerfect(a), false);
    expect(s.titleSeen, false, reason: 'V2 콜드 오픈을 다시 보여 준다');
    expect(s.seenCards, isEmpty);
    expect(s.soundOn, false, reason: '소리 설정은 V1과 같은 키');
  });

  test('소리 크기는 0~1로 저장되고 다시 열어도 남는다', () async {
    final s = await open({});
    expect(s.volume, 1.0);
    s.setVolume(0.35);
    s.setVolume(1.7);
    expect(s.volume, 1.0, reason: '범위 밖은 잘라낸다');
    s.setVolume(0.35);
    final p = await SharedPreferences.getInstance();
    expect(p.getDouble('volume'), 0.35);
    final again = await open({'volume': 0.35});
    expect(again.volume, 0.35);
  });

  test('클리어·완벽은 v2 키에 저장되고, 완벽은 한 번 얻으면 지워지지 않는다', () async {
    final s = await open({});
    s.markCleared(a, perfect: false);
    expect(s.isCleared(a), true);
    expect(s.isPerfect(a), false);
    s.markCleared(a, perfect: true);
    s.markCleared(a, perfect: false);
    expect(s.isPerfect(a), true);
    final p = await SharedPreferences.getInstance();
    expect(p.getStringList('v2.cleared'), [a.key]);
    expect(p.getStringList('v2.perfect'), [a.key]);
    expect(p.containsKey('cleared'), false);
    final again = await open({'v2.cleared': p.getStringList('v2.cleared')!, 'v2.perfect': p.getStringList('v2.perfect')!});
    expect(again.isPerfect(a), true, reason: '다시 열어도 남는다');
  });

  test('실패마다 시도가 줄고, 다 쓰면 판이 잠시 닫힌다. 풀면 시도·잠금이 지워진다', () async {
    final s = await open({});
    expect(s.attemptsLeft(a), ProgressStore.attemptsMax(a));
    for (var i = 1; i < ProgressStore.attemptsMax(a); i++) {
      expect(s.recordFail(a), false);
    }
    expect(s.recordFail(a), true);
    expect(s.isLocked(a), true);
    s.markCleared(a, perfect: false);
    expect(s.isLocked(a), false);
    expect(s.attemptsLeft(a), ProgressStore.attemptsMax(a));
  });

  test('유물은 앞 유물을 약 80% 풀면 열리고, 본편만으로 열 수 있다', () async {
    final s = await open({});
    expect(s.chapterUnlocked(1), true);
    expect(s.chapterUnlocked(2), false);
    s.devMarkCleared(1, Face.front, unlockNeed(1) - 1);
    expect(s.chapterUnlocked(2), false);
    s.devMarkCleared(1, Face.front, unlockNeed(1));
    expect(s.chapterUnlocked(2), true);
    for (final ch in chapters) {
      expect(unlockNeed(ch.id), lessThanOrEqualTo(chapterTracks(ch.id).$1.length), reason: 'c${ch.id}');
    }
  });

  test('V2에는 아직 뒷면 판이 없어서, VII을 다 풀어도 뒷면 연출은 나오지 않는다', () async {
    final s = await open({});
    for (final ch in chapters) {
      expect(hasErodeFace(ch.id), false);
      s.devMarkCleared(ch.id, Face.front, unlockNeed(ch.id));
    }
    expect(s.erodeRevealPending, isEmpty);
    expect(s.faceUnlocked(1, Face.erode), false);
  });

  test('개발자 지우기는 뒷면 안내 기록도 지운다', () async {
    final s = await open({
      'v2.seen': ['release', ProgressStore.seenErodeReveal, ProgressStore.seenErodeToken, ProgressStore.seenErodeFirst],
    });
    s.devClearChapter(3, Face.front);
    expect(s.seenCards, ['release']);
    final p = await SharedPreferences.getInstance();
    expect(p.getStringList('v2.seen'), ['release']);
  });

  test('오늘의 봉인: 캠페인을 마치면 열리고, 그날 푼 판 수는 날이 바뀌면 0부터이며 다시 열어도 남는다', () async {
    final s = await open({});
    expect(s.dailyUnlocked, false);
    for (final ch in chapters) {
      s.devMarkCleared(ch.id, Face.front, unlockNeed(ch.id));
    }
    expect(s.dailyUnlocked, true);
    expect(s.dailyCleared(274), 0);
    s.markDailyCleared(274, 0);
    s.markDailyCleared(274, 1);
    s.markDailyCleared(274, 0); // 다시 풀어도 줄지 않는다
    expect(s.dailyCleared(274), 2);
    expect(s.dailyCleared(275), 0);
    final again = ProgressStore();
    await again.init();
    expect(again.dailyCleared(274), 2);
    again.markDailyCleared(275, 0);
    expect(again.dailyCleared(274), 0);
    expect(again.dailyCleared(275), 1);
    await again.resetProgress();
    expect(again.dailyCleared(275), 0);
    expect((await SharedPreferences.getInstance()).getInt('v2.daily.cleared'), isNull);
  });

  test('개발자 옵션으로 모두 열면 오늘의 봉인도 열린다', () async {
    final s = await open({});
    s.setDevUnlockAll(true);
    expect(s.dailyUnlocked, true);
  });

  test('백업: 내보낸 기록을 빈 기기에 합치면 진행이 돌아오고, 기기에도 저장된다', () async {
    final s = await open({});
    s.markCleared(a, perfect: true);
    s.markCleared(b, perfect: false);
    s.recordFail(b);
    s.markSeen('cut');
    s.addHintUse(a.key);
    s.markTitleSeen();
    s.markDailyCleared(274, 1);
    final data = s.exportBackup();

    final fresh = await open({});
    expect(fresh.mergeBackup(data), true);
    expect(fresh.isCleared(a), true);
    expect(fresh.isPerfect(a), true);
    expect(fresh.isCleared(b), true);
    expect(fresh.isPerfect(b), false);
    expect(fresh.failsOf(b), 1);
    expect(fresh.hasSeen('cut'), true);
    expect(fresh.hintUses[a.key], 1);
    expect(fresh.titleSeen, true);
    expect(fresh.dailyCleared(274), 2);
    expect(fresh.backupDirty, false, reason: '받은 기록은 다시 올릴 것이 아니다');
    expect(fresh.mergeBackup(data), false, reason: '같은 기록을 또 합치면 바뀌는 것이 없다');

    final again = ProgressStore();
    await again.init();
    expect(again.isPerfect(a), true);
    expect(again.dailyCleared(274), 2);
  });

  test('백업: 합쳐도 기기 기록은 줄지 않고, 형이 다른 값은 건너뛴다', () async {
    final s = await open({});
    s.markCleared(a, perfect: true);
    s.markDailyCleared(275, 0);
    final changed = s.mergeBackup({
      'cleared': [b.key, 3],
      'perfect': 'x',
      'hints': {a.key: 'many'},
      'titleSeen': false,
      'dailyDay': 274,
      'dailyCleared': 3,
    });
    expect(changed, true);
    expect(s.isCleared(a), true);
    expect(s.isPerfect(a), true);
    expect(s.isCleared(b), true);
    expect(s.hintUses, isEmpty);
    expect(s.dailyCleared(275), 1, reason: '더 이른 날의 기록이 오늘 기록을 덮지 않는다');
  });

  test('백업: 진행이 바뀌면 올릴 것이 생기고, 올린 뒤 바뀐 것이 없을 때만 지워진다', () async {
    final s = await open({});
    expect(s.backupDirty, false);
    var calls = 0;
    s.onProgressChanged = () => calls++;
    s.markCleared(a, perfect: false);
    expect(s.backupDirty, true);
    expect(calls, 1);
    expect((await SharedPreferences.getInstance()).getBool('v2.backup.dirty'), true);

    final rev = s.backupRev;
    s.markSeen('cut');
    s.markBackupSaved(rev);
    expect(s.backupDirty, true, reason: '올리는 사이에 또 바뀌었다');
    s.markBackupSaved(s.backupRev);
    expect(s.backupDirty, false);

    await s.resetProgress();
    expect(s.backupDirty, true, reason: '지운 것도 서버에 올려야 한다');
    expect(s.exportBackup()['cleared'], isEmpty);

    final again = await open({'v2.backup.dirty': true});
    expect(again.backupDirty, true, reason: '못 올린 채 껐으면 다음 실행에 이어서 올린다');
  });
}
