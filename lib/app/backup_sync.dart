/// 진행 기록의 서버 백업. 기기 기록이 원본이고 서버는 사본이다.
///
/// - 시작할 때: 올리지 못한 변경이 없으면 서버 기록을 받아 기기에 합친다(기기 기록이 지워진 경우의 복구).
///   올리지 못한 변경이 있으면 받지 않고 기기 기록을 그대로 올린다(기기에서 지운 기록이 되살아나지 않게).
/// - 진행이 바뀌면 [delay] 뒤에 한 번에 모아 올린다. 실패하면 조용히 넘어가고 다음 변경이나 다음 실행에 다시 올린다.
///
/// 서버와 주고받는 부분은 [ProgressBackup] 뒤에 있다(Firebase 구현: firebase_backup.dart).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'progress_store.dart';

/// 한 사람의 진행 기록 하나를 맡는 저장소.
abstract class ProgressBackup {
  /// 저장된 기록. 없으면 null.
  Future<Map<String, Object?>?> load();

  /// 기록 전체를 [data]로 덮어쓴다.
  Future<void> save(Map<String, Object?> data);
}

class BackupSync {
  final ProgressStore store;
  final ProgressBackup backup;

  /// 진행이 바뀐 뒤 올리기까지 기다리는 시간. 그 사이의 변경은 한 번에 올라간다.
  final Duration delay;

  BackupSync(this.store, this.backup, {this.delay = const Duration(seconds: 3)});

  Timer? _timer;
  bool _busy = false, _again = false;

  Future<void> start() async {
    store.onProgressChanged = _schedule;
    if (!store.backupDirty) {
      try {
        final remote = await backup.load();
        if (remote != null) store.mergeBackup(remote);
      } catch (e) {
        debugPrint('backup: 받기 실패 ($e)');
      }
    }
    // 처음부터 올릴 것이 있었거나, 받는 동안 진행이 바뀌었다
    if (store.backupDirty) await push();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    if (store.onProgressChanged == _schedule) store.onProgressChanged = null;
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(delay, push);
  }

  /// 기기 기록을 지금 올린다. 올리는 중이면 끝난 뒤 한 번 더 올린다.
  Future<void> push() async {
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      do {
        _again = false;
        final rev = store.backupRev;
        await backup.save(store.exportBackup());
        store.markBackupSaved(rev);
      } while (_again);
    } catch (e) {
      debugPrint('backup: 올리기 실패 ($e)');
    } finally {
      _busy = false;
    }
  }
}
