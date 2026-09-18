/// 손맛 담당. 햅틱은 바로 동작하고, 사운드는 엔진을 붙일 자리만 잡아 둔다.
///
/// 웹 프로토타입은 WebAudio 오실레이터로 음을 합성했다. Flutter에서는
/// flutter_soloud(저지연) 또는 audioplayers 같은 패키지를 붙이고
/// [Sfx.tone]을 구현하면 된다. 연쇄가 이어질수록 음정이 올라가는 것이
/// 이 게임의 핵심 손맛이므로, 지연이 짧은 엔진을 권한다.
library;

import 'package:flutter/services.dart';

class Sfx {
  Sfx._();

  /// 설정 화면에서 바꾼다 (ProgressStore가 적용). 사운드 엔진을 붙일 때 [tone]에서 soundOn을 확인할 것.
  static bool soundOn = true;
  static bool hapticsOn = true;

  static void _h(Future<void> Function() f) {
    if (hapticsOn) f();
  }

  static const scale = <double>[392, 440, 523.25, 587.33, 659.25, 783.99, 880];

  /// [freq] Hz, [dur] 초. 사운드 엔진 연결 전까지는 아무것도 하지 않는다.
  static void tone(double freq, double dur, {double gain = 0.1}) {}

  static void chain(int step) {
    tone(scale[step.clamp(0, scale.length - 1)], 0.45);
    _h(HapticFeedback.lightImpact);
  }

  static void ring() {
    tone(262, 0.15, gain: 0.06);
    _h(HapticFeedback.selectionClick);
  }

  static void reseal() {
    tone(196, 0.3, gain: 0.07);
    _h(HapticFeedback.mediumImpact);
  }

  static void absorb() {
    tone(330, 0.25, gain: 0.06);
    _h(HapticFeedback.selectionClick);
  }

  static void deflect() => tone(700, 0.25, gain: 0.06);

  static void cut() {
    tone(1200, 0.16, gain: 0.05);
    _h(HapticFeedback.selectionClick);
  }

  static void denied() {
    tone(160, 0.1, gain: 0.04);
    _h(HapticFeedback.selectionClick);
  }

  static void fail() {
    tone(120, 0.5, gain: 0.05);
    _h(HapticFeedback.heavyImpact);
  }

  static void win() {
    for (var j = 0; j < 3; j++) {
      Future.delayed(Duration(milliseconds: j * 110), () => tone(scale[j * 2], 0.8, gain: 0.07));
    }
    _h(HapticFeedback.mediumImpact);
  }

  static void shell() {
    tone(988, 0.2, gain: 0.05);
    _h(HapticFeedback.lightImpact);
  }

  static void purify() {
    tone(1319, 0.35, gain: 0.06);
    _h(HapticFeedback.mediumImpact);
  }

  static void ui() => tone(600, 0.05, gain: 0.03);

  /// 닫힌 판을 길게 눌러 바로 열 때.
  static void unlock() {
    tone(784, 0.25, gain: 0.05);
    _h(HapticFeedback.mediumImpact);
  }
}
