/// 스테이지 선택. 유물 안의 판을 구간별로 묶어 격자로 보여준다.
library;

import 'package:flutter/material.dart';

import '../app/progress_store.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../core/level.dart';
import '../game/game_controller.dart';
import '../game/game_painter.dart' show ink;
import '../game/game_screen.dart';
import '../game/sfx.dart';
import '../levels/campaign.dart';
import 'settings_screen.dart';

const _phaseLabel = {
  Phase.intro: '도입',
  Phase.learn: '익히기',
  Phase.mix: '섞기',
  Phase.finale: '마무리',
  Phase.trial: '시련 · 선택',
};

class StageSelectScreen extends StatelessWidget {
  final GameController controller;
  final int chapterId;
  const StageSelectScreen({super.key, required this.controller, required this.chapterId});

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final chapter = chapters.firstWhere((c) => c.id == chapterId);
    final accent = accentOf(chapterId);
    final (a, b) = chapterRange(chapterId);
    return MenuScaffold(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final resume = store.resumeIndex(chapterId);
          return Column(
            children: [
              TopBar(
                title: chapter.name,
                onSettings: () => Navigator.of(context).push(fadeRoute(SettingsScreen(store: store))),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  children: [
                    for (final phase in Phase.values)
                      if ([for (var i = a; i < b; i++) i].any((i) => campaign[i].phase == phase)) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 18, bottom: 12),
                          child: Text(_phaseLabel[phase] ?? '', style: TextStyle(fontSize: 13, color: ink.withAlpha(150), letterSpacing: 2)),
                        ),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (var i = a; i < b; i++)
                              if (campaign[i].phase == phase)
                                _StageTile(
                                  number: i - a + 1,
                                  accent: accent,
                                  store: store,
                                  index: i,
                                  current: i == resume,
                                  onTap: () => Navigator.of(context).push(fadeRoute(GameScreen(controller: controller, startIndex: i))),
                                ),
                          ],
                        ),
                      ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  final int number;
  final Color accent;
  final ProgressStore store;
  final int index;
  final bool current;
  final VoidCallback onTap;
  const _StageTile({required this.number, required this.accent, required this.store, required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = campaign[index];
    final open = store.stageUnlocked(index);
    final cleared = store.isCleared(s);
    final perfect = store.isPerfect(s);
    final finale = s.phase == Phase.finale;
    return Semantics(
      button: true,
      enabled: open,
      label: '$number번 판${cleared ? ', 완료' : ''}${perfect ? ', 완벽' : ''}${open ? '' : ', 잠김'}',
      child: Material(
        color: cleared ? accent.withAlpha(38) : panel.withAlpha(open ? 255 : 110),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(finale ? 28 : 8),
          side: BorderSide(
            color: current ? accent : (cleared ? accent.withAlpha(120) : ink.withAlpha(open ? 60 : 20)),
            width: current ? 1.8 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open ? onTap : Sfx.denied,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (open)
                  Text('$number', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: (cleared ? accent : ink).withAlpha(cleared ? 255 : 220)))
                else
                  Icon(Icons.lock_outline_rounded, size: 18, color: ink.withAlpha(70)),
                if (perfect) Positioned(top: 5, right: 6, child: Icon(Icons.auto_awesome_rounded, size: 11, color: accent)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
