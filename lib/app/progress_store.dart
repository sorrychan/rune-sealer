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
  final List<String> seenCards = [];

  /// 판별 힌트 사용 횟수 (나중에 토큰·광고 제한을 붙일 자리. 지금은 기록만 한다).
  final Map<String, int> hintUses = {};
  bool titleSeen = false;
  bool soundOn = true;
  bool hapticsOn = true;

  /// 마지막으로 플레이한 캠페인 판 (이어 하기용).
  int lastStage = 0;

  Future<void> init() async {
    final p = _prefs = await SharedPreferences.getInstance();
    _cleared.addAll(p.getStringList('cleared') ?? const []);
    _perfect.addAll(p.getStringList('perfect') ?? const []);
    seenCards.addAll(p.getStringList('seen') ?? const []);
    for (final e in p.getStringList('hints') ?? const <String>[]) {
      final i = e.lastIndexOf(':');
      if (i > 0) hintUses[e.substring(0, i)] = int.tryParse(e.substring(i + 1)) ?? 0;
    }
    titleSeen = p.getBool('titleSeen') ?? false;
    soundOn = p.getBool('soundOn') ?? true;
    hapticsOn = p.getBool('hapticsOn') ?? true;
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

  // ── 진행 ──
  bool isCleared(StageRef s) => _cleared.contains(s.key);
  bool isPerfect(StageRef s) => _perfect.contains(s.key);

  void markCleared(StageRef s, {required bool perfect}) {
    var changed = _cleared.add(s.key);
    if (perfect) changed = _perfect.add(s.key) || changed;
    if (!changed) return;
    _prefs?.setStringList('cleared', _cleared.toList());
    _prefs?.setStringList('perfect', _perfect.toList());
    notifyListeners();
  }

  /// 유물 해금: 첫 유물은 항상, 그 뒤는 앞 유물을 약 80% 풀면 열린다 (본편이든 심화 해독이든 상관없다).
  bool chapterUnlocked(int chapterId) {
    if (chapterId <= chapters.first.id) return true;
    return clearedIn(chapterId - 1) >= unlockNeed(chapterId - 1);
  }

  /// 이 유물이 다음 유물을 열 만큼 풀렸는가.
  bool chapterOpened(int chapterId) => clearedIn(chapterId) >= unlockNeed(chapterId);

  /// 뒷면에 쓰이는 개념(정화 룬)을 가르치는 유물들을 해금 기준만큼 풀었는가.
  bool get erodeConceptsOpened => erodePrereqChapters.every((id) => chapterUnlocked(id) && chapterOpened(id));

  /// 뒷면(침식) 해금: 그 유물의 앞면을 해금 기준만큼 풀었고, 개념 유물도 풀었을 때.
  bool faceUnlocked(int chapterId, Face face) =>
      face == Face.front ? chapterUnlocked(chapterId) : chapterOpened(chapterId) && erodeConceptsOpened;

  /// 판 해금. 본편: 유물·면의 첫 판이거나 바로 앞 본편 판을 풀었을 때.
  /// 심화 해독: 갈라져 나오는 본편 판([deepAnchor])을 풀었을 때.
  bool stageUnlocked(int index) {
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

  /// 진행·본 카드를 지운다. 설정은 남긴다. 타이틀은 이미 봤으므로 콜드 오픈은 다시 하지 않는다.
  Future<void> resetProgress() async {
    _cleared.clear();
    _perfect.clear();
    seenCards.clear();
    hintUses.clear();
    lastStage = 0;
    final p = _prefs;
    if (p != null) {
      await p.remove('cleared');
      await p.remove('perfect');
      await p.remove('seen');
      await p.remove('hints');
      await p.remove('lastStage');
    }
    notifyListeners();
  }
}
