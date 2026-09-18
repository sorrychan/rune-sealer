/// 타이틀. 두 번째 실행부터 앱의 첫 화면이고, 첫 실행에서는 콜드 오픈 3판 뒤에 처음 나온다.
library;

import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/game_painter.dart' show gold, ink;
import '../game/game_screen.dart';
import '../levels/campaign.dart';
import 'relic_select_screen.dart';
import 'settings_screen.dart';

class TitleScreen extends StatelessWidget {
  final GameController controller;
  const TitleScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    return MenuScaffold(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final last = campaign[store.lastStage];
          return Column(
            children: [
              TopBar(
                showBack: false,
                onSettings: () => Navigator.of(context).push(fadeRoute(SettingsScreen(store: store))),
              ),
              const Spacer(flex: 2),
              const SizedBox(width: 168, height: 168, child: CustomPaint(painter: EmblemPainter())),
              const SizedBox(height: 36),
              const Text('RUNERO', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: gold, letterSpacing: 10)),
              const SizedBox(height: 10),
              Text('루네아의 봉인을 풀다', style: TextStyle(fontSize: 14, color: ink.withAlpha(170), letterSpacing: 4)),
              const Spacer(flex: 2),
              _MenuButton(
                label: '유물 보러 가기',
                primary: true,
                onTap: () => Navigator.of(context).push(fadeRoute(RelicSelectScreen(controller: controller, initialChapterId: last.chapter.id))),
              ),
              const SizedBox(height: 12),
              _MenuButton(
                label: store.campaignDone ? '오늘의 봉인' : '오늘의 봉인 · 모든 유물을 풀면 열립니다',
                onTap: store.campaignDone
                    ? () => Navigator.of(context).push(fadeRoute(GameScreen(controller: controller, startIndex: GameController.dailyStart)))
                    : null,
              ),
              const Spacer(),
            ],
          );
        },
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback? onTap;
  const _MenuButton({required this.label, this.primary = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: primary
            ? FilledButton(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: const Color(0xFF15111F),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  textStyle: const TextStyle(fontSize: 16, letterSpacing: 1),
                ),
                child: Text(label),
              )
            : OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ink,
                  disabledForegroundColor: ink.withAlpha(90),
                  side: BorderSide(color: ink.withAlpha(enabled ? 90 : 35)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  textStyle: const TextStyle(fontSize: 14, letterSpacing: 0.5),
                ),
                child: Text(label, overflow: TextOverflow.ellipsis),
              ),
      ),
    );
  }
}

/// 타이틀 문양: 앱 아이콘과 같은 구도. 위 룬이 깨지며 선을 타고 아래 두 룬으로 힘이 퍼진다.
class EmblemPainter extends CustomPainter {
  const EmblemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final top = Offset(w * 0.5, w * 0.24), l = Offset(w * 0.22, w * 0.76), r = Offset(w * 0.78, w * 0.76);
    final line = Paint()
      ..color = gold.withAlpha(150)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(top, l, line);
    canvas.drawLine(top, r, line);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = gold;
    final fill = Paint()..color = const Color(0xFF1D1608);
    final glow = Paint()
      ..color = gold.withAlpha(60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    final rr = w * 0.13;
    for (final p in [top, l, r]) {
      canvas.drawCircle(p, rr * 1.5, glow);
      canvas.drawCircle(p, rr, fill);
      canvas.drawCircle(p, rr, ring);
    }
    final crack = Path()
      ..moveTo(top.dx - rr * 0.5, top.dy - rr * 0.7)
      ..lineTo(top.dx + rr * 0.1, top.dy - rr * 0.1)
      ..lineTo(top.dx - rr * 0.2, top.dy + rr * 0.2)
      ..lineTo(top.dx + rr * 0.45, top.dy + rr * 0.75);
    canvas.drawPath(
      crack,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFFFF1CC),
    );
    for (final p in [l, r]) {
      canvas.drawCircle(p, rr * 0.28, Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(covariant EmblemPainter old) => false;
}
