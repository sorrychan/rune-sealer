// 서버 백업 흐름: 받기·합치기·모아 올리기·실패 뒤 다시 올리기. 서버는 가짜로 대신한다.
//   flutter test test/backup_sync_test.dart
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/app/backup_sync.dart';
import 'package:rune_seal/app/progress_store.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/levels/campaign.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBackup implements ProgressBackup {
  Map<String, Object?>? doc;
  int loads = 0, saves = 0;
  bool fail = false;

  /// 채워 두면 save 가 이것이 끝날 때까지 기다린다 (올리는 도중을 만들 때).
  Completer<void>? gate;

  @override
  Future<Map<String, Object?>?> load() async {
    loads++;
    if (fail) throw StateError('offline');
    return doc;
  }

  @override
  Future<void> save(Map<String, Object?> data) async {
    saves++;
    if (fail) throw StateError('offline');
    await gate?.future;
    doc = data;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final a = campaign.firstWhere((s) => s.phase == Phase.learn);
  final b = campaign.firstWhere((s) => s.phase == Phase.mix);
  final d = campaign.firstWhere((s) => s.gradeMax > 0);
  const tick = Duration(milliseconds: 40);

  Future<ProgressStore> open(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    final s = ProgressStore();
    await s.init();
    return s;
  }

  test('기기 기록이 비어 있으면 서버 기록으로 돌아오고, 다시 올리지는 않는다', () async {
    final src = await open({});
    src.markCleared(d, perfect: true);
    final server = _FakeBackup()..doc = src.exportBackup();

    final s = await open({});
    final sync = BackupSync(s, server);
    await sync.start();
    expect(s.isPerfect(d), true);
    expect(server.loads, 1);
    expect(server.saves, 0);
    sync.stop();
  });

  test('올리지 못한 변경이 있으면 받지 않고 기기 기록을 올린다 (지운 기록이 되살아나지 않는다)', () async {
    final src = await open({});
    src.markCleared(a, perfect: true);
    final server = _FakeBackup()..doc = src.exportBackup();

    final s = await open({'v2.backup.dirty': true});
    final sync = BackupSync(s, server);
    await sync.start();
    expect(server.loads, 0);
    expect(server.saves, 1);
    expect(s.isCleared(a), false);
    expect(server.doc!['cleared'], isEmpty);
    expect(s.backupDirty, false);
    sync.stop();
  });

  test('진행이 바뀌면 잠시 뒤 한 번에 모아 올린다', () async {
    final s = await open({});
    final server = _FakeBackup();
    final sync = BackupSync(s, server, delay: const Duration(milliseconds: 5));
    await sync.start();
    expect(server.saves, 0);
    s.markCleared(a, perfect: false);
    s.markCleared(d, perfect: true);
    await Future<void>.delayed(tick);
    expect(server.saves, 1);
    expect(server.doc!['cleared'], unorderedEquals([a.key, d.key]));
    expect(server.doc!['perfect'], [d.key]);
    expect(s.backupDirty, false);
    sync.stop();
  });

  test('올리기에 실패하면 기기 기록은 그대로이고, 다음에 다시 올린다', () async {
    final s = await open({});
    final server = _FakeBackup()..fail = true;
    final sync = BackupSync(s, server, delay: const Duration(milliseconds: 5));
    await sync.start();
    s.markCleared(a, perfect: false);
    await Future<void>.delayed(tick);
    expect(s.isCleared(a), true);
    expect(s.backupDirty, true);
    expect(server.doc, isNull);

    server.fail = false;
    await sync.push();
    expect(s.backupDirty, false);
    expect(server.doc!['cleared'], [a.key]);
    sync.stop();
  });

  test('올리는 도중에 바뀐 것은 끝난 뒤 한 번 더 올린다', () async {
    final s = await open({});
    final server = _FakeBackup();
    final sync = BackupSync(s, server, delay: const Duration(minutes: 1));
    await sync.start();
    s.markCleared(a, perfect: false);
    server.gate = Completer<void>();
    final first = sync.push();
    s.markCleared(b, perfect: false);
    unawaited(sync.push());
    server.gate!.complete();
    await first;
    expect(server.saves, 2);
    expect(server.doc!['cleared'], unorderedEquals([a.key, b.key]));
    expect(s.backupDirty, false);
    sync.stop();
  });
}
