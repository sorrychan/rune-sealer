/// 손맛 담당: 이벤트 이름으로 소리와 햅틱을 함께 낸다.
///
/// 소리 파일은 `assets/sfx/common/<event>_<nn>.wav`와 `assets/sfx/relic<N>/<event>_<nn>.wav`에서
/// 찾는다(ogg도 된다). 유물 전용 파일이 있으면 그걸, 없으면 common을 쓰고, 둘 다 없으면 조용히 넘어간다.
/// 같은 이벤트의 파일이 여러 개면(변형) 직전과 다른 것을 무작위로 고른다.
///
/// 연쇄음(chainStep)은 두 방식 중 하나:
/// - 음마다 파일: `chainStep_1`~`chainStep_5`(낮은 음 → 높은 음, 한 자리 숫자). 5음을 넘으면 한 옥타브 위로 재생.
/// - 한 파일: `chainStep_01`(두 자리 숫자, 변형 가능)을 5음 음계에 맞춰 재생 속도로 음높이를 바꾼다.
///   common 파일을 쓸 때는 유물마다 으뜸음을 옮긴다([relicTonic]). common 파일의 음은 [commonChainRoot].
/// 같은 폴더에 두 방식이 다 있으면 음마다 파일을 쓴다.
///
/// 앱에 싣는 것은 소리 파일이 아니라 그것들을 묶은 `assets/sfxpak/sfx.pak` 하나다([SfxPak]).
/// 소리 파일을 넣거나 바꾸면 `python3 tools/sfxpack.py`로 다시 묶는다. 묶음이 없으면 소리 없이 돈다.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

enum SfxEvent {
  press,
  sealBreak,
  chainStep,
  ringCrack,
  ringFinal,
  cut,
  shieldAbsorb,
  deflect,

  /// 굴절 힘이 봉인 룬에 고리를 씌우거나 깨진 룬을 다시 봉인했다 (소리 이벤트 표에는 없음).
  reseal,
  shellPick,
  shellPlace,
  shellAbsorb,
  purifierWalk,
  purifierBurst,
  purified,
  fail,
  clear,
  perfect,
  relicPiece,
  unlock,

  /// 뒷면이 처음 열리는 연출: 유물마다 붉은 고리가 그려질 때 (소리 이벤트 표에 추가).
  erodeRing,

  /// 뒷면이 처음 열리는 연출: 유물이 뒤집힐 때 unlock 위에 겹치는 낮은 드론 (소리 이벤트 표에 추가).
  erodeReveal,
  hint,
  ui,

  /// V2: 기원 룬이 해방되는 순간 (길게 누르기가 다 찼을 때). 이어서 첫 룬의 깨짐·연쇄음이 붙는다.
  release,

  /// V2: 점선을 이었다 / 되돌렸다.
  link,

  /// V2: 핵이 힘을 하나 받았다 (need 에 가까울수록 높게: step).
  coreFill,

  /// 할 수 없는 동작(끊기·잇기·껍데기 소진, 붉은 선, 잠긴 판) (소리 이벤트 표에는 없음).
  denied,
}

enum Haptic { none, selection, light, medium, heavy, success }

/// 이벤트별 햅틱 (SENSORY_PLAN.md의 소리 이벤트 표).
const sfxHaptic = <SfxEvent, Haptic>{
  SfxEvent.press: Haptic.none,
  SfxEvent.sealBreak: Haptic.light, // 연쇄의 첫 룬(직접 누른 룬)은 medium — Sfx.chainBreak
  SfxEvent.chainStep: Haptic.light,
  SfxEvent.ringCrack: Haptic.light,
  SfxEvent.ringFinal: Haptic.medium,
  SfxEvent.cut: Haptic.light,
  SfxEvent.shieldAbsorb: Haptic.medium,
  SfxEvent.deflect: Haptic.light,
  SfxEvent.reseal: Haptic.medium,
  SfxEvent.shellPick: Haptic.selection,
  SfxEvent.shellPlace: Haptic.light,
  SfxEvent.shellAbsorb: Haptic.light,
  SfxEvent.purifierWalk: Haptic.none,
  SfxEvent.purifierBurst: Haptic.medium,
  SfxEvent.purified: Haptic.light,
  SfxEvent.fail: Haptic.heavy,
  SfxEvent.clear: Haptic.success,
  SfxEvent.perfect: Haptic.none,
  SfxEvent.relicPiece: Haptic.medium,
  SfxEvent.unlock: Haptic.medium,
  SfxEvent.erodeRing: Haptic.light,
  SfxEvent.erodeReveal: Haptic.none,
  SfxEvent.hint: Haptic.none,
  SfxEvent.ui: Haptic.selection,
  SfxEvent.release: Haptic.medium,
  SfxEvent.link: Haptic.light,
  SfxEvent.coreFill: Haptic.light,
  SfxEvent.denied: Haptic.selection,
};

/// 이벤트별 재생 음량(0~1). 파일끼리 체감 음량을 맞춘 뒤 여기서 계열 간 균형만 잡는다.
const sfxGain = <SfxEvent, double>{
  SfxEvent.press: 0.6,
  SfxEvent.purifierWalk: 0.6,
  SfxEvent.ui: 0.5,
  SfxEvent.denied: 0.6,
};

/// 유물별 연쇄음 으뜸음 (C에서 반음 단위). I D · II A · III E · IV G · V C · VI F · VII B♭. 0 = 데일리 등.
/// V는 "높게"지만 재생 속도로 한 옥타브를 올리면 소리가 반으로 짧아져서 C 그대로 두고, 높이는 relic5 전용 파일에 맡긴다.
const relicTonic = <int, int>{1: 2, 2: -3, 3: 4, 4: -5, 5: 0, 6: 5, 7: -2};

/// common 연쇄음 파일(`common/chainStep_*`)이 녹음된 음 (C에서 반음 단위). 지금 파일은 D(2).
/// 파일을 바꾸면 여기도 바꾼다. 유물이 없는 판(데일리)은 파일의 음 그대로 울린다.
const commonChainRoot = 2;

/// 단조 5음을 쓰는 유물 (II 모르카의 가면). 침식 면은 모든 유물에서 단조.
const minorRelics = <int>{2};

/// 두 옥타브의 5음 음계 (반음 단위).
const majorPenta = <int>[0, 2, 4, 7, 9, 12, 14, 16, 19, 21];
const minorPenta = <int>[0, 3, 5, 7, 10, 12, 15, 17, 19, 22];

/// 연쇄음은 여기까지만 오른다(8번째 음 = 1.5옥타브 남짓). 그 뒤로는 같은 높이.
const maxChainStep = 7;

/// 재생할 파일 하나와 재생 속도(= 음높이 비율).
class SfxPick {
  final String path;
  final double speed;
  const SfxPick(this.path, [this.speed = 1]);

  @override
  String toString() => 'SfxPick($path, ${speed.toStringAsFixed(3)})';
}

/// 소리 파일 묶음(tools/sfxpack.py 가 만든다). 웹 빌드는 에셋을 주소가 있는 파일로 올리므로,
/// 원본을 그대로 싣지 않고 내용을 섞은 묶음 하나만 싣는다. 암호화가 아니라 링크로 내려받기를 막는 정도다.
///
/// 형식: "RSFX" + 버전(1) + 섞은 본문. 본문 = 색인 길이(u32 LE) + 색인(JSON `[[경로, 위치, 길이], ...]`) + 파일 내용들.
class SfxPak {
  SfxPak._();

  static const asset = 'assets/sfxpak/sfx.pak';
  static const _magic = [0x52, 0x53, 0x46, 0x58, 1]; // "RSFX", 버전 1
  static const _seed = 0x52554E45; // tools/sfxpack.py 의 SEED 와 같아야 한다

  /// 본문을 섞거나 되돌린다(같은 연산). [from]부터 끝까지 제자리에서 바꾼다.
  static void scramble(Uint8List bytes, [int from = 0]) {
    var x = _seed;
    for (var i = from; i < bytes.length; i++) {
      x ^= (x << 13) & 0xFFFFFFFF;
      x ^= x >> 17;
      x ^= (x << 5) & 0xFFFFFFFF;
      bytes[i] ^= x & 0xFF;
    }
  }

  /// 묶음을 풀어 경로 → 파일 내용. 형식이 다르면 [FormatException].
  static Map<String, Uint8List> decode(Uint8List pak) {
    final n = _magic.length;
    if (pak.length < n + 4) throw const FormatException('소리 묶음이 너무 짧다');
    for (var i = 0; i < n; i++) {
      if (pak[i] != _magic[i]) throw const FormatException('소리 묶음이 아니거나 버전이 다르다');
    }
    final body = Uint8List.fromList(pak); // 받은 버퍼는 건드리지 않는다
    scramble(body, n);
    final headLen = ByteData.sublistView(body).getUint32(n, Endian.little);
    final dataAt = n + 4 + headLen;
    if (dataAt > body.length) throw const FormatException('소리 묶음의 색인이 깨졌다');
    final index = jsonDecode(utf8.decode(Uint8List.sublistView(body, n + 4, dataAt))) as List;
    final out = <String, Uint8List>{};
    for (final e in index) {
      final row = e as List;
      final key = row[0] as String, at = row[1] as int, len = row[2] as int;
      if (at < 0 || len < 0 || dataAt + at + len > body.length) throw const FormatException('소리 묶음의 색인이 깨졌다');
      out[key] = Uint8List.sublistView(body, dataAt + at, dataAt + at + len);
    }
    return out;
  }
}

/// 에셋 목록에서 이벤트별 파일을 찾아 두는 표. 엔진과 무관한 순수 로직이라 테스트할 수 있다.
class SfxBank {
  /// 폴더('common', 'relic3') → 이벤트 → 변형 파일들.
  final Map<String, Map<SfxEvent, List<String>>> variants;

  /// 폴더 → chainStep_1~5 (다섯 개가 다 있을 때만).
  final Map<String, List<String>> notes;

  SfxBank._(this.variants, this.notes);

  /// 이름 규칙에 맞지 않아 쓰지 않는 파일 (`assets/sfx/` 아래의 .wav/.ogg 중).
  static Iterable<String> misnamed(Iterable<String> keys) {
    final events = {for (final e in SfxEvent.values) e.name};
    return keys.where((k) {
      if (!k.startsWith('assets/sfx/') || !(k.endsWith('.wav') || k.endsWith('.ogg'))) return false;
      final m = _name.firstMatch(k);
      return m == null || !events.contains(m[2]);
    });
  }

  static final _name = RegExp(r'^assets/sfx/(common|relic\d+)/([A-Za-z]+)_(\d+)\.(wav|ogg)$');

  factory SfxBank.fromAssets(Iterable<String> keys) {
    final byEvent = {for (final e in SfxEvent.values) e.name: e};
    final variants = <String, Map<SfxEvent, List<String>>>{};
    final noteSlots = <String, List<String?>>{};
    for (final k in keys.toList()..sort()) {
      final m = _name.firstMatch(k);
      if (m == null) continue;
      final dir = m[1]!, ev = byEvent[m[2]!], num = m[3]!;
      if (ev == null) continue;
      if (ev == SfxEvent.chainStep && num.length == 1) {
        final n = int.parse(num);
        if (n < 1 || n > 5) continue;
        (noteSlots[dir] ??= List<String?>.filled(5, null))[n - 1] = k;
      } else {
        ((variants[dir] ??= {})[ev] ??= []).add(k);
      }
    }
    final notes = <String, List<String>>{
      for (final e in noteSlots.entries)
        if (e.value.every((p) => p != null)) e.key: e.value.cast<String>(),
    };
    return SfxBank._(variants, notes);
  }

  static final empty = SfxBank._(const {}, const {});

  bool get isEmpty => variants.isEmpty && notes.isEmpty;

  Iterable<String> get allPaths sync* {
    for (final m in variants.values) {
      for (final l in m.values) {
        yield* l;
      }
    }
    for (final l in notes.values) {
      yield* l;
    }
  }

  /// [relic] 0이면 common만 본다. [avoid]는 직전에 낸 파일(변형이 여럿이면 피한다).
  SfxPick? pick(SfxEvent e, {int relic = 0, int step = 0, bool minor = false, math.Random? rnd, String? avoid}) {
    final dirs = [if (relic > 0) 'relic$relic', 'common'];
    if (e == SfxEvent.chainStep) {
      final n = step.clamp(0, maxChainStep);
      for (final dir in dirs) {
        final ns = notes[dir];
        if (ns != null) return SfxPick(ns[n % 5], math.pow(2, n ~/ 5).toDouble());
        final vs = variants[dir]?[e];
        if (vs != null && vs.isNotEmpty) {
          final shift = dir == 'common' ? (relicTonic[relic] ?? commonChainRoot) - commonChainRoot : 0;
          final semis = shift + (minor ? minorPenta : majorPenta)[n];
          return SfxPick(_choose(vs, rnd, avoid), math.pow(2, semis / 12).toDouble());
        }
      }
      return null;
    }
    for (final dir in dirs) {
      final vs = variants[dir]?[e];
      if (vs != null && vs.isNotEmpty) return SfxPick(_choose(vs, rnd, avoid));
    }
    return null;
  }

  static String _choose(List<String> vs, math.Random? rnd, String? avoid) {
    if (vs.length == 1) return vs.first;
    final r = rnd ?? math.Random();
    final pool = avoid == null ? vs : vs.where((p) => p != avoid).toList();
    return pool[r.nextInt(pool.length)];
  }
}

class Sfx {
  Sfx._();

  /// 설정 화면에서 바꾼다 (ProgressStore가 적용).
  static bool soundOn = true;
  static bool hapticsOn = true;

  /// 소리 크기 0~1. 모든 소리의 이득에 곱한다.
  static double volume = 1.0;

  /// 지금 판의 유물(0 = 데일리처럼 유물이 없는 판)과 면. 게임이 판을 불러올 때 정한다.
  static int relic = 0;
  static bool erode = false;

  static void setTheme({required int relic, bool erode = false}) {
    Sfx.relic = relic;
    Sfx.erode = erode;
  }

  /// 엔진 버퍼 크기(프레임). 작을수록 지연이 짧고 끊길 위험이 크다. 44.1kHz에서 1024 ≈ 23ms.
  /// 실기기 지연 측정(설정 → 개발자 → 소리 지연 확인)으로 정한다.
  static const defaultBufferSize = 1024;
  static int bufferSize = defaultBufferSize;

  static SfxBank _bank = SfxBank.empty;
  static final Map<String, AudioSource> _sources = {};
  static final Map<SfxEvent, String> _last = {};
  static AudioSource? _testClick;
  static bool _ready = false;
  static Future<void>? _initializing;
  static final _rnd = math.Random();

  /// 개발자 화면에 보여 줄 엔진 상태.
  static final status = ValueNotifier<String>('준비 전');

  /// 앱 시작 때 한 번. 기다리지 않아도 된다(준비되기 전의 소리는 넘어간다). 실패해도 햅틱은 동작한다.
  static Future<void> init({int? bufferSize}) {
    if (bufferSize != null) Sfx.bufferSize = bufferSize;
    return _initializing = _init();
  }

  static Future<void> _init() async {
    await _initializing?.catchError((_) {});
    _ready = false;
    _sources.clear();
    _testClick = null;
    status.value = '시작 중 (버퍼 $bufferSize)';
    try {
      final files = await _loadPak();
      final keys = files.keys;
      _bank = SfxBank.fromAssets(keys);
      for (final k in SfxBank.misnamed(keys)) {
        debugPrint('Sfx: 이름 규칙(<event>_<nn>.wav)에 맞지 않아 쓰지 않음: $k');
      }
      final so = SoLoud.instance;
      await so.init(bufferSize: bufferSize);
      so.setMaxActiveVoiceCount(24);
      for (final p in _bank.allPaths) {
        try {
          _sources[p] = await so.loadMem(p, files[p]!);
        } catch (e) {
          debugPrint('Sfx: $p 불러오기 실패: $e');
        }
      }
      _testClick = await so.loadMem('sfx_test_click.wav', _clickWav());
      _ready = true;
      status.value = '준비됨 · 버퍼 $bufferSize (${(bufferSize / 44.1).toStringAsFixed(1)}ms) · 파일 ${_sources.length}개';
      debugPrint('Sfx: ${status.value}');
    } catch (e) {
      status.value = '실패: $e';
      debugPrint('Sfx: 엔진 시작 실패: $e');
    }
  }

  /// 소리 묶음을 읽는다. 없거나 깨졌으면 빈 목록(소리 없이 돈다).
  static Future<Map<String, Uint8List>> _loadPak() async {
    try {
      final data = await rootBundle.load(SfxPak.asset);
      return SfxPak.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    } catch (e) {
      debugPrint('Sfx: 소리 묶음을 읽지 못함 ($e). python3 tools/sfxpack.py 로 만든다');
      return const {};
    }
  }

  /// 소리와 햅틱을 낸다. [relic]을 주면 이번 소리만 그 유물의 파일로.
  /// [haptic]을 끄면 소리만 (한 순간에 여러 소리를 겹칠 때 햅틱은 하나만 내려고).
  static void play(SfxEvent e, {int? relic, int step = 0, bool haptic = true}) {
    if (haptic) _haptic(sfxHaptic[e] ?? Haptic.none);
    if (!soundOn || !_ready) return;
    final r = relic ?? Sfx.relic;
    final pick = _bank.pick(e, relic: r, step: step, minor: erode || minorRelics.contains(r), rnd: _rnd, avoid: _last[e]);
    if (pick == null) return;
    final src = _sources[pick.path];
    if (src == null) return;
    _last[e] = pick.path;
    try {
      final so = SoLoud.instance;
      final h = so.play(src, volume: (sfxGain[e] ?? 1) * volume);
      if (pick.speed != 1) so.setRelativePlaySpeed(h, pick.speed);
    } catch (err) {
      debugPrint('Sfx: $e 재생 실패: $err');
    }
  }

  /// 봉인이 깨졌다: 깨짐(고리가 있던 룬이면 마지막 겹) + 연쇄음 한 칸. 햅틱은 한 번만.
  /// [step] 0은 연쇄의 첫 룬이라 조금 세게.
  static void chainBreak(int step, {required bool ringed}) {
    play(ringed ? SfxEvent.ringFinal : SfxEvent.sealBreak, haptic: false);
    play(SfxEvent.chainStep, step: step, haptic: false);
    _haptic(ringed || step == 0 ? Haptic.medium : Haptic.light);
  }

  /// 개발자 화면의 지연 확인용: 파일 없이 만든 짧은 딸깍. 햅틱은 내지 않는다(귀로만 재도록).
  static void testClick() {
    final c = _testClick;
    if (!_ready || c == null) return;
    SoLoud.instance.play(c);
  }

  static void _haptic(Haptic h) {
    if (!hapticsOn) return;
    switch (h) {
      case Haptic.none:
        break;
      case Haptic.selection:
        HapticFeedback.selectionClick();
      case Haptic.light:
        HapticFeedback.lightImpact();
      case Haptic.medium:
        HapticFeedback.mediumImpact();
      case Haptic.heavy:
        HapticFeedback.heavyImpact();
      case Haptic.success:
        // 플랫폼 공통 API에 성공 패턴이 없어 두 번 두드림으로 흉내 낸다.
        HapticFeedback.mediumImpact();
        Future.delayed(const Duration(milliseconds: 110), () {
          if (hapticsOn) HapticFeedback.lightImpact();
        });
    }
  }

  /// 앞 무음 없이 0ms에서 바로 시작하는 40ms 딸깍 (2kHz, 빠른 감쇠). 44.1kHz 16bit 모노 WAV.
  static Uint8List _clickWav() {
    const rate = 44100, n = rate * 40 ~/ 1000;
    final b = ByteData(44 + n * 2);
    void str(int o, String s) {
      for (var i = 0; i < s.length; i++) {
        b.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    b.setUint32(4, 36 + n * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little); // PCM
    b.setUint16(22, 1, Endian.little); // 모노
    b.setUint32(24, rate, Endian.little);
    b.setUint32(28, rate * 2, Endian.little);
    b.setUint16(32, 2, Endian.little);
    b.setUint16(34, 16, Endian.little);
    str(36, 'data');
    b.setUint32(40, n * 2, Endian.little);
    for (var i = 0; i < n; i++) {
      final t = i / rate;
      final v = math.sin(2 * math.pi * 2000 * t) * math.exp(-t * 120) * 0.7;
      b.setInt16(44 + i * 2, (v * 32767).round(), Endian.little);
    }
    return b.buffer.asUint8List();
  }
}
