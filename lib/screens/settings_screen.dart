/// 설정. 어느 메뉴 화면에서든 열 수 있다.
library;

import 'package:flutter/material.dart';

import '../app/progress_store.dart';
import '../app/theme.dart';
import '../game/game_painter.dart' show ink, red;
import '../levels/campaign.dart';

/// 개발자 구역 표시. 출시 때 false로.
const showDevTools = true;

class SettingsScreen extends StatelessWidget {
  final ProgressStore store;
  const SettingsScreen({super.key, required this.store});

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text('진행 기록을 지울까요?', style: TextStyle(fontSize: 18, color: ink)),
        content: Text('풀어낸 봉인과 본 설명이 모두 지워집니다. 되돌릴 수 없습니다.', style: TextStyle(fontSize: 14, height: 1.6, color: ink.withAlpha(200))),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('취소', style: TextStyle(color: ink.withAlpha(200)))),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('기록 지우기', style: TextStyle(color: red))),
        ],
      ),
    );
    if (ok == true) await store.resetProgress();
  }

  @override
  Widget build(BuildContext context) {
    return MenuScaffold(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) => ListView(
          children: [
            const TopBar(title: '설정'),
            const SizedBox(height: 8),
            _Row(
              label: '소리',
              note: '사운드 엔진 연결 전이라 아직 소리가 나지 않습니다',
              trailing: Switch(value: store.soundOn, onChanged: store.setSound),
            ),
            _Row(
              label: '진동',
              trailing: Switch(value: store.hapticsOn, onChanged: store.setHaptics),
            ),
            const SizedBox(height: 20),
            _Row(
              label: '진행 기록 지우기',
              trailing: OutlinedButton(
                onPressed: () => _confirmReset(context),
                style: OutlinedButton.styleFrom(foregroundColor: red, side: BorderSide(color: red.withAlpha(140))),
                child: const Text('지우기'),
              ),
            ),
            // 개발자 구역: 출시 전까지는 모든 빌드에서 보인다 (디버그 빌드는 프레임이 안 나와 확인용으로 못 쓴다)
            if (showDevTools) ...[
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('개발자', style: TextStyle(fontSize: 13, color: ink.withAlpha(150), letterSpacing: 2)),
              ),
              _Row(
                label: '모든 유물·면·판 열기',
                note: '해금 조건을 무시합니다. 클리어로 기록하지는 않습니다',
                trailing: Switch(value: store.devUnlockAll, onChanged: store.setDevUnlockAll),
              ),
              for (final ch in chapters) _DevChapterRow(store: store, chapter: ch),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}

/// 유물 하나의 기록을 만들거나 지우는 개발자 줄: 앞면 80% / 앞면 전부 / 뒷면 전부 / 지우기.
class _DevChapterRow extends StatelessWidget {
  final ProgressStore store;
  final ChapterDef chapter;
  const _DevChapterRow({required this.store, required this.chapter});

  @override
  Widget build(BuildContext context) {
    final id = chapter.id;
    final (fa, fb) = chapterRange(id);
    final (ea, eb) = chapterRange(id, Face.erode);
    final hasErode = eb > ea;
    ButtonStyle style = OutlinedButton.styleFrom(
      foregroundColor: ink,
      side: BorderSide(color: ink.withAlpha(70)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      minimumSize: const Size(0, 30),
      textStyle: const TextStyle(fontSize: 12),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${chapter.name}  ·  앞면 ${store.clearedIn(id)}/${fb - fa}${hasErode ? '  뒷면 ${store.clearedIn(id, Face.erode)}/${eb - ea}' : ''}',
              style: TextStyle(fontSize: 13, color: ink.withAlpha(200))),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              OutlinedButton(style: style, onPressed: () => store.devMarkCleared(id, Face.front, unlockNeed(id)), child: const Text('앞면 80%')),
              OutlinedButton(style: style, onPressed: () => store.devMarkCleared(id, Face.front, fb - fa), child: const Text('앞면 전부')),
              if (hasErode) OutlinedButton(style: style, onPressed: () => store.devMarkCleared(id, Face.erode, eb - ea), child: const Text('뒷면 전부')),
              OutlinedButton(
                style: style.copyWith(foregroundColor: WidgetStatePropertyAll(red.withAlpha(220))),
                onPressed: () {
                  store.devClearChapter(id, Face.front);
                  if (hasErode) store.devClearChapter(id, Face.erode);
                },
                child: const Text('지우기'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String? note;
  final Widget trailing;
  const _Row({required this.label, this.note, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 16, color: ink)),
                if (note != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(note!, style: TextStyle(fontSize: 12, height: 1.4, color: ink.withAlpha(130))),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          trailing,
        ],
      ),
    );
  }
}
