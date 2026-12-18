/// 기기에 저장되는 모든 것: 판별 클리어 기록, 본 설명 카드, 설정.
/// 화면과 GameController는 이 클래스를 통해서만 저장소를 건드린다.
///
/// V2(해방 규칙)부터 진행 기록은 'v2.' 접두어 키에 새로 쓴다. V1 기록(접두어 없는 키)은 읽지 않는다.
/// 소리·진동·개발자 옵션은 접두어 없이 그대로 쓴다.
///
/// 서버 백업(app/backup_sync.dart)은 여기의 [exportBackup]·[mergeBackup]만 쓴다. 기기 기록이 원본이고 서버는 사본이다.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/v2/level.dart';
import '../game/sfx.dart';
import '../levels/campaign.dart';

/// 개발자 옵션(설정 화면의 개발자 구역, 해금 무시)을 쓸 수 있는 빌드인가.
/// 디버그 빌드에서는 항상 켜진다. 프로필·릴리스 빌드에서 쓰려면(프레임 확인 등)
/// `flutter run --profile --dart-define=DEV_TOOLS=true` 처럼 켠다. 배포 빌드에는 넣지 않는다.
const devToolsEnabled = kDebugMode || bool.fromEnvironment('DEV_TOOLS');

class ProgressStore extends ChangeNotifier {
  SharedPreferences? _prefs;

  final Set<String> _cleared = {};

  /// 완벽 해독: 등급 판(심화 해독)에서 깰 수 있는 봉인 룬을 최대로 깬 판. 한 번 얻으면 지워지지 않는다.
  final Set<String> _perfect = {};

  /// 3단계 힌트(정확한 한 수)를 본 뒤 아직 풀지 않은 판. 이 판은 풀어도 완벽이 아니다. 풀면 빠진다.
  /// 기기에만 둔다 (백업에 넣지 않는다).
  final Set<String> _exactHint = {};

  /// 판별 누적 실패 수와, 이번 시도 묶음에서 쓴 시도 수, 닫힌 판의 열리는 시각(ms).
  final Map<String, int> _fails = {}, _attemptsUsed = {}, _lockedUntil = {};

  /// 시도를 다 쓰면 판이 닫혀 있는 시간.
  static const cooldown = Duration(minutes: 2);

  /// 완벽 기록의 뜻이 바뀔 때마다 올린다. 기기의 값('v2.gradeVersion')이 이보다 작으면 예전 뜻의 완벽 기록을 버린다.
  /// 2까지는 "첫 해방에 푼 판"이었다. 올릴 때는 [_backupVersion]도 함께 올린다 (안 올리면 서버의 예전 완벽이 되돌아온다).
  static const _gradeVersion = 3;

  /// 서버 백업 문서의 버전. 1의 perfect 는 예전 뜻이라 합치지 않는다.
  static const _backupVersion = 2;

  /// 등급 판의 키. 완벽 기록은 이 판들에만 붙는다.
  static final Set<String> _gradeKeys = {
    for (final s in campaign)
      if (s.gradeMax > 0) s.key,
  };

  final List<String> seenCards = [];

  /// 판별 힌트 사용 횟수 (나중에 토큰·광고 제한을 붙일 자리. 지금은 기록만 한다).
  final Map<String, int> hintUses = {};
  bool titleSeen = false;
  bool soundOn = true;
  bool hapticsOn = true;

  /// 소리 크기 0~1 (소리 켬/끔과 별개).
  double volume = 1.0;

  /// 개발자 옵션: 해금 조건을 무시하고 모든 유물·면·판을 연다 (클리어로 기록하지는 않는다).
  bool devUnlockAll = false;

  /// 마지막으로 플레이한 캠페인 판 (이어 하기용).
  int lastStage = 0;

  /// 오늘의 봉인: 마지막으로 푼 날짜 번호(levels/daily.dart)와 그날 앞에서부터 푼 판 수.
  int _dailyDay = -1, _dailyCleared = 0;

  /// 서버 백업: 진행이 바뀐 뒤 아직 올리지 못했으면 true. 기기에 저장해 두고 다음 실행에 이어서 올린다.
  bool backupDirty = false;

  /// 진행이 바뀔 때마다 1씩 오른다. 올리는 도중에 또 바뀌었는지 가리는 데 쓴다.
  int backupRev = 0;

  /// 백업에 올라가는 진행 기록이 바뀔 때마다 불린다.
  VoidCallback? onProgressChanged;

  Future<void> init() async {
    final p = _prefs = await SharedPreferences.getInstance();
    _cleared.addAll(p.getStringList('v2.cleared') ?? const []);
    if ((p.getInt('v2.gradeVersion') ?? 0) < _gradeVersion) {
      // 예전 뜻의 완벽 기록은 버린다. 올릴 것으로 치지는 않는다 (새 기기에서 서버 기록을 받는 길을 막지 않게)
      await p.remove('v2.perfect');
      await p.setInt('v2.gradeVersion', _gradeVersion);
    }
    // 등급 판의 키만 받는다 (다시 구워 등급 판에서 빠진 판, 예전 빌드가 쓴 기록을 거른다)
    _perfect.addAll((p.getStringList('v2.perfect') ?? const []).where(_gradeKeys.contains));
    _exactHint.addAll(p.getStringList('v2.exactHint') ?? const []);
    _fails.addAll(_readMap(p.getStringList('v2.fails')));
    _attemptsUsed.addAll(_readMap(p.getStringList('v2.attempts')));
    _lockedUntil.addAll(_readMap(p.getStringList('v2.locks')));
    seenCards.addAll(p.getStringList('v2.seen') ?? const []);
    for (final e in p.getStringList('v2.hints') ?? const <String>[]) {
      final i = e.lastIndexOf(':');
      if (i > 0) hintUses[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    titleSeen = p.getBool('v2.titleSeen') ?? false;
    soundOn = p.getBool('soundOn') ?? true;
    hapticsOn = p.getBool('hapticsOn') ?? true;
    volume = (p.getDouble('volume') ?? 1.0).clamp(0.0, 1.0);
    // 개발자 옵션이 없는 빌드에서는 저장된 값이 있어도 읽지 않는다 (웹에서는 저장소를 직접 고칠 수 있다)
    devUnlockAll = devToolsEnabled && (p.getBool('devUnlockAll') ?? false);
    lastStage = (p.getInt('v2.lastStage') ?? 0).clamp(0, campaign.length - 1).toInt();
    _dailyDay = p.getInt('v2.daily.day') ?? -1;
    _dailyCleared = p.getInt('v2.daily.cleared') ?? 0;
    backupDirty = p.getBool('v2.backup.dirty') ?? false;

    _applySettings();
  }

  void _applySettings() {
    Sfx.soundOn = soundOn;
    Sfx.hapticsOn = hapticsOn;
    Sfx.volume = volume;
  }

  static Map<String, int> _readMap(List<String>? list) {
    final out = <String, int>{};
    for (final e in list ?? const <String>[]) {
      final i = e.lastIndexOf(':');
      if (i > 0) out[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    return out;
  }

  void _saveMap(String key, Map<String, int> m) => _prefs?.setStringList(key, [for (final e in m.entries) '${e.key}:${e.value}']);

  // ── 진행 ──
  bool isCleared(StageRef s) => _cleared.contains(s.key);
  bool isPerfect(StageRef s) => _perfect.contains(s.key);

  /// 판을 풀었다. [perfect]는 등급 판에서만 기록한다 (본편에는 완벽이 없다).
  void markCleared(StageRef s, {required bool perfect}) {
    var changed = _cleared.add(s.key);
    if (perfect && s.gradeMax > 0) changed = _perfect.add(s.key) || changed;
    // 풀었으니 힌트를 본 표시와 시도 묶음, 잠금은 지운다
    if (_exactHint.remove(s.key)) _prefs?.setStringList('v2.exactHint', _exactHint.toList());
    _attemptsUsed.remove(s.key);
    _lockedUntil.remove(s.key);
    _saveMap('v2.attempts', _attemptsUsed);
    _saveMap('v2.locks', _lockedUntil);
    if (!changed) return;
    _prefs?.setStringList('v2.cleared', _cleared.toList());
    _prefs?.setStringList('v2.perfect', _perfect.toList());
    _touch();
    notifyListeners();
  }

  // ── 실패와 시도 ──
  /// 판에 주어지는 시도 수. 도입 판과 오늘의 봉인은 무제한(0).
  static int attemptsMax(StageRef s) => s.daily || s.phase == Phase.intro ? 0 : (s.phase == Phase.deep ? 4 : 3);

  int failsOf(StageRef s) => _fails[s.key] ?? 0;

  /// 닫힌 판이면 열리는 시각, 아니면 null. 지난 잠금은 지운다.
  DateTime? lockedUntil(StageRef s) {
    final t = _lockedUntil[s.key];
    if (t == null) return null;
    if (t <= DateTime.now().millisecondsSinceEpoch) {
      _lockedUntil.remove(s.key);
      _attemptsUsed.remove(s.key);
      _saveMap('v2.locks', _lockedUntil);
      _saveMap('v2.attempts', _attemptsUsed);
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(t);
  }

  bool isLocked(StageRef s) => devUnlockAll ? false : lockedUntil(s) != null;

  /// 남은 시도 수 (무제한이면 -1).
  int attemptsLeft(StageRef s) {
    final max = attemptsMax(s);
    if (max == 0) return -1;
    lockedUntil(s); // 지난 잠금이면 시도 묶음이 초기화된다
    return (max - (_attemptsUsed[s.key] ?? 0)).clamp(0, max).toInt();
  }

  /// 실패를 기록한다. 시도를 다 써서 판이 닫혔으면 true.
  bool recordFail(StageRef s) {
    _fails[s.key] = (_fails[s.key] ?? 0) + 1;
    _saveMap('v2.fails', _fails);
    _touch();
    final max = attemptsMax(s);
    if (max == 0) return false;
    final used = (_attemptsUsed[s.key] ?? 0) + 1;
    _attemptsUsed[s.key] = used;
    _saveMap('v2.attempts', _attemptsUsed);
    if (used >= max) {
      _lockedUntil[s.key] = DateTime.now().add(cooldown).millisecondsSinceEpoch;
      _saveMap('v2.locks', _lockedUntil);
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  /// 닫힌 판을 바로 연다 (토큰·광고 보상 자리. 지금은 무료).
  void unlockNow(StageRef s) {
    _lockedUntil.remove(s.key);
    _attemptsUsed.remove(s.key);
    _saveMap('v2.locks', _lockedUntil);
    _saveMap('v2.attempts', _attemptsUsed);
    notifyListeners();
  }

  /// 유물 해금: 첫 유물은 항상, 그 뒤는 앞 유물을 약 80% 풀면 열린다 (본편이든 심화 해독이든 상관없다).
  bool chapterUnlocked(int chapterId) => devUnlockAll || _chapterEarned(chapterId);

  /// 개발자 옵션과 무관하게 진행으로 열렸는가.
  bool _chapterEarned(int chapterId) => chapterId <= chapters.first.id || clearedIn(chapterId - 1) >= unlockNeed(chapterId - 1);

  /// 이 유물이 다음 유물을 열 만큼 풀렸는가.
  bool chapterOpened(int chapterId) => clearedIn(chapterId) >= unlockNeed(chapterId);

  /// 뒷면에 쓰이는 개념(정화 룬)을 가르치는 유물들을 해금 기준만큼 풀었는가.
  bool get erodeConceptsOpened => erodePrereqChapters.every((id) => _chapterEarned(id) && chapterOpened(id));

  /// 뒷면(침식) 해금: 그 유물의 앞면을 해금 기준만큼 풀었고, 개념 유물도 풀었을 때.
  bool faceUnlocked(int chapterId, Face face) =>
      devUnlockAll || (face == Face.front ? chapterUnlocked(chapterId) : _erodeEarned(chapterId));

  bool _erodeEarned(int chapterId) => hasErodeFace(chapterId) && chapterOpened(chapterId) && erodeConceptsOpened;

  // ── 뒷면(침식) 안내: 한 번씩만 보여 주고 seen에 기록한다 ──
  /// 뒷면이 처음 열리는 순간의 연출 (유물 선택 화면).
  static const seenErodeReveal = 'erode-reveal';

  /// 회로 화면에서 뒷면 조각을 누르는 시연. 플레이어가 직접 눌러 면을 뒤집으면 기록한다.
  static const seenErodeToken = 'erode-token';

  /// 첫 뒷면 판에서 붉은 선·정화 룬 규칙 카드를 다시 보여 줌.
  static const seenErodeFirst = 'erode-first';

  /// 열린 순간을 아직 보여 주지 않은 뒷면들 (유물 순서). 개발자 옵션으로 연 것은 치지 않는다.
  /// 뒷면은 정화 룬 유물(VII)을 80% 푸는 순간 I~VI가 함께 열리므로, 대개 여섯 개가 한꺼번에 들어 있다.
  /// 판을 푼 순간이 아니라 상태로 판정해서, 이미 조건을 넘긴 기록으로 앱을 열어도 한 번 보여 준다.
  List<int> get erodeRevealPending =>
      hasSeen(seenErodeReveal) ? const [] : [for (final c in chapters) if (_erodeEarned(c.id)) c.id];

  /// 판 해금. 본편: 유물·면의 첫 판이거나 바로 앞 본편 판을 풀었을 때.
  /// 심화 해독: 갈라져 나오는 본편 판([deepAnchor])을 풀었을 때.
  bool stageUnlocked(int index) {
    if (devUnlockAll) return true;
    final s = campaign[index];
    if (!faceUnlocked(s.chapter.id, s.face)) return false;
    if (s.stageIndex == 0 || isCleared(s)) return true;
    if (s.phase == Phase.deep) {
      final (_, deep) = chapterTracks(s.chapter.id, s.face);
      final anchor = deepAnchor(s.chapter.id, deep.indexOf(index), s.face);
      return anchor >= 0 && isCleared(campaign[anchor]);
    }
    return isCleared(campaign[index - 1]);
  }

  int clearedIn(int chapterId, [Face face = Face.front]) {
    final (a, b) = chapterRange(chapterId, face);
    var n = 0;
    for (var i = a; i < b; i++) {
      if (isCleared(campaign[i])) n++;
    }
    return n;
  }

  /// 그 유물의 등급 판 중 완벽인 수.
  int fullIn(int chapterId) => gradeStages(chapterId).where((i) => isPerfect(campaign[i])).length;

  /// 그 유물의 등급 판 수.
  int gradeTotal(int chapterId) => gradeStages(chapterId).length;

  /// 유물에서 다음에 풀 자리: 본편의 아직 안 푼 첫 판, 본편을 다 풀었으면 열린 심화 해독, 그것도 없으면 첫 판.
  int resumeIndex(int chapterId, [Face face = Face.front]) {
    final (main, deep) = chapterTracks(chapterId, face);
    for (final i in [...main, ...deep]) {
      if (!isCleared(campaign[i]) && stageUnlocked(i)) return i;
    }
    return main.isEmpty ? chapterRange(chapterId, face).$1 : main.first;
  }

  /// 마지막 유물까지 해금 기준만큼 풀었는가.
  bool get campaignDone => chapterUnlocked(chapters.last.id) && chapterOpened(chapters.last.id);

  // ── 오늘의 봉인 ──
  /// 오늘의 봉인은 캠페인을 마치면 타이틀에 열린다.
  bool get dailyUnlocked => devUnlockAll || campaignDone;

  /// [day]에 앞에서부터 푼 판 수. 날이 바뀌면 0부터다.
  int dailyCleared(int day) => day == _dailyDay ? _dailyCleared : 0;

  /// [day]의 [index]번째 판을 풀었다.
  void markDailyCleared(int day, int index) {
    if (day == _dailyDay && index < _dailyCleared) return;
    _dailyDay = day;
    _dailyCleared = index + 1;
    _prefs?.setInt('v2.daily.day', day);
    _prefs?.setInt('v2.daily.cleared', _dailyCleared);
    _touch();
    notifyListeners();
  }

  void setLastStage(int index) {
    if (index == lastStage || index >= campaign.length) return;
    lastStage = index;
    _prefs?.setInt('v2.lastStage', index);
  }

  // ── 힌트 ──
  /// 이 판에서 3단계 힌트를 봤고 그 뒤로 아직 풀지 않았는가.
  bool sawExactHint(StageRef s) => _exactHint.contains(s.key);

  void markExactHint(StageRef s) {
    if (_exactHint.add(s.key)) _prefs?.setStringList('v2.exactHint', _exactHint.toList());
  }

  void addHintUse(String key) {
    hintUses[key] = (hintUses[key] ?? 0) + 1;
    _saveMap('v2.hints', hintUses);
    _touch();
  }

  int get totalHintUses => hintUses.values.fold(0, (a, b) => a + b);

  // ── 설명 카드 ──
  bool hasSeen(String id) => seenCards.contains(id);

  void _unsee(Iterable<String> ids) {
    seenCards.removeWhere(ids.contains);
    _prefs?.setStringList('v2.seen', seenCards);
    _touch();
  }

  void markSeen(String id) {
    if (seenCards.contains(id)) return;
    seenCards.add(id);
    _prefs?.setStringList('v2.seen', seenCards);
    _touch();
  }

  // ── 타이틀 · 설정 ──
  void markTitleSeen() {
    if (titleSeen) return;
    titleSeen = true;
    _prefs?.setBool('v2.titleSeen', true);
    _touch();
  }

  void setSound(bool v) {
    soundOn = v;
    _prefs?.setBool('soundOn', v);
    _applySettings();
    notifyListeners();
  }

  void setVolume(double v) {
    volume = v.clamp(0.0, 1.0);
    _prefs?.setDouble('volume', volume);
    _applySettings();
    notifyListeners();
  }

  void setHaptics(bool v) {
    hapticsOn = v;
    _prefs?.setBool('hapticsOn', v);
    _applySettings();
    notifyListeners();
  }

  // ── 개발자 옵션 ──
  void setDevUnlockAll(bool v) {
    devUnlockAll = v;
    _prefs?.setBool('devUnlockAll', v);
    notifyListeners();
  }

  /// 유물·면의 판을 [count]개(앞에서부터)만큼 클리어로 기록한다. 해금 흐름을 시험할 때 쓴다.
  void devMarkCleared(int chapterId, Face face, int count) {
    final (a, b) = chapterRange(chapterId, face);
    for (var i = a; i < a + count && i < b; i++) {
      _cleared.add(campaign[i].key);
    }
    _prefs?.setStringList('v2.cleared', _cleared.toList());
    _touch();
    notifyListeners();
  }

  /// 유물·면의 클리어·완벽 기록과, 뒷면 안내를 본 기록을 지운다 (뒷면 안내를 다시 확인할 수 있게).
  void devClearChapter(int chapterId, Face face) {
    _unsee(const [seenErodeReveal, seenErodeToken, seenErodeFirst]);
    final (a, b) = chapterRange(chapterId, face);
    for (var i = a; i < b; i++) {
      final k = campaign[i].key;
      _cleared.remove(k);
      _perfect.remove(k);
      _exactHint.remove(k);
      _fails.remove(k);
      _attemptsUsed.remove(k);
      _lockedUntil.remove(k);
    }
    _prefs?.setStringList('v2.cleared', _cleared.toList());
    _prefs?.setStringList('v2.perfect', _perfect.toList());
    _prefs?.setStringList('v2.exactHint', _exactHint.toList());
    _saveMap('v2.fails', _fails);
    _saveMap('v2.attempts', _attemptsUsed);
    _saveMap('v2.locks', _lockedUntil);
    _touch();
    notifyListeners();
  }

  /// 진행·본 카드를 지운다. 설정은 남긴다. 타이틀은 이미 봤으므로 콜드 오픈은 다시 하지 않는다.
  /// 서버 사본도 다음 백업 때 지운 상태로 덮인다.
  Future<void> resetProgress() async {
    _cleared.clear();
    _perfect.clear();
    _exactHint.clear();
    _fails.clear();
    _attemptsUsed.clear();
    _lockedUntil.clear();
    seenCards.clear();
    hintUses.clear();
    lastStage = 0;
    _dailyDay = -1;
    _dailyCleared = 0;
    final p = _prefs;
    if (p != null) {
      await p.remove('v2.cleared');
      await p.remove('v2.perfect');
      await p.remove('v2.exactHint');
      await p.remove('v2.fails');
      await p.remove('v2.attempts');
      await p.remove('v2.locks');
      await p.remove('v2.seen');
      await p.remove('v2.hints');
      await p.remove('v2.lastStage');
      await p.remove('v2.daily.day');
      await p.remove('v2.daily.cleared');
    }
    _touch();
    notifyListeners();
  }

  // ── 서버 백업 ──
  void _touch() {
    backupRev++;
    if (!backupDirty) {
      backupDirty = true;
      _prefs?.setBool('v2.backup.dirty', true);
    }
    onProgressChanged?.call();
  }

  /// [rev] 시점의 기록을 서버에 올렸다. 그 뒤로 바뀐 것이 없을 때만 '올림'으로 친다.
  void markBackupSaved(int rev) {
    if (rev != backupRev || !backupDirty) return;
    backupDirty = false;
    _prefs?.setBool('v2.backup.dirty', false);
  }

  /// 서버에 올리는 진행 기록. 시도·잠금·마지막 판·설정은 기기에만 둔다.
  Map<String, Object?> exportBackup() => {
        'v': _backupVersion,
        'cleared': _cleared.toList()..sort(),
        'perfect': _perfect.toList()..sort(),
        'seen': [...seenCards],
        'hints': {...hintUses},
        'fails': {..._fails},
        'titleSeen': titleSeen,
        'dailyDay': _dailyDay,
        'dailyCleared': _dailyCleared,
      };

  /// 서버 기록을 기기 기록에 합친다. 줄어드는 것은 없다(목록은 합집합, 횟수는 큰 값, 오늘의 봉인은 늦은 날).
  /// 모르는 값·형이 다른 값은 건너뛴다. 기기 기록이 바뀌었으면 true.
  /// 완벽은 버전 2 문서에서만, 등급 판의 것만 받는다 (버전 1의 완벽은 예전 뜻이다).
  bool mergeBackup(Map<String, Object?> data) {
    Iterable<String> strings(Object? v) => v is List ? v.whereType<String>() : const <String>[];
    Map<String, int> counts(Object? v) => {
          if (v is Map)
            for (final e in v.entries)
              if (e.key is String && e.value is num) e.key as String: (e.value as num).toInt(),
        };
    bool raise(Map<String, int> into, Map<String, int> from) {
      var c = false;
      from.forEach((k, n) {
        if (n > (into[k] ?? 0)) {
          into[k] = n;
          c = true;
        }
      });
      return c;
    }

    var changed = false;
    for (final k in strings(data['cleared'])) {
      changed = _cleared.add(k) || changed;
    }
    if (data['v'] == _backupVersion) {
      for (final k in strings(data['perfect'])) {
        if (_gradeKeys.contains(k)) changed = _perfect.add(k) || changed;
      }
    }
    for (final k in strings(data['seen'])) {
      if (!seenCards.contains(k)) {
        seenCards.add(k);
        changed = true;
      }
    }
    changed = raise(hintUses, counts(data['hints'])) || changed;
    changed = raise(_fails, counts(data['fails'])) || changed;
    if (data['titleSeen'] == true && !titleSeen) {
      titleSeen = true;
      changed = true;
    }
    final day = data['dailyDay'], n = data['dailyCleared'];
    if (day is num && n is num) {
      final d = day.toInt(), c = n.toInt();
      if (d > _dailyDay || (d == _dailyDay && c > _dailyCleared)) {
        _dailyDay = d;
        _dailyCleared = c;
        changed = true;
      }
    }
    if (!changed) return false;

    final p = _prefs;
    p?.setStringList('v2.cleared', _cleared.toList());
    p?.setStringList('v2.perfect', _perfect.toList());
    p?.setStringList('v2.seen', seenCards);
    _saveMap('v2.hints', hintUses);
    _saveMap('v2.fails', _fails);
    p?.setBool('v2.titleSeen', titleSeen);
    p?.setInt('v2.daily.day', _dailyDay);
    p?.setInt('v2.daily.cleared', _dailyCleared);
    notifyListeners();
    return true;
  }
}
