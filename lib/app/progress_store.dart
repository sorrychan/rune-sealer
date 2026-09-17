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

  /// 유물 해금: 첫 유물은 항상, 그 뒤는 앞 유물의 마무리 판을 깨면 열린다.
  bool chapterUnlocked(int chapterId) {
    if (chapterId <= chapters.first.id) return true;
    return isCleared(campaign[finaleIndex(chapterId - 1)]);
  }

  /// 판 해금: 유물이 열려 있고, 유물의 첫 판이거나 바로 앞 판을 깼을 때.
  /// 시련은 마무리 판을 깨면 셋 다 열린다.
  bool stageUnlocked(int index) {
    final s = campaign[index];
    if (!chapterUnlocked(s.chapter.id)) return false;
    if (s.stageIndex == 0 || isCleared(s)) return true;
    if (s.phase == Phase.trial) return isCleared(campaign[finaleIndex(s.chapter.id)]);
    return isCleared(campaign[index - 1]);
  }

  int clearedIn(int chapterId) {
    final (a, b) = chapterRange(chapterId);
    var n = 0;
    for (var i = a; i < b; i++) {
      if (isCleared(campaign[i])) n++;
    }
    return n;
  }

  int perfectIn(int chapterId) {
    final (a, b) = chapterRange(chapterId);
    var n = 0;
    for (var i = a; i < b; i++) {
      if (isPerfect(campaign[i])) n++;
    }
    return n;
  }

  /// 유물에 들어갈 때 설 자리: 아직 안 깬 첫 판. 다 깼으면 첫 판.
  int resumeIndex(int chapterId) {
    final (a, b) = chapterRange(chapterId);
    for (var i = a; i < b; i++) {
      if (!isCleared(campaign[i]) && stageUnlocked(i)) return i;
    }
    return a;
  }

  /// 모든 유물의 마무리 판을 깼는가 (데일리 개방 조건).
  bool get campaignDone => isCleared(campaign[finaleIndex(chapters.last.id)]);

  void setLastStage(int index) {
    if (index == lastStage || index >= campaign.length) return;
    lastStage = index;
    _prefs?.setInt('lastStage', index);
  }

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
    lastStage = 0;
    final p = _prefs;
    if (p != null) {
      await p.remove('cleared');
      await p.remove('perfect');
      await p.remove('seen');
      await p.remove('lastStage');
    }
    notifyListeners();
  }
}
