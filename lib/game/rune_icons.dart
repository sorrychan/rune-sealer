/// 설명 카드 아이콘. 132×88 좌표계로 그린다 (웹 프로토타입 SVG와 동일).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'game_painter.dart' show gold, cyan, violet, ink, silver, mint;

const _red = Color(0xFFE0445A);

class RuneIconPainter extends CustomPainter {
  final String id;
  const RuneIconPainter(this.id);

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 132, size.height / 88);
    final fill = Paint();
    final st = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    void x(Offset o, double r, Color col) {
      st.color = col;
      c.drawLine(o.translate(-r, -r), o.translate(r, r), st);
      c.drawLine(o.translate(r, -r), o.translate(-r, r), st);
    }

    void dashedCircle(Offset o, double r, double on, double off, Color col) {
      st.color = col;
      final circ = 2 * math.pi * r;
      var d = 0.0;
      while (d < circ) {
        final e = math.min(circ, d + on);
        c.drawArc(Rect.fromCircle(center: o, radius: r), d / r, (e - d) / r, false, st);
        d += on + off;
      }
    }

    switch (id) {
      case 'tutorial':
        for (final dx in [30.0, 48.0, 66.0]) {
          c.drawCircle(Offset(dx, 44), 4, fill..color = gold);
        }
        c.drawLine(const Offset(30, 44), const Offset(66, 44), st..color = gold.withAlpha(128)..strokeWidth = 1);
        st.strokeWidth = 1;
        for (final dx in [92.0, 110.0]) {
          c.drawCircle(Offset(dx, 44), 4, st..color = ink.withAlpha(102));
        }
      case 'release':
        // 겹 테두리 기원 → 봉인 룬 → 차오르는 핵. 기원 둘레에 누르는 원호.
        st.strokeWidth = 2;
        c.drawLine(const Offset(28, 44), const Offset(104, 44), st..color = cyan.withAlpha(110));
        c.drawCircle(const Offset(28, 44), 13, fill..color = const Color(0xFF221A0A));
        c.drawCircle(const Offset(28, 44), 13, st..color = gold);
        c.drawCircle(const Offset(28, 44), 8, st..color = gold.withAlpha(200)..strokeWidth = 1.4);
        c.drawArc(Rect.fromCircle(center: const Offset(28, 44), radius: 20), -math.pi / 2, math.pi * 1.4, false, st..color = ink.withAlpha(190)..strokeWidth = 2.4);
        c.drawCircle(const Offset(66, 44), 10, fill..color = const Color(0xFF1D1608));
        c.drawCircle(const Offset(66, 44), 10, st..color = gold..strokeWidth = 2);
        c.drawCircle(const Offset(104, 44), 12, fill..color = const Color(0xFF15111F));
        c.drawCircle(const Offset(104, 44), 12, st..color = ink.withAlpha(220)..strokeWidth = 1.8);
        c.drawArc(Rect.fromCircle(center: const Offset(104, 44), radius: 17), -math.pi / 2 + 0.1, math.pi - 0.2, false, st..color = gold..strokeWidth = 3);
        c.drawArc(Rect.fromCircle(center: const Offset(104, 44), radius: 17), math.pi / 2 + 0.1, math.pi - 0.2, false, st..color = ink.withAlpha(60)..strokeWidth = 2);
        c.drawCircle(const Offset(104, 44), 5, fill..color = gold.withAlpha(170));
      case 'link':
        for (var d = 0.0; d < 1.0; d += 0.09) {
          c.drawCircle(Offset.lerp(const Offset(46, 44), const Offset(90, 44), d)!, 1.6, fill..color = cyan.withAlpha(160));
        }
        c.drawLine(const Offset(34, 44), const Offset(70, 44), st..color = cyan..strokeWidth = 2.6);
        for (final dx in [30.0, 102.0]) {
          c.drawCircle(Offset(dx, 44), 13, fill..color = const Color(0xFF1D1608));
          c.drawCircle(Offset(dx, 44), 13, st..color = gold..strokeWidth = 2);
        }
        final arrow = Path()
          ..moveTo(64, 36)
          ..lineTo(72, 44)
          ..lineTo(64, 52);
        c.drawPath(arrow, st..color = cyan..strokeWidth = 2);
      case 'conduit':
        st.strokeWidth = 2;
        c.drawLine(const Offset(30, 44), const Offset(102, 44), st..color = cyan.withAlpha(110));
        for (final dx in [30.0, 102.0]) {
          c.drawCircle(Offset(dx, 44), 13, fill..color = const Color(0xFF1D1608));
          c.drawCircle(Offset(dx, 44), 13, st..color = gold..strokeWidth = 2);
        }
        c.drawCircle(const Offset(66, 44), 6, fill..color = const Color(0xFF1A1720));
        c.drawCircle(const Offset(66, 44), 6, st..color = const Color(0xFF9A93A6)..strokeWidth = 1.6);
        c.drawCircle(const Offset(66, 44), 2, fill..color = const Color(0xFF9A93A6));
      case 'tap':
        st.strokeWidth = 2;
        c.drawLine(const Offset(34, 44), const Offset(98, 44), st..color = cyan.withAlpha(128));
        for (final dx in [34.0, 98.0]) {
          c.drawCircle(Offset(dx, 44), 14, fill..color = const Color(0xFF1D1608));
          c.drawCircle(Offset(dx, 44), 14, st..color = gold);
        }
        c.drawCircle(const Offset(34, 44), 24, st..color = ink.withAlpha(128)..strokeWidth = 1);
        c.drawCircle(const Offset(66, 44), 4, fill..color = gold);
      case 'ring':
        c.drawCircle(const Offset(66, 44), 14, fill..color = const Color(0xFF1D1608));
        c.drawCircle(const Offset(66, 44), 14, st..color = gold);
        dashedCircle(const Offset(66, 44), 22, 8, 4, gold);
        dashedCircle(const Offset(66, 44), 30, 8, 4, gold.withAlpha(153));
      case 'curse':
        c.drawCircle(const Offset(66, 44), 16, fill..color = const Color(0xFF240812));
        final star = Path();
        for (var i = 0; i < 8; i++) {
          final an = i * math.pi / 4 - math.pi / 2, r = i.isEven ? 20.0 : 8.5;
          final p = Offset(66 + math.cos(an) * r, 44 + math.sin(an) * r);
          if (i == 0) {
            star.moveTo(p.dx, p.dy);
          } else {
            star.lineTo(p.dx, p.dy);
          }
        }
        star.close();
        c.drawPath(star, st..color = _red);
        x(const Offset(66, 44), 6, _red);
      case 'cut':
        st.color = cyan.withAlpha(153);
        c.drawLine(const Offset(22, 44), const Offset(58, 44), st);
        c.drawLine(const Offset(74, 44), const Offset(110, 44), st);
        c.drawLine(const Offset(54, 74), const Offset(78, 14), st..color = const Color(0xFFCFEEFA)..strokeWidth = 3);
      case 'dir':
        c.drawLine(const Offset(22, 44), const Offset(110, 44), st..color = cyan.withAlpha(77));
        st.color = cyan;
        for (final dx in [40.0, 62.0, 84.0]) {
          final p = Path()
            ..moveTo(dx, 36)
            ..lineTo(dx + 8, 44)
            ..lineTo(dx, 52);
          c.drawPath(p, st);
        }
      case 'absorb':
        c.drawCircle(const Offset(66, 44), 15, fill..color = const Color(0xFF240812));
        c.drawCircle(const Offset(66, 44), 15, st..color = _red);
        dashedCircle(const Offset(66, 44), 26, 3, 5, _red);
        x(const Offset(66, 44), 6, _red);
      case 'reseal':
        c.drawCircle(const Offset(66, 44), 14, fill..color = const Color(0xFF1D1608));
        c.drawCircle(const Offset(66, 44), 14, st..color = gold);
        c.drawCircle(const Offset(66, 44), 22, st..color = violet);
        c.drawCircle(const Offset(66, 44), 31, st..color = violet.withAlpha(102)..strokeWidth = 1.5);
        x(const Offset(110, 26), 6, violet.withAlpha(128));
        final dm = Path()
          ..moveTo(110, 60)
          ..lineTo(104, 68)
          ..lineTo(110, 76)
          ..lineTo(116, 68)
          ..close();
        c.drawPath(dm, st..color = violet.withAlpha(90));
      case 'shell':
        // 왼쪽 수호 룬(육각) → 점선 → 오른쪽 저주 룬에 은백 껍데기
        final hex = Path();
        for (var k = 0; k < 6; k++) {
          final a = -math.pi / 2 + k * math.pi / 3;
          final pt = Offset(30 + math.cos(a) * 15, 44 + math.sin(a) * 15);
          if (k == 0) {
            hex.moveTo(pt.dx, pt.dy);
          } else {
            hex.lineTo(pt.dx, pt.dy);
          }
        }
        hex.close();
        c.drawPath(hex, fill..color = const Color(0xFF161A22));
        c.drawPath(hex, st..color = silver);
        c.drawArc(Rect.fromCircle(center: const Offset(30, 44), radius: 6), -math.pi * 0.85, math.pi * 0.7, false, st);
        _dashedLine(c, const Offset(50, 44), const Offset(80, 44), 3, 4, st..color = silver.withAlpha(170));
        c.drawCircle(const Offset(102, 44), 12, fill..color = const Color(0xFF240812));
        c.drawCircle(const Offset(102, 44), 12, st..color = _red);
        x(const Offset(102, 44), 4.5, _red);
        c.drawCircle(const Offset(102, 44), 19, st..color = silver);
      case 'purify':
        // 왼쪽 정화 룬(삼각) → 점선 길 → 가운데 룬에서 터져 오른쪽 붉은 선을 지운다
        final tri = Path()
          ..moveTo(24, 32)
          ..lineTo(36, 54)
          ..lineTo(12, 54)
          ..close();
        c.drawPath(tri, fill..color = const Color(0xFF10201C));
        c.drawPath(tri, st..color = mint);
        for (final dx in [44.0, 52.0, 60.0]) {
          c.drawCircle(Offset(dx, 44), 1.6, fill..color = mint.withAlpha(150));
        }
        c.drawCircle(const Offset(72, 44), 9, fill..color = const Color(0xFF1D1608));
        c.drawCircle(const Offset(72, 44), 9, st..color = gold);
        c.drawCircle(const Offset(72, 44), 16, st..color = mint.withAlpha(170));
        c.drawLine(const Offset(81, 44), const Offset(118, 44), st..color = _red.withAlpha(90)..strokeWidth = 5);
        st.strokeWidth = 2;
        for (var x0 = 86.0; x0 < 116; x0 += 8) {
          c.drawLine(Offset(x0, 44), Offset(x0 + 3, 40), st..color = _red);
        }
      case 'deflect':
        final dm = Path()
          ..moveTo(66, 26)
          ..lineTo(82, 44)
          ..lineTo(66, 62)
          ..lineTo(50, 44)
          ..close();
        c.drawPath(dm, fill..color = const Color(0xFF1A1230));
        c.drawPath(dm, st..color = violet);
        c.drawLine(const Offset(18, 44), const Offset(48, 44), st..color = gold);
        st.color = violet;
        _dashedLine(c, const Offset(82, 40), const Offset(114, 20), 3, 4, st);
        _dashedLine(c, const Offset(82, 48), const Offset(114, 68), 3, 4, st);
    }
  }

  void _dashedLine(Canvas c, Offset a, Offset b, double on, double off, Paint p) {
    final len = (b - a).distance;
    final u = (b - a) / len;
    var d = 0.0;
    while (d < len) {
      c.drawLine(a + u * d, a + u * math.min(len, d + on), p);
      d += on + off;
    }
  }

  @override
  bool shouldRepaint(covariant RuneIconPainter old) => old.id != id;
}
