/// 유물 실루엣. 유물 선택 화면의 큰 그림과 회로 화면의 배경이 같이 쓴다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/game_painter.dart' show ink, red;

/// 유물 실루엣 자리. 챕터 테마 작업에서 유물별 그림으로 바꿀 곳.
/// 지금은 다각형 틀 + 진행만큼 차오르는 바깥 고리로 대신한다.
///
/// 바깥 고리가 곧 진행도다. [mark] 자리(다음 유물이 열리는 지점)에 작은 눈금을 긋고,
/// 침식 면이 열렸으면 그 바깥에 붉은 기가 도는 얇은 고리를 하나 더 두른다.
/// 등급 판이 있으면 고리 아래쪽에 판 수만큼 작은 마름모를 박고, 완벽으로 푼 만큼 채운다.
class RelicPainter extends CustomPainter {
  final Color accent;
  final bool open, opened;
  final double progress;
  final int sides;

  /// 다음 유물이 열리는 진행 비율 (0~1). 음수면 눈금 없음.
  final double mark;

  /// 침식 면 진행 (0~1). 음수면 침식 고리 없음.
  final double erode;

  /// 침식 고리가 그려진 정도 (0~1)와 밝게 번지는 정도 (0~1). 뒷면이 처음 열리는 연출에서
  /// 고리가 위에서부터 한 바퀴 그려지며 밝게 번졌다가 가라앉는다. 평소에는 1과 0.
  final double erodeDraw, erodeGlow;

  /// 전체 불투명도 배율 (회로 화면의 배경으로 쓸 때 낮춘다).
  final double dim;

  /// 완벽으로 푼 등급 판 수와 등급 판 수. [fullTotal]이 0이면 그리지 않는다.
  final int full, fullTotal;
  const RelicPainter({
    required this.accent,
    required this.open,
    required this.opened,
    required this.progress,
    required this.sides,
    this.mark = -1,
    this.erode = -1,
    this.erodeDraw = 1,
    this.erodeGlow = 0,
    this.dim = 1,
    this.full = 0,
    this.fullTotal = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.36;
    final a = (open ? 1.0 : 0.3) * dim;
    if (open) {
      canvas.drawCircle(
          c,
          r * 1.25,
          Paint()
            ..color = accent.withAlpha(((opened ? 70 : 36) * dim).round())
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26));
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = accent.withAlpha((255 * a).round());
    Path poly(double rad, double rot) {
      final p = Path();
      for (var k = 0; k < sides; k++) {
        final an = rot + k * 2 * math.pi / sides;
        final pt = c + Offset(math.cos(an), math.sin(an)) * rad;
        if (k == 0) {
          p.moveTo(pt.dx, pt.dy);
        } else {
          p.lineTo(pt.dx, pt.dy);
        }
      }
      return p..close();
    }

    canvas.drawPath(poly(r, -math.pi / 2), Paint()..color = const Color(0xFF15111F).withAlpha(((open ? 255 : 120) * dim).round()));
    canvas.drawPath(poly(r, -math.pi / 2), stroke);
    canvas.drawPath(poly(r * 0.55, math.pi / 2), stroke..strokeWidth = 1.4);
    canvas.drawCircle(c, r * 0.12, Paint()..color = accent.withAlpha((255 * a * (opened ? 1 : 0.5)).round()));
    // 바깥 고리: 바탕 + 진행
    final rr = r * 1.28;
    final ring = Rect.fromCircle(center: c, radius: rr);
    canvas.drawArc(ring, 0, 2 * math.pi, false, stroke..color = ink.withAlpha(((open ? 30 : 16) * dim).round())..strokeWidth = 2);
    final prog = progress.clamp(0.0, 1.0).toDouble();
    if (open && prog > 0) {
      canvas.drawArc(ring, -math.pi / 2, 2 * math.pi * prog, false,
          stroke..color = accent.withAlpha((255 * dim).round())..strokeWidth = 2.6..strokeCap = StrokeCap.round);
    }
    // 해금 눈금: 고리를 가로지르는 짧은 선. 지나면 유물 색, 아니면 옅게.
    if (open && mark >= 0 && mark < 1) {
      final an = -math.pi / 2 + 2 * math.pi * mark;
      final d = Offset(math.cos(an), math.sin(an));
      final reached = prog >= mark - 1e-9;
      canvas.drawLine(
          c + d * (rr - 7),
          c + d * (rr + 7),
          Paint()
            ..strokeWidth = reached ? 2.4 : 1.6
            ..strokeCap = StrokeCap.round
            ..color = (reached ? accent : ink).withAlpha(((reached ? 255 : 120) * dim).round()));
    }
    // 등급 판: 고리 아래쪽 가운데에 호를 따라 늘어선 작은 마름모. 왼쪽부터 완벽으로 푼 만큼 채운다.
    if (open && fullTotal > 0) {
      const gap = 9 * math.pi / 180;
      final h = rr * 0.045 / math.sqrt2; // 한 변이 고리 반지름의 0.045인 마름모의 반대각선
      for (var k = 0; k < fullTotal; k++) {
        // 화면 좌표에서는 각이 클수록 왼쪽이라, 앞 칸일수록 각이 크다
        final an = math.pi / 2 + ((fullTotal - 1) / 2 - k) * gap;
        final d = Offset(math.cos(an), math.sin(an));
        final m = c + d * rr;
        // 고리의 접선·법선에 맞춰 돌려 놓는다
        final t = Offset(-d.dy, d.dx);
        final gem = Path()
          ..moveTo(m.dx + d.dx * h, m.dy + d.dy * h)
          ..lineTo(m.dx + t.dx * h, m.dy + t.dy * h)
          ..lineTo(m.dx - d.dx * h, m.dy - d.dy * h)
          ..lineTo(m.dx - t.dx * h, m.dy - t.dy * h)
          ..close();
        if (k < full) {
          canvas.drawPath(gem, Paint()..color = accent.withAlpha((255 * dim).round()));
        } else {
          // 빈 칸: 고리 선이 비치지 않게 바탕을 깔고 테두리만
          canvas.drawPath(gem, Paint()..color = const Color(0xFF15111F).withAlpha((255 * dim).round()));
          canvas.drawPath(
              gem,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1
                ..strokeJoin = StrokeJoin.round
                ..color = accent.withAlpha((255 * 0.3 * dim).round()));
        }
      }
    }
    // 침식 고리: 바깥쪽 얇은 붉은 고리
    if (open && erode >= 0 && erodeDraw > 0) {
      final er = Rect.fromCircle(center: c, radius: rr + 9);
      final ecol = Color.alphaBlend(red.withAlpha(120), accent);
      final draw = erodeDraw.clamp(0.0, 1.0).toDouble();
      final glow = erodeGlow.clamp(0.0, 1.0).toDouble();
      if (glow > 0) {
        canvas.drawArc(er, -math.pi / 2, 2 * math.pi * draw, false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..color = ecol.withAlpha((150 * glow * dim).round())
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      }
      canvas.drawArc(er, -math.pi / 2, 2 * math.pi * draw, false,
          stroke..color = ecol.withAlpha(((40 + 190 * glow) * dim).round())..strokeWidth = 1.2 + 0.8 * glow..strokeCap = StrokeCap.butt);
      final ep = erode.clamp(0.0, 1.0).toDouble();
      if (ep > 0) {
        canvas.drawArc(er, -math.pi / 2, 2 * math.pi * ep, false,
            stroke..color = ecol.withAlpha((230 * dim).round())..strokeWidth = 1.6..strokeCap = StrokeCap.round);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RelicPainter old) =>
      old.accent != accent ||
      old.open != open ||
      old.opened != opened ||
      old.progress != progress ||
      old.sides != sides ||
      old.mark != mark ||
      old.erode != erode ||
      old.erodeDraw != erodeDraw ||
      old.erodeGlow != erodeGlow ||
      old.dim != dim ||
      old.full != full ||
      old.fullTotal != fullTotal;
}
