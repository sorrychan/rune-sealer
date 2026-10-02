/// 타이틀. 두 번째 실행부터 앱의 첫 화면이고, 첫 실행에서는 콜드 오픈 3판 뒤에 처음 나온다.
///
/// 글자 없이 문양이 곧 버튼이다. 문양(또는 아래 맥동하는 점)을 누르면 유물 화면으로 간다.
/// 부제와 "누르기" 안내는 처음 한 번만 보인다. 캠페인을 다 풀면 점 옆에 작은 해(오늘의 봉인)가 생긴다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/progress_store.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/game_painter.dart' show gold, ink;
import '../game/game_screen.dart';
import '../levels/campaign.dart';
import '../levels/daily.dart';
import 'relic_select_screen.dart';
import 'settings_screen.dart';
import '../game/sfx.dart';

class TitleScreen extends StatefulWidget {
  final GameController controller;
  const TitleScreen({super.key, required this.controller});

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  late final bool _showSub;
  bool _showTapHint = false;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    final store = widget.controller.store;
    _showSub = !store.hasSeen('title-sub');
    _showTapHint = !store.hasSeen('title-tap');
    store.markSeen('title-sub');
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  /// 오늘의 봉인을 다 풀었는가.
  bool _dailyDone(ProgressStore store) {
    final day = dailyDayOf(DateTime.now());
    return store.dailyCleared(day) >= dailyRun(day).length;
  }

  void _go() {
    Sfx.play(SfxEvent.ui);
    final store = widget.controller.store;
    if (_showTapHint) {
      store.markSeen('title-tap');
      setState(() => _showTapHint = false);
    }
    final last = campaign[store.lastStage];
    Navigator.of(context).push(fadeRoute(RelicSelectScreen(controller: widget.controller, initialChapterId: last.chapter.id)));
  }

  void _daily() {
    Sfx.play(SfxEvent.ui);
    Navigator.of(context).push(fadeRoute(GameScreen(controller: widget.controller, daily: true)));
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.controller.store;
    return MenuScaffold(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return Column(
            children: [
              TopBar(
                showBack: false,
                onSettings: () => Navigator.of(context).push(fadeRoute(SettingsScreen(store: store))),
              ),
              const Spacer(flex: 2),
              Semantics(
                button: true,
                label: '유물 보러 가기',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => setState(() => _pressed = true),
                  onTapUp: (_) => setState(() => _pressed = false),
                  onTapCancel: () => setState(() => _pressed = false),
                  onTap: _go,
                  child: AnimatedScale(
                    scale: _pressed ? 0.94 : 1,
                    duration: const Duration(milliseconds: 120),
                    child: const SizedBox(width: 168, height: 168, child: CustomPaint(painter: EmblemPainter())),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              const Text('RUNERO', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: gold, letterSpacing: 10)),
              const SizedBox(height: 10),
              SizedBox(
                height: 20,
                child: _showSub
                    ? TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 1600),
                        curve: Curves.easeIn,
                        builder: (context, t, child) => Opacity(opacity: t, child: child),
                        child: Text('루네아의 봉인을 풀다', style: TextStyle(fontSize: 14, color: ink.withAlpha(170), letterSpacing: 4)),
                      )
                    : null,
              ),
              const Spacer(flex: 2),
              // 진입 점. 캠페인을 다 풀면 오른쪽에 작은 해(오늘의 봉인)가 하나 더 생긴다.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _DotButton(label: '유물 보러 가기', onTap: _go, child: AnimatedBuilder(animation: _pulse, builder: (context, _) => CustomPaint(painter: _PulseDotPainter(_pulse.value)))),
                  if (store.dailyUnlocked) ...[
                    const SizedBox(width: 12),
                    _DotButton(label: '오늘의 봉인', onTap: _daily, child: CustomPaint(painter: _SunPainter(done: _dailyDone(store)))),
                  ],
                ],
              ),
              SizedBox(
                height: 22,
                child: AnimatedOpacity(
                  opacity: _showTapHint ? 1 : 0,
                  duration: const Duration(milliseconds: 400),
                  child: Text('누르기', style: TextStyle(fontSize: 11, color: ink.withAlpha(90), letterSpacing: 3)),
                ),
              ),
              const Spacer(),
            ],
          );
        },
      ),
    );
  }
}

class _DotButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Widget child;
  const _DotButton({required this.label, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(width: 56, height: 56, child: child),
      ),
    );
  }
}

/// 맥동하는 점: 가운데 점과 퍼져 나가며 옅어지는 고리.
class _PulseDotPainter extends CustomPainter {
  final double t;
  const _PulseDotPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, 4, Paint()..color = gold);
    canvas.drawCircle(
        c,
        6 + 12 * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = gold.withAlpha((150 * (1 - t)).round()));
  }

  @override
  bool shouldRepaint(covariant _PulseDotPainter old) => old.t != t;
}

/// 작은 해: 오늘의 봉인. 오늘 치를 다 풀면 옅어진다.
class _SunPainter extends CustomPainter {
  final bool done;
  const _SunPainter({required this.done});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final p = Paint()
      ..color = gold.withAlpha(done ? 80 : 210)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, 3.2, p);
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4;
      canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * 6, c + Offset(math.cos(a), math.sin(a)) * 9, p);
    }
  }

  @override
  bool shouldRepaint(covariant _SunPainter old) => old.done != done;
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
