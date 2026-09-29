/// 설정. 어느 메뉴 화면에서든 열 수 있다.
library;

import 'package:flutter/material.dart';

import '../app/progress_store.dart';
import '../app/theme.dart';
import '../game/game_painter.dart' show ink, red, gold;
import '../game/sfx.dart';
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
            const SizedBox(height: 16),
            // 소리·진동: 글자 없는 아이콘 토글. 켜지면 유물 색, 꺼지면 옅고 사선 아이콘.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _IconToggle(
                  on: store.soundOn,
                  onIcon: Icons.volume_up_rounded,
                  offIcon: Icons.volume_off_rounded,
                  label: '소리',
                  onChanged: store.setSound,
                ),
                const SizedBox(width: 28),
                _IconToggle(
                  on: store.hapticsOn,
                  onIcon: Icons.vibration_rounded,
                  offIcon: Icons.mobile_off_rounded,
                  label: '진동',
                  onChanged: store.setHaptics,
                ),
              ],
            ),
            // 소리 크기: 소리가 켜져 있을 때만. 손을 떼면 그 크기로 딸깍 한 번.
            if (store.soundOn)
              Padding(
                padding: const EdgeInsets.fromLTRB(40, 14, 40, 0),
                child: Row(
                  children: [
                    Icon(Icons.volume_down_rounded, size: 18, color: ink.withAlpha(120)),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: gold,
                          inactiveTrackColor: ink.withAlpha(40),
                          thumbColor: gold,
                          overlayColor: gold.withAlpha(30),
                          trackHeight: 2,
                        ),
                        child: Semantics(
                          label: '소리 크기',
                          child: Slider(
                            value: store.volume,
                            onChanged: store.setVolume,
                            onChangeEnd: (_) => Sfx.play(SfxEvent.ui, haptic: false),
                          ),
                        ),
                      ),
                    ),
                    Icon(Icons.volume_up_rounded, size: 18, color: ink.withAlpha(120)),
                  ],
                ),
              ),
            const SizedBox(height: 28),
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
              const _SfxLatencyPad(),
              for (final ch in chapters) _DevChapterRow(store: store, chapter: ch),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}

/// 소리 지연 확인: 패드에 손가락이 닿는 순간 파일 없이 만든 딸깍을 낸다(햅틱 없음).
/// 버퍼 크기를 바꿔 가며 손끝과 소리가 붙어 들리는지 본다. 정확히 재려면 다른 기기로 슬로모션 촬영
/// (안드로이드 저지연 출력은 화면 녹화에 소리가 담기지 않는다).
class _SfxLatencyPad extends StatelessWidget {
  const _SfxLatencyPad();

  @override
  Widget build(BuildContext context) {
    // 버퍼를 바꾸면 엔진이 다시 시작하며 상태 문구가 바뀐다. 그때 칩 선택도 함께 다시 그린다.
    return ValueListenableBuilder<String>(
      valueListenable: Sfx.status,
      builder: (context, status, _) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('소리 지연 확인', style: TextStyle(fontSize: 15, color: ink.withAlpha(230))),
            const SizedBox(height: 4),
            Text(status, style: TextStyle(fontSize: 12, color: ink.withAlpha(140))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final n in const [256, 512, 1024, 2048])
                  OutlinedButton(
                    onPressed: () => Sfx.init(bufferSize: n),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: n == Sfx.bufferSize ? gold : ink,
                      side: BorderSide(color: (n == Sfx.bufferSize ? gold : ink).withAlpha(90)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: const Size(0, 30),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    child: Text('$n'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Listener(
              onPointerDown: (_) => Sfx.testClick(),
              child: Container(
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: ink.withAlpha(60)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('닿는 순간 딸깍', style: TextStyle(fontSize: 13, color: ink.withAlpha(120))),
              ),
            ),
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

/// 켜고 끄는 둥근 아이콘 버튼. 켜지면 금색 테두리, 꺼지면 옅다.
class _IconToggle extends StatelessWidget {
  final bool on;
  final IconData onIcon, offIcon;
  final String label;
  final ValueChanged<bool> onChanged;
  const _IconToggle({required this.on, required this.onIcon, required this.offIcon, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: on,
      label: label,
      child: Material(
        color: on ? gold.withAlpha(28) : Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: on ? gold.withAlpha(180) : ink.withAlpha(50))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            onChanged(!on);
            Sfx.play(SfxEvent.ui); // 소리를 켠 직전이면 켜진 소리로, 진동을 켰으면 진동으로 확인된다
          },
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(on ? onIcon : offIcon, size: 24, color: on ? gold : ink.withAlpha(90)),
          ),
        ),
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
