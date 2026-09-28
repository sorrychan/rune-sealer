/// 유령 손가락: 어디를 누르면 되는지 글 없이 보여 준다.
/// 회로 화면의 뒷면 조각 안내가 쓰고, 5단계의 규칙 시연도 [paintGhostFinger]로 같은 손가락을 그린다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/game_painter.dart' show ink;

/// 손가락 끝이 [tip]에 오도록 그린다. 손가락은 오른쪽 아래에서 뻗어 온다.
/// [press] 0~1: 누르는 정도(끝이 살짝 눌려 작아진다). [ripple] 0~1: 누른 자리([rippleAt], 없으면 손끝)에서
/// 퍼지는 고리(0이면 없음). 고리는 손가락이 물러나도 그 자리에 남아 [opacity]와 따로 사라진다.
void paintGhostFinger(Canvas canvas, Offset tip, {double press = 0, double ripple = 0, Offset? rippleAt, double opacity = 1, double size = 20}) {
  if (ripple > 0 && ripple < 1) {
    canvas.drawCircle(
        rippleAt ?? tip,
        size * (0.45 + 1.1 * ripple),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = ink.withAlpha((150 * (1 - ripple)).round()));
  }
  if (opacity <= 0) return;
  final w = size * (1 - 0.1 * press);
  const an = math.pi / 3; // 손가락이 뻗어 오는 방향 (오른쪽 아래)
  final dir = Offset(math.cos(an), math.sin(an));
  final end = tip + dir * size * 2.6;
  final body = Path()
    ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w, height: size * 2.6 + w), Radius.circular(w / 2)));
  canvas.save();
  canvas.translate((tip.dx + end.dx) / 2, (tip.dy + end.dy) / 2);
  canvas.rotate(an - math.pi / 2);
  canvas.drawPath(body, Paint()..color = ink.withAlpha((34 * opacity).round())..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
  canvas.drawPath(body, Paint()..color = ink.withAlpha((70 * opacity).round()));
  canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = ink.withAlpha((150 * opacity).round()));
  canvas.restore();
  // 손끝: 닿는 자리를 조금 밝게
  canvas.drawCircle(tip + dir * w * 0.35, w * 0.3, Paint()..color = ink.withAlpha(((60 + 80 * press) * opacity).round()));
}

/// [child]의 가운데를 유령 손가락이 되풀이해 누른다. [active]가 false면 child만 그린다.
/// 손가락은 child 밖으로 넘쳐 그려지고, 입력은 막지 않는다.
class GhostTap extends StatefulWidget {
  final bool active;
  final Widget child;
  final double size;

  /// 한 번 누르고 쉬는 데까지.
  final Duration period;
  const GhostTap({super.key, required this.active, required this.child, this.size = 18, this.period = const Duration(milliseconds: 2400)});

  @override
  State<GhostTap> createState() => _GhostTapState();
}

class _GhostTapState extends State<GhostTap> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: widget.period);

  @override
  void initState() {
    super.initState();
    if (widget.active) _t.repeat();
  }

  @override
  void didUpdateWidget(GhostTap old) {
    super.didUpdateWidget(old);
    if (widget.active && !_t.isAnimating) _t.repeat();
    if (!widget.active && _t.isAnimating) _t.stop();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _t,
              builder: (context, _) => CustomPaint(painter: _GhostTapPainter(_t.value, widget.size)),
            ),
          ),
        ),
      ],
    );
  }
}

/// 한 주기: 다가옴(0~0.3) → 누름(0.3~0.42) → 뗌(0.42~0.52) → 물러남(0.52~0.75) → 쉼.
class _GhostTapPainter extends CustomPainter {
  final double t, size;
  _GhostTapPainter(this.t, this.size);

  static double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0).toDouble();

  @override
  void paint(Canvas canvas, Size box) {
    final target = box.center(Offset.zero);
    final away = Offset(size * 1.4, size * 1.8);
    final approach = Curves.easeOut.transform(_seg(t, 0, 0.3));
    final retreat = Curves.easeIn.transform(_seg(t, 0.52, 0.75));
    final press = t < 0.42 ? _seg(t, 0.3, 0.42) : 1 - _seg(t, 0.42, 0.52);
    final ripple = _seg(t, 0.42, 0.8);
    final opacity = t < 0.3 ? approach : 1 - retreat;
    final tip = target + away * (1 - approach) + away * retreat;
    paintGhostFinger(canvas, tip, press: press, ripple: ripple, rippleAt: target, opacity: opacity, size: size);
  }

  @override
  bool shouldRepaint(covariant _GhostTapPainter old) => old.t != t || old.size != size;
}
