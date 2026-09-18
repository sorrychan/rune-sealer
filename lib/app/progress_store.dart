/// 기기에 저장되는 모든 것: 판별 클리어 기록, 본 설명 카드, 설정.
/// 화면과 GameController는 이 클래스를 통해서만 저장소를 건드린다.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/level.dart';
import '../game/sfx.dart';
import '../levels/campaign.dart';

class ProgressStore extends ChangeNotifier {
  SharedPreferences? _prefs;

  final Set<String> _cleared = {};
  final Set<String> _perfect = {};

  /// 깔끔 해독: 실패 2회 이하로 푼 판 (완벽은 실패 0·다시 하기 0·힌트 0).
  final Set<String> _clean = {};

  /// 판별 누적 실패 수와, 이번 시도 묶음에서 쓴 시도 수, 닫힌 판의 열리는 시각(ms).
  final Map<String, int> _fails = {}, _attemptsUsed = {}, _lockedUntil = {};

  /// 시도를 다 쓰면 판이 닫혀 있는 시간.
  static const cooldown = Duration(minutes: 3);

  /// 깔끔 해독으로 치는 실패 상한.
  static const cleanMaxFails = 2;
  final List<String> seenCards = [];

  /// 판별 힌트 사용 횟수 (나중에 토큰·광고 제한을 붙일 자리. 지금은 기록만 한다).
  final Map<String, int> hintUses = {};
  bool titleSeen = false;
  bool soundOn = true;
  bool hapticsOn = true;

  /// 개발자 옵션: 해금 조건을 무시하고 모든 유물·면·판을 연다 (클리어로 기록하지는 않는다).
  bool devUnlockAll = false;

  /// 마지막으로 플레이한 캠페인 판 (이어 하기용).
  int lastStage = 0;

  Future<void> init() async {
    final p = _prefs = await SharedPreferences.getInstance();
    _cleared.addAll(p.getStringList('cleared') ?? const []);
    _perfect.addAll(p.getStringList('perfect') ?? const []);
    _clean.addAll(p.getStringList('clean') ?? const []);
    _fails.addAll(_readMap(p.getStringList('fails')));
    _attemptsUsed.addAll(_readMap(p.getStringList('attempts')));
    _lockedUntil.addAll(_readMap(p.getStringList('locks')));
    seenCards.addAll(p.getStringList('seen') ?? const []);
    for (final e in p.getStringList('hints') ?? const <String>[]) {
      final i = e.lastIndexOf(':');
      if (i > 0) hintUses[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    titleSeen = p.getBool('titleSeen') ?? false;
    soundOn = p.getBool('soundOn') ?? true;
    hapticsOn = p.getBool('hapticsOn') ?? true;
    devUnlockAll = p.getBool('devUnlockAll') ?? false;
    lastStage = (p.getInt('lastStage') ?? 0).clamp(0, campaign.length - 1).toInt();

    // 판별 기록 이전 버전의 키('stage', 'maxStage')는 번호 체계가 달라 옮기지 않고 지운다.
    if (p.containsKey('maxStage') || p.containsKey('stage')) {
      await p.remove('maxStage');
      await p.remove('stage');
    }
    _applySettings();
  }

  void _applySettings() {
    Sfx.soundOn = soundOn;
    Sfx.hapticsOn = hapticsOn;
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
  bool isClean(StageRef s) => _clean.contains(s.key);

  void markCleared(StageRef s, {required bool perfect}) {
    var changed = _cleared.add(s.key);
    if (perfect) changed = _perfect.add(s.key) || changed;
    if ((_fails[s.key] ?? 0) <= cleanMaxFails) changed = _clean.add(s.key) || changed;
    // 풀었으니 시도 묶음과 잠금은 지운다
    _attemptsUsed.remove(s.key);
    _lockedUntil.remove(s.key);
    _saveMap('attempts', _attemptsUsed);
    _saveMap('locks', _lockedUntil);
    if (!changed) return;
    _prefs?.setStringList('cleared', _cleared.toList());
    _prefs?.setStringList('perfect', _perfect.toList());
    _prefs?.setStringList('clean', _clean.toList());
    notifyListeners();
  }

  // ── 실패와 시도 ──
  /// 판에 주어지는 시도 수. 도입 판은 무제한(0).
  static int attemptsMax(StageRef s) => s.phase == Phase.intro ? 0 : (s.phase == Phase.deep ? 4 : 3);

  int failsOf(StageRef s) => _fails[s.key] ?? 0;

  /// 닫힌 판이면 열리는 시각, 아니면 null. 지난 잠금은 지운다.
  DateTime? lockedUntil(StageRef s) {
    final t = _lockedUntil[s.key];
    if (t == null) return null;
    if (t <= DateTime.now().millisecondsSinceEpoch) {
      _lockedUntil.remove(s.key);
      _attemptsUsed.remove(s.key);
      _saveMap('locks', _lockedUntil);
      _saveMap('attempts', _attemptsUsed);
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
    _saveMap('fails', _fails);
    final max = attemptsMax(s);
    if (max == 0) return false;
    final used = (_attemptsUsed[s.key] ?? 0) + 1;
    _attemptsUsed[s.key] = used;
    _saveMap('attempts', _attemptsUsed);
    if (used >= max) {
      _lockedUntil[s.key] = DateTime.now().add(cooldown).millisecondsSinceEpoch;
      _saveMap('locks', _lockedUntil);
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
    _saveMap('locks', _lockedUntil);
    _saveMap('attempts', _attemptsUsed);
    notifyListeners();
  }

  /// 유물 해금: 첫 유물은 항상, 그 뒤는 앞 유물을 약 80% 풀면 열린다 (본편이든 심화 해독이든 상관없다).
  bool chapterUnlocked(int chapterId) {
    if (devUnlockAll || chapterId <= chapters.first.id) return true;
    return clearedIn(chapterId - 1) >= unlockNeed(chapterId - 1);
  }

  /// 이 유물이 다음 유물을 열 만큼 풀렸는가.
  bool chapterOpened(int chapterId) => clearedIn(chapterId) >= unlockNeed(chapterId);

  /// 뒷면에 쓰이는 개념(정화 룬)을 가르치는 유물들을 해금 기준만큼 풀었는가.
  bool get erodeConceptsOpened => erodePrereqChapters.every((id) => chapterUnlocked(id) && chapterOpened(id));

  /// 뒷면(침식) 해금: 그 유물의 앞면을 해금 기준만큼 풀었고, 개념 유물도 풀었을 때.
  bool faceUnlocked(int chapterId, Face face) =>
      devUnlockAll || (face == Face.front ? chapterUnlocked(chapterId) : chapterOpened(chapterId) && erodeConceptsOpened);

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

  int perfectIn(int chapterId, [Face face = Face.front]) {
    final (a, b) = chapterRange(chapterId, face);
    var n = 0;
    for (var i = a; i < b; i++) {
      if (isPerfect(campaign[i])) n++;
    }
    return n;
  }

  /// 유물에서 다음에 풀 자리: 본편의 아직 안 푼 첫 판, 본편을 다 풀었으면 열린 심화 해독, 그것도 없으면 첫 판.
  int resumeIndex(int chapterId, [Face face = Face.front]) {
    final (main, deep) = chapterTracks(chapterId, face);
    for (final i in [...main, ...deep]) {
      if (!isCleared(campaign[i]) && stageUnlocked(i)) return i;
    }
    return main.isEmpty ? chapterRange(chapterId, face).$1 : main.first;
  }

  /// 마지막 유물까지 해금 기준만큼 풀었는가 (데일리 개방 조건).
  bool get campaignDone => chapterUnlocked(chapters.last.id) && chapterOpened(chapters.last.id);

  void setLastStage(int index) {
    if (index == lastStage || index >= campaign.length) return;
    lastStage = index;
    _prefs?.setInt('lastStage', index);
  }

  // ── 힌트 ──
  void addHintUse(String key) {
    hintUses[key] = (hintUses[key] ?? 0) + 1;
    _prefs?.setStringList('hints', [for (final e in hintUses.entries) '${e.key}:${e.value}']);
  }

  int get totalHintUses => hintUses.values.fold(0, (a, b) => a + b);

  // ── 설명 카드 ──
  bool hasSeen(String id) => seenCards.contains(id);

  void markSeen(String id) {
    if (seenCards.contains(id)) return;
    seenCards.add(id);
    _prefs?.setStringList('seen', seenCards);
  }

  // ── 타이틀 · 설정 ──
  void markTitleSeen() {
    if (titleSeen) return;
    titleSeen = true;
    _prefs?.setBool('titleSeen', true);
  }

  void setSound(bool v) {
    soundOn = v;
    _prefs?.setBool('soundOn', v);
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
    _prefs?.setStringList('cleared', _cleared.toList());
    notifyListeners();
  }

  /// 유물·면의 클리어·완벽 기록만 지운다.
  void devClearChapter(int chapterId, Face face) {
    final (a, b) = chapterRange(chapterId, face);
    for (var i = a; i < b; i++) {
      final k = campaign[i].key;
      _cleared.remove(k);
      _perfect.remove(k);
      _clean.remove(k);
      _fails.remove(k);
      _attemptsUsed.remove(k);
      _lockedUntil.remove(k);
    }
    _prefs?.setStringList('cleared', _cleared.toList());
    _prefs?.setStringList('perfect', _perfect.toList());
    _prefs?.setStringList('clean', _clean.toList());
    _saveMap('fails', _fails);
    _saveMap('attempts', _attemptsUsed);
    _saveMap('locks', _lockedUntil);
    notifyListeners();
  }

  /// 진행·본 카드를 지운다. 설정은 남긴다. 타이틀은 이미 봤으므로 콜드 오픈은 다시 하지 않는다.
  Future<void> resetProgress() async {
    _cleared.clear();
    _perfect.clear();
    _clean.clear();
    _fails.clear();
    _attemptsUsed.clear();
    _lockedUntil.clear();
    seenCards.clear();
    hintUses.clear();
    lastStage = 0;
    final p = _prefs;
    if (p != null) {
      await p.remove('cleared');
      await p.remove('perfect');
      await p.remove('clean');
      await p.remove('fails');
      await p.remove('attempts');
      await p.remove('locks');
      await p.remove('seen');
      await p.remove('hints');
      await p.remove('lastStage');
    }
    notifyListeners();
  }
}
