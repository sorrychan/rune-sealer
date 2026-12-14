import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/game/sfx.dart';

double semis(double speed) => 12 * math.log(speed) / math.ln2;

/// tools/sfxpack.py 와 같은 형식으로 묶는다.
Uint8List pack(Map<String, List<int>> files) {
  final index = <List<Object>>[];
  final blob = BytesBuilder();
  for (final e in files.entries) {
    index.add([e.key, blob.length, e.value.length]);
    blob.add(e.value);
  }
  final head = utf8.encode(jsonEncode(index));
  final len = ByteData(4)..setUint32(0, head.length, Endian.little);
  final bytes = (BytesBuilder()
        ..add([0x52, 0x53, 0x46, 0x58, 1])
        ..add(len.buffer.asUint8List())
        ..add(head)
        ..add(blob.toBytes()))
      .toBytes();
  SfxPak.scramble(bytes, 5);
  return bytes;
}

void main() {
  test('파일이 없으면 고를 것이 없다', () {
    final b = SfxBank.fromAssets(['assets/sfx/common/.gitkeep', 'assets/icon/icon.png']);
    expect(b.isEmpty, isTrue);
    for (final e in SfxEvent.values) {
      expect(b.pick(e, relic: 3), isNull);
    }
  });

  test('유물 전용 파일이 있으면 그걸, 없으면 common', () {
    final b = SfxBank.fromAssets([
      'assets/sfx/common/sealBreak_01.wav',
      'assets/sfx/relic3/sealBreak_01.wav',
      'assets/sfx/common/cut_01.wav',
    ]);
    expect(b.pick(SfxEvent.sealBreak, relic: 3)!.path, 'assets/sfx/relic3/sealBreak_01.wav');
    expect(b.pick(SfxEvent.sealBreak, relic: 1)!.path, 'assets/sfx/common/sealBreak_01.wav');
    expect(b.pick(SfxEvent.sealBreak)!.path, 'assets/sfx/common/sealBreak_01.wav');
    expect(b.pick(SfxEvent.cut, relic: 3)!.path, 'assets/sfx/common/cut_01.wav');
    expect(b.pick(SfxEvent.fail, relic: 3), isNull);
  });

  test('모르는 이벤트 이름·형식은 무시하고, 이름이 틀린 파일로 알린다', () {
    final b = SfxBank.fromAssets([
      'assets/sfx/common/boom_01.wav',
      'assets/sfx/common/sealBreak.wav',
      'assets/sfx/common/sealBreak_01.mp3',
      'assets/sfx/other/sealBreak_01.wav',
      'assets/sfx/relic2/amb_loop.ogg',
    ]);
    expect(b.isEmpty, isTrue);
    expect(
      SfxBank.misnamed(['assets/sfx/common/chainstep.wav', 'assets/sfx/common/clear.wav', 'assets/sfx/common/clear_01.wav', 'assets/sfx/common/.gitkeep']),
      ['assets/sfx/common/chainstep.wav', 'assets/sfx/common/clear.wav'],
    );
  });

  test('변형이 여럿이면 직전 파일을 피한다', () {
    final b = SfxBank.fromAssets([for (var i = 1; i <= 4; i++) 'assets/sfx/common/sealBreak_0$i.wav']);
    final rnd = math.Random(1);
    var last = b.pick(SfxEvent.sealBreak, rnd: rnd)!.path;
    final seen = <String>{last};
    for (var k = 0; k < 50; k++) {
      final p = b.pick(SfxEvent.sealBreak, rnd: rnd, avoid: last)!.path;
      expect(p, isNot(last));
      seen.add(p);
      last = p;
    }
    expect(seen.length, 4);
  });

  test('한 파일 연쇄음: common은 유물 으뜸음 + 5음 음계로 오른다', () {
    final b = SfxBank.fromAssets(['assets/sfx/common/chainStep_01.wav']);
    // 데일리(유물 없음): 파일의 음을 으뜸음으로 한 장조 5음
    expect([for (var n = 0; n < 6; n++) semis(b.pick(SfxEvent.chainStep, step: n)!.speed).round()], [0, 2, 4, 7, 9, 12]);
    // 유물 으뜸음은 common 파일의 음(commonChainRoot)에서 옮긴다
    for (final e in relicTonic.entries) {
      expect(semis(b.pick(SfxEvent.chainStep, relic: e.key, step: 0)!.speed), closeTo(e.value - commonChainRoot, 1e-9), reason: 'relic ${e.key}');
    }
    // 단조(II 또는 침식 면)
    expect([for (var n = 0; n < 5; n++) semis(b.pick(SfxEvent.chainStep, step: n, minor: true)!.speed).round()], [0, 3, 5, 7, 10]);
    // maxChainStep 뒤로는 오르지 않는다
    expect(b.pick(SfxEvent.chainStep, step: 30)!.speed, b.pick(SfxEvent.chainStep, step: maxChainStep)!.speed);
  });

  test('한 파일 연쇄음: 유물 전용 파일은 으뜸음을 옮기지 않는다', () {
    final b = SfxBank.fromAssets(['assets/sfx/common/chainStep_01.wav', 'assets/sfx/relic4/chainStep_01.wav']);
    final p = b.pick(SfxEvent.chainStep, relic: 4, step: 0)!;
    expect(p.path, 'assets/sfx/relic4/chainStep_01.wav');
    expect(p.speed, 1);
    // 전용 파일이 없는 유물은 common을 그 유물의 으뜸음으로 옮긴다
    expect(semis(b.pick(SfxEvent.chainStep, relic: 6, step: 0)!.speed), closeTo(relicTonic[6]! - commonChainRoot, 1e-9));
  });

  test('음마다 파일: 다섯 음을 차례로, 그 위는 한 옥타브 올려 재생', () {
    final b = SfxBank.fromAssets([
      for (var i = 1; i <= 5; i++) 'assets/sfx/relic3/chainStep_$i.wav',
      'assets/sfx/common/chainStep_01.wav',
    ]);
    final picks = [for (var n = 0; n < 8; n++) b.pick(SfxEvent.chainStep, relic: 3, step: n)!];
    expect(picks.map((p) => p.path.split('/').last), [
      'chainStep_1.wav', 'chainStep_2.wav', 'chainStep_3.wav', 'chainStep_4.wav', 'chainStep_5.wav', //
      'chainStep_1.wav', 'chainStep_2.wav', 'chainStep_3.wav',
    ]);
    expect(picks.map((p) => p.speed), [1, 1, 1, 1, 1, 2, 2, 2]);
    // 다른 유물은 common의 한 파일 방식
    expect(b.pick(SfxEvent.chainStep, relic: 1)!.path, 'assets/sfx/common/chainStep_01.wav');
  });

  test('음마다 파일이 다섯 개 다 없으면 쓰지 않는다', () {
    final b = SfxBank.fromAssets([
      for (var i = 1; i <= 4; i++) 'assets/sfx/common/chainStep_$i.wav',
    ]);
    expect(b.pick(SfxEvent.chainStep, step: 0), isNull);
  });

  test('저장소의 소리 파일은 모두 이름 규칙에 맞는다', () {
    final files = [
      for (final f in Directory('assets/sfx').listSync(recursive: true))
        if (f is File) f.path.replaceAll(r'\', '/'),
    ];
    expect(SfxBank.misnamed(files), isEmpty);
    // 앱이 찾는 폴더(common, relic1~7) 밖의 파일은 묶어도 쓰이지 않는다
    for (final f in files.where((f) => f.endsWith('.wav') || f.endsWith('.ogg'))) {
      expect(f, matches(RegExp(r'^assets/sfx/(common|relic[1-7])/[^/]+$')), reason: f);
    }
  });

  test('소리 묶음: 풀면 넣은 그대로 나오고, 묶음 안에는 원본이 그대로 보이지 않는다', () {
    final a = [for (var i = 0; i < 300; i++) i % 251], b = [9, 8, 7, 6];
    final pak = pack({'assets/sfx/common/clear_01.wav': a, 'assets/sfx/relic2/cut_01.ogg': b});
    final copy = Uint8List.fromList(pak);
    final files = SfxPak.decode(pak);
    expect(files.keys, ['assets/sfx/common/clear_01.wav', 'assets/sfx/relic2/cut_01.ogg']);
    expect(files['assets/sfx/common/clear_01.wav'], a);
    expect(files['assets/sfx/relic2/cut_01.ogg'], b);
    expect(pak, copy, reason: '받은 버퍼는 건드리지 않는다');
    expect(latin1.decode(pak).contains('clear_01'), false, reason: '색인도 섞여 있다');
  });

  test('소리 묶음: 형식이 다르면 FormatException', () {
    expect(() => SfxPak.decode(Uint8List.fromList([1, 2, 3])), throwsFormatException);
    expect(() => SfxPak.decode(Uint8List.fromList(utf8.encode('RIFF....WAVEfmt '))), throwsFormatException);
  });

  test('저장소의 소리 묶음은 소리 폴더와 같은 파일을 담고 있다 (묶음이 없으면 건너뜀)', () {
    final pak = File(SfxPak.asset);
    if (!pak.existsSync()) return;
    final files = SfxPak.decode(pak.readAsBytesSync());
    final sources = [
      for (final f in Directory('assets/sfx').listSync(recursive: true))
        if (f is File && (f.path.endsWith('.wav') || f.path.endsWith('.ogg'))) f.path.replaceAll(r'\', '/'),
    ]..sort();
    expect(files.keys.toList()..sort(), sources, reason: '소리 파일을 바꿨으면 python3 tools/sfxpack.py');
    for (final path in sources) {
      expect(files[path], File(path).readAsBytesSync(), reason: path);
    }
  });

  test('모든 이벤트에 햅틱이 정해져 있다', () {
    for (final e in SfxEvent.values) {
      expect(sfxHaptic.containsKey(e), isTrue, reason: e.name);
    }
  });
}
