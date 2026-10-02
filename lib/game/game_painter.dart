/// 보드 렌더링 (V2). 배경은 Picture로 캐시하고, 파티클은 ParticlePool이 1 드로우콜로 그린다.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/ghost_finger.dart';
import '../app/theme.dart' show accentOf;
import '../core/v2/hint.dart';
import '../core/v2/level.dart';
import '../levels/campaign.dart';
import 'game_controller.dart';
import 'particle_pool.dart';

const _tau = math.pi * 2;
const gold = Color(0xFFD9AE5F);
const cyan = Color(0xFF7FD4E8);
const red = Color(0xFFD4485C);
const violet = Color(0xFFA987F0);
const ink = Color(0xFFEFE4CF);

/// 수호 룬·껍데기의 규칙 색.
const silver = Color(0xFFCFD6E4);

/// 정화 룬·정화의 규칙 색.
const mint = Color(0xFFA9F1D5);

/// 통로(무채색).
const ash = Color(0xFF9A93A6);

Color _a(Color c, double alpha) => c.withAlpha((alpha.clamp(0.0, 1.0) * 255).round());

class GamePainter extends CustomPainter {
  final GameController g;
  GamePainter(this.g) : super(repaint: g);

  static ui.Picture? _bg;
  static Size? _bgSize;

  ui.Picture _background(Size size) {
    if (_bg != null && _bgSize == size) return _bg!;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final cx = size.width / 2, cy = g.oy + g.boardSize / 2;
    c.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(cx, cy),
          math.max(size.width, size.height) * 0.75,
          const [Color(0xFF231C35), Color(0xFF161121), Color(0xFF0D0A15)],
          const [0, 0.6, 1],
        ),
    );
    final rnd = math.Random(7);
    final dot = Paint();
    for (var i = 0; i < 700; i++) {
      final light = rnd.nextDouble() < 0.5;
      dot.color = _a(light ? const Color(0xFFFFE6C8) : Colors.black, 0.012 + rnd.nextDouble() * 0.02);
      c.drawCircle(Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height), 0.5 + rnd.nextDouble() * 2, dot);
    }
    c.drawCircle(
      Offset(cx, cy),
      g.boardSize * 0.57,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = _a(gold, 0.07),
    );
    _bg = rec.endRecording();
    _bgSize = size;
    return _bg!;
  }

  /// 핵의 색 = 유물 강조색 (핵이 곧 유물이다).
  Color get _coreColor => accentOf(g.stage.chapter.id);

  @override
  void paint(Canvas canvas, Size size) {
    g.setSize(size.width, size.height);
    canvas.drawPicture(_background(size));

    canvas.save();
    if (g.shakeT > 0) {
      final r = math.Random();
      canvas.translate((r.nextDouble() - 0.5) * 8 * g.shakeT, (r.nextDouble() - 0.5) * 8 * g.shakeT);
    }
    _sealCircle(canvas);
    _lines(canvas);
    _linkDrag(canvas);
    _energies(canvas);
    _nodes(canvas);
    _orbs(canvas);
    g.particles.draw(canvas, g.atlas);
    _hint(canvas);
    _shellDrag(canvas);
    if (GameController.showHitAreas) {
      final hp = Paint()..color = const Color(0x3300FF88);
      for (var i = 0; i < g.level.nodes.length; i++) {
        canvas.drawCircle(g.pos(i), g.hitRadius, hp);
      }
    }
    canvas.restore();

    _hud(canvas, size);
    if (g.failFlash > 0) canvas.drawRect(Offset.zero & size, Paint()..color = _a(const Color(0xFF781423), g.failFlash * 0.12));
    if (g.levelFade > 0) canvas.drawRect(Offset.zero & size, Paint()..color = _a(const Color(0xFF0D0A15), g.levelFade));
  }

  // ── 바깥 봉인진: 핵이 찬 만큼 밝아진다 ──
  void _sealCircle(Canvas c) {
    final cx = g.width / 2, cy = g.oy + g.boardSize / 2, r0 = g.boardSize * 0.53;
    final done = g.world.got / math.max(1, g.level.need);
    c.save();
    c.translate(cx, cy);
    c.rotate(g.time * 0.03);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _a(gold, 0.06 + math.min(1.0, done) * 0.1);
    final path = Path();
    for (var i = 0; i < 48; i++) {
      final an = i * _tau / 48, l = i % 4 == 0 ? 9.0 : 4.0;
      path.moveTo(math.cos(an) * r0, math.sin(an) * r0);
      path.lineTo(math.cos(an) * (r0 - l), math.sin(an) * (r0 - l));
    }
    c.drawPath(path, p);
    c.restore();
    if (g.winRing > 0) {
      // 완벽이면 금빛 고리와 네 갈래 별(회로의 완벽 표시와 같은 모양), 아니면 은빛 고리만
      final t = math.min(1.0, g.winRing / 1.2);
      final perfect = g.winPerfect;
      c.drawCircle(
        Offset(cx, cy),
        r0 * (0.3 + t * 0.9),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _a(perfect ? const Color(0xFFE6C88C) : silver, (1 - t) * 0.6),
      );
      g.atlas.drawGlow(c, perfect ? GlowColor.gold : GlowColor.silver, Offset(cx, cy), g.boardSize * (0.25 + t * 0.35), (1 - t) * 0.25);
      if (perfect) {
        final a = math.min(1.0, g.winRing / 0.25) * (1 - math.max(0.0, (g.winRing - 1.1) / 0.6)).clamp(0.0, 1.0);
        final L = g.runeRadius * (0.5 + 0.3 * math.min(1.0, g.winRing / 0.4));
        final star = Paint()
          ..color = _a(gold, a)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round;
        c.drawLine(Offset(cx - L, cy), Offset(cx + L, cy), star);
        c.drawLine(Offset(cx, cy - L), Offset(cx, cy + L), star);
      }
    }
  }

  /// 힘을 다 쓴 룬 (깨진 봉인 룬, 전달한 통로, 해방된 기원).
  bool _spentAt(int i) => g.world.broken[i] || g.world.relayed[i];

  // ── 레이라인과 점선 자리 ──
  void _lines(Canvas c) {
    final R = g.runeRadius;
    final w = g.world;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var k = 0; k < g.level.lineCount; k++) {
      final ia = w.lineA[k], ib = w.lineB[k];
      final na = g.level.nodes[ia], nb = g.level.nodes[ib];
      final a = g.pos(ia), b = g.pos(ib);
      final ev = g.lineVis[k];
      final len = (b - a).distance;
      if (len <= 0) continue;
      final u = (b - a) / len;

      if (w.cut[k]) {
        if (ev.cutT > 0) {
          final cut = Offset(ev.cx, ev.cy);
          final gp = (1 - ev.cutT) * 0.6;
          stroke
            ..color = _a(cyan, ev.cutT * 0.5)
            ..strokeWidth = 1.5;
          c.drawLine(a + (cut - a) * gp, cut - (cut - a) * 0.05, stroke);
          c.drawLine(b + (cut - b) * gp, cut - (cut - b) * 0.05, stroke);
        }
        continue;
      }
      if (w.off[k]) {
        // 아직 잇지 않은 점선 자리: 성긴 청록 점 + 양끝의 작은 눈금
        final p = Paint()..color = _a(cyan, 0.42 + 0.1 * math.sin(g.time * 1.6 + k));
        for (var d = R * 1.1; d < len - R * 1.1; d += 9) {
          c.drawCircle(a + u * d, 1.4, p);
        }
        final n = Offset(-u.dy, u.dx) * 4;
        stroke
          ..color = _a(cyan, 0.5)
          ..strokeWidth = 1.4;
        for (final m in [a + u * (R * 1.05), b - u * (R * 1.05)]) {
          c.drawLine(m - n, m + n, stroke);
        }
        // 끊긴 자리의 흔적: 다시 그으면 이어진다
        if (!w.released) {
          stroke
            ..color = _a(cyan, 0.22)
            ..strokeWidth = 1;
          _dashedLine(c, a + u * (R * 1.6), b - u * (R * 1.6), 2, 7, stroke);
        }
        continue;
      }
      if (ev.failT > 0) {
        stroke
          ..color = _a(red, ev.failT * 0.7)
          ..strokeWidth = 6;
        c.drawLine(a, b, stroke);
      }
      if (ev.vpulse > 0) {
        stroke
          ..color = _a(violet, ev.vpulse * 0.55)
          ..strokeWidth = 3;
        c.drawLine(a, b, stroke);
      }
      if (ev.purT > 0) {
        // 정화된 순간의 잔광 (붉은 선을 끊으려 했을 때도 짧게 깜빡인다)
        stroke
          ..color = _a(w.cursed[k] ? red : mint, ev.purT * 0.6)
          ..strokeWidth = 4;
        c.drawLine(a, b, stroke);
      }
      if (ev.linkT > 0) {
        stroke
          ..color = _a(cyan, ev.linkT * 0.6)
          ..strokeWidth = 5;
        c.drawLine(a, b, stroke);
      }
      if (w.cursed[k]) {
        // 붉은 선: 붉은 후광 위에 어두운 심, 안쪽으로 가시가 돋는다
        stroke
          ..color = _a(red, 0.22 + 0.06 * math.sin(g.time * 3 + k))
          ..strokeWidth = 7;
        c.drawLine(a, b, stroke);
        stroke
          ..color = _a(const Color(0xFF3A0A12), 0.9)
          ..strokeWidth = 2.5;
        c.drawLine(a, b, stroke);
        final nR = Offset(-u.dy, u.dx);
        stroke
          ..color = _a(red, 0.8)
          ..strokeWidth = 1.4;
        for (var dd = R * 1.1; dd < len - R; dd += 9) {
          final m = a + u * dd;
          final side = ((dd / 9).floor().isEven ? 1 : -1) * 4.0;
          c.drawLine(m, m + nR * side, stroke);
        }
        continue;
      }
      final directed = w.lineDirected[k];
      final spent = _spentAt(ia) && _spentAt(ib);
      final toCurse = w.isCurseLikeAt(ib) || (!directed && w.isCurseLikeAt(ia));
      final touchD = na.type == RuneType.deflect || nb.type == RuneType.deflect;
      var col = toCurse ? const Color(0xFFE0445A) : (touchD ? violet : cyan);
      if (spent) col = gold;
      stroke
        ..color = _a(col, spent ? 0.07 : 0.16)
        ..strokeWidth = 2.5;
      c.drawLine(a, b, stroke);
      if (spent) continue;
      if (directed) {
        // 흐르는 화살표 a → b
        const gap = 22.0;
        final off = (g.time * 22) % gap;
        stroke
          ..color = _a(col, 0.5)
          ..strokeWidth = 1.6;
        final path = Path();
        final n = Offset(-u.dy, u.dx);
        for (var dd = R + off; dd < len - R; dd += gap) {
          final m = a + u * dd;
          path.moveTo(m.dx - u.dx * 4 + n.dx * 4, m.dy - u.dy * 4 + n.dy * 4);
          path.lineTo(m.dx, m.dy);
          path.lineTo(m.dx - u.dx * 4 - n.dx * 4, m.dy - u.dy * 4 - n.dy * 4);
        }
        c.drawPath(path, stroke);
      } else {
        // 양방향: 은은한 흐름
        stroke
          ..color = _a(col, 0.32 + 0.08 * math.sin(g.time * 1.5 + k))
          ..strokeWidth = 1.5;
        _dashedLine(c, a + u * R, b - u * R, 2, 8, stroke);
      }
      // 굴절 룬이 튕겨 보낼 방향: 그 룬에 닿은 선마다 룬 바로 바깥에 바깥쪽을 가리키는 작은 보라 화살촉
      if (touchD) {
        if (na.type == RuneType.deflect && w.sh[ia] > 0) _deflectTip(c, a, u, R, stroke);
        if (nb.type == RuneType.deflect && w.sh[ib] > 0) _deflectTip(c, b, -u, R, stroke);
      }
    }
  }

  void _deflectTip(Canvas c, Offset from, Offset u, double R, Paint stroke) {
    final n = Offset(-u.dy, u.dx);
    final m = from + u * (R * 1.45 + 1.5 * math.sin(g.time * 3));
    final path = Path()
      ..moveTo(m.dx - u.dx * 4 + n.dx * 3.5, m.dy - u.dy * 4 + n.dy * 3.5)
      ..lineTo(m.dx, m.dy)
      ..lineTo(m.dx - u.dx * 4 - n.dx * 3.5, m.dy - u.dy * 4 - n.dy * 3.5);
    c.drawPath(path, stroke..color = _a(violet, 0.85)..strokeWidth = 1.6);
  }

  void _dashedLine(Canvas c, Offset a, Offset b, double on, double off, Paint p) {
    final len = (b - a).distance;
    if (len <= 0) return;
    final u = (b - a) / len;
    var d = 0.0;
    while (d < len) {
      final e = math.min(len, d + on);
      c.drawLine(a + u * d, a + u * e, p);
      d += on + off;
    }
  }

  /// 점선을 따라 끄는 중: 손가락까지 옅은 선, 이을 수 있는 짝 룬에 고리.
  void _linkDrag(Canvas c) {
    final from = g.linkFrom, at = g.linkPos;
    if (from < 0 || at == null) return;
    final R = g.runeRadius;
    final a = g.pos(from);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawLine(a, at, stroke..color = _a(cyan, 0.35)..strokeWidth = 2);
    final over = g.nodeAt(at.dx, at.dy);
    for (final s in g.level.slots) {
      if (!s.touches(from)) continue;
      final o = s.other(from);
      final hot = o == over;
      c.drawCircle(g.pos(o), R * (hot ? 1.3 : 1.15), stroke..color = _a(cyan, hot ? 0.8 : 0.35)..strokeWidth = hot ? 2.2 : 1.4);
    }
  }

  // ── 이동 중인 힘 ──
  void _energies(Canvas c) {
    final R = g.runeRadius;
    for (final q in g.world.queue) {
      final k = math.min(1.0, (g.clock - q.start) / q.duration);
      if (k < 0) continue;
      final na = g.level.nodes[q.from], nb = g.level.nodes[q.to];
      final pos = Offset(g.px(na.x + (nb.x - na.x) * k), g.py(na.y + (nb.y - na.y) * k));
      g.atlas.drawGlow(c, q.violet ? GlowColor.violet : GlowColor.gold, pos, R * 0.55, 0.85);
      c.drawCircle(pos, 2.5, Paint()..color = q.violet ? const Color(0xFFD6C6FB) : const Color(0xFFF3DFB4));
    }
  }

  // ── 룬 ──
  void _glyph(Canvas c, int glyph, double R, Paint p) {
    final path = Path();
    switch (glyph) {
      case 0:
        for (var i = 0; i < 3; i++) {
          final an = -math.pi / 2 + i * _tau / 3;
          final pt = Offset(math.cos(an) * R, math.sin(an) * R);
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();
        path.moveTo(0, -R);
        path.lineTo(0, R * 0.5);
      case 1:
        path.moveTo(-R, 0);
        path.lineTo(R, 0);
        path.moveTo(0, -R);
        path.lineTo(0, R);
      case 2:
        path.moveTo(0, -R);
        path.lineTo(0, R);
        path.moveTo(-R * .7, -R * .3);
        path.lineTo(0, R * .2);
        path.lineTo(R * .7, -R * .3);
      default:
        path.moveTo(0, -R);
        path.lineTo(R * .8, 0);
        path.lineTo(0, R);
        path.lineTo(-R * .8, 0);
        path.close();
    }
    c.drawPath(path, p);
  }

  void _nodes(Canvas c) {
    final R = g.runeRadius;
    final w = g.world;
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < g.level.nodes.length; i++) {
      final n = g.level.nodes[i];
      final v = g.vis[i];
      var p = g.pos(i);
      if (v.wob > 0) p = p.translate(math.sin(g.time * 50) * v.wob * 3, 0);
      c.save();
      c.translate(p.dx, p.dy);
      // 누르는 동안 살짝 눌려 작아진다 (감각 계획 2단계)
      if (v.press > 0) c.scale(1 - 0.1 * v.press);
      switch (w.typeOf(i)) {
        case RuneType.source:
          _source(c, i, R, v, fill, stroke);
        case RuneType.core:
          _core(c, R, v, fill, stroke);
        case RuneType.conduit:
          final done = w.relayed[i];
          if (v.flash > 0) g.atlas.drawGlow(c, GlowColor.gold, Offset.zero, R * 0.9, v.flash * 0.4);
          c.drawCircle(Offset.zero, R * 0.3, fill..color = const Color(0xFF1A1720));
          c.drawCircle(Offset.zero, R * 0.3, stroke..color = _a(done ? gold : ash, done ? 0.6 : 0.9)..strokeWidth = 1.6);
          c.drawCircle(Offset.zero, R * 0.1, Paint()..color = _a(done ? gold : ash, 0.9));
        case RuneType.purifier:
          final placed = w.drop[i] >= 0 || g.orbDrag == i;
          if (!w.spent[i]) {
            g.atlas.drawGlow(c, GlowColor.mint, Offset.zero, R * 1.5, 0.16 + 0.05 * math.sin(g.time * 2.4));
            // 구슬이 갈 수 있는 길: 다음 룬 쪽으로 옅은 점
            var prev = p;
            for (final q in n.path) {
              final next = g.pos(q);
              for (var f = 0.25; f < 0.9; f += 0.25) {
                c.drawCircle(Offset.lerp(prev, next, f)! - p, 1.6, Paint()..color = _a(mint, 0.4));
              }
              prev = next;
            }
          }
          final tri = Path()
            ..moveTo(0, -R * .8)
            ..lineTo(R * .7, R * .45)
            ..lineTo(-R * .7, R * .45)
            ..close();
          c.drawPath(tri, fill..color = const Color(0xFF10201C));
          c.drawPath(tri, stroke..color = _a(mint, w.spent[i] ? 0.25 : (placed ? 0.5 : 1))..strokeWidth = 1.8);
          if (!w.spent[i] && !placed) c.drawCircle(Offset(0, R * 0.05), R * 0.2, Paint()..color = _a(mint, 0.9));
        case RuneType.curse:
        case RuneType.shield:
          g.atlas.drawGlow(c, GlowColor.red, Offset.zero, R * 1.5, 0.14 + 0.05 * math.sin(g.time * 2.5) + v.cursed * 0.4 + v.flash * 0.2);
          c.drawCircle(Offset.zero, R * 0.74, fill..color = const Color(0xFF240812));
          c.drawCircle(Offset.zero, R * 0.74, stroke..color = red..strokeWidth = 1.8);
          c.save();
          c.rotate(g.time * 0.3);
          c.drawLine(Offset(-R * .3, -R * .3), Offset(R * .3, R * .3), stroke);
          c.drawLine(Offset(R * .3, -R * .3), Offset(-R * .3, R * .3), stroke);
          c.restore();
          if (n.type == RuneType.shield && w.sh[i] > 0) {
            c.save();
            c.rotate(-g.time * 0.4);
            _dashedCircle(c, R * 1.02, 3, 6, stroke..color = _a(red, 0.8)..strokeWidth = 1.8);
            c.restore();
          }
        case RuneType.deflect:
          final live = w.sh[i] > 0;
          if (live) g.atlas.drawGlow(c, GlowColor.violet, Offset.zero, R * 1.4, 0.14 + v.flash * 0.3);
          c.rotate(g.time * (live ? 0.5 : 0.1));
          final diamond = Path()
            ..moveTo(0, -R * .85)
            ..lineTo(R * .72, 0)
            ..lineTo(0, R * .85)
            ..lineTo(-R * .72, 0)
            ..close();
          c.drawPath(diamond, fill..color = const Color(0xFF1A1230));
          c.drawPath(diamond, stroke..color = _a(violet, live ? 1 : 0.3)..strokeWidth = 1.8);
          stroke.color = _a(violet, live ? 0.45 : 0.15);
          c.drawLine(Offset(0, -R * .85), Offset(0, R * .85), stroke);
          c.drawLine(Offset(-R * .72, 0), Offset(R * .72, 0), stroke);
        case RuneType.warden:
          final has = g.shells > 0;
          if (has) g.atlas.drawGlow(c, GlowColor.silver, Offset.zero, R * 1.5, 0.16 + 0.05 * math.sin(g.time * 2.2));
          final hex = Path();
          for (var k = 0; k < 6; k++) {
            final a = -math.pi / 2 + k * math.pi / 3;
            final pt = Offset(math.cos(a) * R * 0.82, math.sin(a) * R * 0.82);
            if (k == 0) {
              hex.moveTo(pt.dx, pt.dy);
            } else {
              hex.lineTo(pt.dx, pt.dy);
            }
          }
          hex.close();
          c.drawPath(hex, fill..color = const Color(0xFF161A22));
          c.drawPath(hex, stroke..color = _a(silver, has ? 1 : 0.3)..strokeWidth = 1.8);
          // 남은 껍데기 수만큼 안쪽에 호를 겹친다
          for (var k = 0; k < g.shells; k++) {
            c.drawArc(Rect.fromCircle(center: Offset.zero, radius: R * (0.22 + k * 0.17)), -math.pi * 0.85, math.pi * 0.7, false,
                stroke..color = _a(silver, 0.9)..strokeWidth = 1.6);
          }
        case RuneType.seal:
          if (w.broken[i]) {
            _dashedCircle(c, R * 0.7, 2, 5, stroke..color = _a(gold, 0.14 + v.flash * 0.45)..strokeWidth = 1.3);
          } else {
            g.atlas.drawGlow(c, GlowColor.gold, Offset.zero, R * 1.45, 0.12 + 0.04 * math.sin(g.time * 1.8 + n.x * 9) + v.flash * 0.25);
            if (v.vflash > 0) g.atlas.drawGlow(c, GlowColor.violet, Offset.zero, R * 1.6, v.vflash * 0.4);
            c.drawCircle(Offset.zero, R * 0.7, fill..color = const Color(0xFF1D1608));
            c.drawCircle(Offset.zero, R * 0.7, stroke..color = gold..strokeWidth = 1.8);
            _glyph(c, v.glyph, R * 0.34, stroke..strokeWidth = 1.6);
            for (var k = 1; k < w.hp[i]; k++) {
              c.save();
              c.rotate(g.time * (k.isOdd ? 0.35 : -0.3));
              _dashedCircle(c, R * (0.7 + k * 0.22), R * 0.34, R * 0.16, stroke..color = _a(gold, 0.7 - k * 0.12)..strokeWidth = 1.8);
              c.restore();
            }
          }
      }
      // 껍데기: 룬 종류와 무관하게 바깥에 은백 실선 고리 (집어 든 한 겹은 빼고)
      final sh = w.shell[i] - (g.shellFrom == i && g.shellDrag != null ? 1 : 0);
      for (var k = 0; k < sh; k++) {
        final rr = R * (1.18 + k * 0.16);
        g.atlas.drawGlow(c, GlowColor.silver, Offset.zero, rr * 1.25, 0.10);
        c.drawCircle(Offset.zero, rr, stroke..color = _a(silver, 0.9)..strokeWidth = 2);
      }
      if (v.vring > 0) {
        c.drawCircle(Offset.zero, R * (0.7 + (1 - v.vring) * 1.1), stroke..color = _a(violet, v.vring * 0.7)..strokeWidth = 2);
      }
      if (v.cursed > 0 && w.typeOf(i) == RuneType.core) {
        c.drawCircle(Offset.zero, R * (1.0 + (1 - v.cursed) * 0.6), stroke..color = _a(red, v.cursed * 0.7)..strokeWidth = 2);
      }
      c.restore();
    }
  }

  /// 기원 룬: 봉인 룬의 큰 형태(겹 테두리). 누르는 동안 둘레에 원호가 차오른다. 해방되면 흐려진다.
  void _source(Canvas c, int i, double R, NodeVis v, Paint fill, Paint stroke) {
    final done = g.world.released;
    final r = R * 0.86;
    if (!done) {
      g.atlas.drawGlow(c, GlowColor.gold, Offset.zero, R * 1.8, 0.2 + 0.06 * math.sin(g.time * 2.2) + v.flash * 0.3);
    } else if (v.flash > 0) {
      g.atlas.drawGlow(c, GlowColor.gold, Offset.zero, R * 2.2, v.flash * 0.5);
    }
    c.drawCircle(Offset.zero, r, fill..color = const Color(0xFF221A0A));
    c.drawCircle(Offset.zero, r, stroke..color = _a(gold, done ? 0.35 : 1)..strokeWidth = 2);
    c.drawCircle(Offset.zero, r * 0.72, stroke..color = _a(gold, done ? 0.25 : 0.8)..strokeWidth = 1.4);
    // 안쪽 문양: 여덟 갈래 빛살
    final ray = Paint()
      ..color = _a(gold, done ? 0.25 : 0.7)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (var k = 0; k < 8; k++) {
      final an = k * _tau / 8 + g.time * 0.2;
      c.drawLine(Offset(math.cos(an), math.sin(an)) * r * 0.18, Offset(math.cos(an), math.sin(an)) * r * (k.isEven ? 0.5 : 0.36), ray);
    }
    if (g.holdNode == i) {
      final t = g.holdT.clamp(0.0, 1.0);
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: R * 1.25), -math.pi / 2, _tau * t, false,
          stroke..color = _a(const Color(0xFFF3DFB4), 0.95)..strokeWidth = 3);
      g.atlas.drawGlow(c, GlowColor.gold, Offset.zero, R * (1.6 + t), 0.2 + 0.3 * t);
    }
  }

  /// 핵: 유물 강조색의 빈 원. need칸으로 나뉜 고리가 받은 힘만큼 차오른다.
  void _core(Canvas c, double R, NodeVis v, Paint fill, Paint stroke) {
    final col = _coreColor;
    final need = math.max(1, g.level.need);
    final got = g.world.got;
    final full = got >= need;
    g.atlas.drawGlow(c, GlowColor.gold, Offset.zero, R * 1.7, 0.08 + (full ? 0.25 : 0) + v.core * 0.35);
    c.drawCircle(Offset.zero, R * 0.78, fill..color = Color.alphaBlend(_a(col, 0.1 + 0.25 * math.min(1.0, got / need)), const Color(0xFF15111F)));
    c.drawCircle(Offset.zero, R * 0.78, stroke..color = _a(col, 0.9)..strokeWidth = 1.8);
    // need칸 고리
    const gapA = 0.18;
    final seg = _tau / need;
    for (var k = 0; k < need; k++) {
      final on = k < got;
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: R * 1.05), -math.pi / 2 + k * seg + gapA / 2, seg - gapA, false,
          stroke..color = on ? col : _a(ink, 0.42 + 0.08 * math.sin(g.time * 2 + k))..strokeWidth = on ? 3.4 : 2.6);
    }
    // 가운데: 빈 원이 찬 만큼 채워진다
    final f = math.min(1.0, got / need);
    if (f > 0) c.drawCircle(Offset.zero, R * 0.55 * f, Paint()..color = _a(col, 0.55 + 0.35 * v.core));
  }

  /// 정화 구슬: 끌고 있거나 놓아 둔 구슬, 경로, 해방하면 터질 룬과 거기서 정화될 붉은 선·저주.
  void _orbs(Canvas c) {
    final R = g.runeRadius;
    final w = g.world;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var p = 0; p < g.level.nodes.length; p++) {
      if (!g.level.nodes[p].isPurifier || w.spent[p]) continue;
      final at = g.orbPosOf(p);
      if (at == null) continue;
      final dragging = g.orbDrag == p;
      final slot = dragging ? g.orbSlot : w.drop[p] + 1;
      if (dragging) {
        final stops = g.orbStops(p);
        for (var j = 0; j + 1 < stops.length; j++) {
          c.drawLine(stops[j], stops[j + 1], stroke..color = _a(mint, 0.22)..strokeWidth = 2);
        }
      }
      final burst = g.burstAt(p, slot);
      if (burst >= 0) {
        final a = dragging ? 0.55 : 0.3;
        for (final k in w.inc[burst]) {
          if (w.isSlot(k)) continue;
          if (w.cursed[k]) c.drawLine(g.pos(w.lineA[k]), g.pos(w.lineB[k]), stroke..color = _a(mint, a)..strokeWidth = 3);
          final o = w.otherEnd(k, burst);
          if (w.isCurseLikeAt(o)) c.drawCircle(g.pos(o), R * 1.1, stroke..color = _a(mint, a)..strokeWidth = 1.6);
        }
        if (w.isCurseLikeAt(burst)) c.drawCircle(g.pos(burst), R * 1.1, stroke..color = _a(mint, a)..strokeWidth = 1.6);
        c.drawCircle(g.pos(burst), R * (1.3 + 0.08 * math.sin(g.time * 8)), stroke..color = _a(mint, dragging ? 0.85 : 0.5)..strokeWidth = 2);
      }
      g.atlas.drawGlow(c, GlowColor.mint, at, R * 1.6, dragging ? 0.5 : 0.35);
      c.drawCircle(at, R * 0.42, Paint()..color = _a(mint, 0.95));
    }
  }

  /// 끌고 있는 껍데기. 놓을 수 있는 룬 위에서는 그 룬에 고리를 미리 보여준다.
  void _shellDrag(Canvas c) {
    final drag = g.shellDrag;
    if (drag == null) return;
    final R = g.runeRadius;
    final over = g.nodeAt(drag.dx, drag.dy);
    if (over >= 0 && over != g.shellFrom && g.world.canShell(over) && !g.level.nodes[over].isWarden) {
      c.drawCircle(
          g.pos(over),
          R * 1.2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = _a(silver, 0.55));
    }
    g.atlas.drawGlow(c, GlowColor.silver, drag, R * 1.3, 0.5);
    c.drawCircle(
        drag,
        R * 0.62,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = silver);
  }

  void _dashedCircle(Canvas c, double r, double on, double off, Paint p) {
    final circ = _tau * r;
    var d = 0.0;
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);
    while (d < circ) {
      final e = math.min(circ, d + on);
      c.drawArc(rect, d / r, (e - d) / r, false, p);
      d += on + off;
    }
  }

  // ── 힌트 ──
  void _hint(Canvas c) {
    _hintUndo(c);
    final v = g.hintView;
    if (v == null) return;
    final t = g.isTutorial ? g.idleT - GameController.hintDelay : g.idleT;
    final ph = (t % 2) / 2;
    final R = g.runeRadius;
    final m = v.move;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final w = g.world;
    if (v.level <= 1) {
      // 1단계는 HUD에서 행동의 종류만 짚어 준다(_hud). 해방은 HUD 줄이 없으니 기원 룬이 맥동한다.
      if (m.kind == MoveKind.release) {
        c.drawCircle(g.pos(m.index), R * (1.3 + 0.25 * math.sin(ph * _tau)), stroke..color = _a(gold, 0.55)..strokeWidth = 2);
      }
      return;
    }
    if (v.level == 2) {
      // 2단계: 정답이 속한 대칭 자리들을 함께, 은은하게
      final a = 0.22 + 0.22 * math.sin(ph * 2 * math.pi);
      final col = switch (m.kind) {
        MoveKind.shell => silver,
        MoveKind.cut || MoveKind.link => const Color(0xFFBEE6F5),
        MoveKind.launch => mint,
        MoveKind.release => gold,
      };
      for (final i in g.hintGroup(m)) {
        if (m.kind == MoveKind.cut || m.kind == MoveKind.link) {
          final k = m.kind == MoveKind.cut ? i : w.baseLines + i;
          final p0 = g.pos(w.lineA[k]), p1 = g.pos(w.lineB[k]);
          c.drawLine(Offset.lerp(p0, p1, 0.3)!, Offset.lerp(p0, p1, 0.7)!, stroke..color = _a(col, a + 0.1)..strokeWidth = 6);
        } else {
          c.drawCircle(g.pos(i), R * 1.25, stroke..color = _a(col, a)..strokeWidth = 2);
        }
      }
      return;
    }
    // 3단계(그리고 도입 판의 길잡이): 정확한 한 수
    switch (m.kind) {
      case MoveKind.release:
        // 유령 손가락이 기원 룬을 누르고 있고, 원호가 차오른다
        final at = g.pos(m.index);
        final press = ph < 0.15 ? ph / 0.15 : (ph > 0.85 ? (1 - ph) / 0.15 : 1.0);
        final fillT = ((ph - 0.15) / 0.6).clamp(0.0, 1.0);
        if (fillT > 0) {
          c.drawArc(Rect.fromCircle(center: at, radius: R * 1.25), -math.pi / 2, _tau * fillT, false, stroke..color = _a(ink, 0.5)..strokeWidth = 2);
        }
        paintGhostFinger(c, at, press: press, opacity: 0.9, size: R * 0.75);
      case MoveKind.link:
        // 점선 자리를 따라 흐르는 청록 점 + 양끝 고리
        final k = w.baseLines + m.index;
        final a = g.pos(w.lineA[k]), b = g.pos(w.lineB[k]);
        c.drawLine(a, b, stroke..color = _a(cyan, 0.25)..strokeWidth = 4);
        c.drawCircle(Offset.lerp(a, b, ph)!, R * 0.22, Paint()..color = _a(cyan, 0.9));
        c.drawCircle(a, R * 1.15, stroke..color = _a(cyan, 0.35 + 0.3 * (1 - ph))..strokeWidth = 1.6);
        c.drawCircle(b, R * 1.15, stroke..color = _a(cyan, 0.25 + 0.4 * ph)..strokeWidth = 1.6);
      case MoveKind.launch:
        // 정화 룬의 고리 + 구슬을 놓을 룬까지 길을 따라 흐르는 민트 점
        final path = g.level.nodes[m.index].path;
        final stops = <Offset>[g.pos(m.index), for (var j = 0; j <= m.arg && j < path.length; j++) g.pos(path[j])];
        final total = ph * (stops.length - 1);
        final seg = math.min(stops.length - 2, total.floor());
        final dot = Offset.lerp(stops[seg], stops[seg + 1], total - seg)!;
        c.drawCircle(stops.first, R * 1.15, stroke..color = _a(mint, 0.35 + 0.3 * (1 - ph))..strokeWidth = 1.6);
        c.drawCircle(dot, R * 0.24, Paint()..color = _a(mint, 0.9));
        c.drawCircle(stops.last, R * 1.2, stroke..color = _a(mint, 0.25 + 0.4 * ph)..strokeWidth = 1.6);
      case MoveKind.shell:
        // 수호 룬에서 대상 룬으로 흘러가는 은백 점 + 대상 룬의 고리
        final wi = g.level.nodes.indexWhere((o) => o.isWarden);
        final to = g.pos(m.index);
        if (wi >= 0) c.drawCircle(Offset.lerp(g.pos(wi), to, ph)!, R * 0.22, Paint()..color = _a(silver, 0.85 * (1 - ph * 0.5)));
        c.drawCircle(to, R * 1.2, stroke..color = _a(silver, 0.25 + 0.35 * ph)..strokeWidth = 1.6);
      case MoveKind.cut:
        final ed = g.level.edges[m.index];
        final a = g.pos(ed.a), b = g.pos(ed.b);
        final mid = (a + b) / 2;
        final an = math.atan2(b.dy - a.dy, b.dx - a.dx) + math.pi / 2;
        final L = R * 1.4, p = math.min(1.0, ph * 1.6);
        final s0 = Offset(mid.dx - math.cos(an) * L, mid.dy - math.sin(an) * L);
        c.drawLine(s0, Offset(s0.dx + math.cos(an) * L * 2 * p, s0.dy + math.sin(an) * L * 2 * p),
            stroke..color = _a(const Color(0xFFBEE6F5), (1 - ph) * 0.6)..strokeWidth = 2);
    }
  }

  /// 막힌 상태의 힌트: 되돌리면 다시 풀 수 있는 준비 동작을 금색 맥동으로 짚는다 (끊은 자리·이은 선·껍데기 쓴 룬·구슬을 내보낸 정화 룬).
  void _hintUndo(Canvas c) {
    final m = g.hintUndo;
    if (m == null || !g.preparing) return;
    final R = g.runeRadius;
    final w = g.world;
    final a = 0.45 + 0.35 * math.sin(g.idleT * 4);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = _a(gold, a);
    switch (m.kind) {
      case MoveKind.cut:
      case MoveKind.link:
        final k = m.kind == MoveKind.cut ? m.index : w.baseLines + m.index;
        final p0 = g.pos(w.lineA[k]), p1 = g.pos(w.lineB[k]);
        c.drawLine(Offset.lerp(p0, p1, 0.3)!, Offset.lerp(p0, p1, 0.7)!, stroke..strokeWidth = 6);
        c.drawCircle((p0 + p1) / 2, R * 0.7, stroke..strokeWidth = 1.6);
      case MoveKind.shell:
      case MoveKind.launch:
      case MoveKind.release:
        c.drawCircle(g.pos(m.index), R * 1.3, stroke..strokeWidth = 2.4);
    }
  }

  // ── HUD: 진행 점 · 남은 끊기 · 잇기 · 껍데기 ──
  void _hud(Canvas c, Size size) {
    // 지금 있는 줄기(본편 또는 심화 해독, 오늘의 봉인이면 그날의 판들)만 점으로 보여준다. 구간이 바뀌는 곳에서 간격을 띄운다.
    final st = g.stage;
    final stages = g.stages;
    final track = _trackOf(st, stages.length);
    final total = track.length;
    final cur = track.indexOf(g.levelIdx);
    final gy = math.max(24.0, g.oy * 0.2);
    final xs = <double>[];
    var acc = 0.0;
    for (var i = 0; i < total; i++) {
      if (i > 0 && stages[track[i]].phase != stages[track[i - 1]].phase) acc += 7;
      xs.add(acc);
      acc += 10;
    }
    final x0 = size.width / 2 - (acc + 20) / 2;
    final line = Paint()
      ..strokeWidth = 1
      ..color = _a(gold, 0.25);
    for (var i = 1; i < total; i++) {
      if (stages[track[i]].phase == stages[track[i - 1]].phase) {
        c.drawLine(Offset(x0 + xs[i - 1], gy), Offset(x0 + xs[i], gy), line);
      }
    }
    final dot = Paint();
    for (var i = 0; i < total; i++) {
      dot.color = i < cur ? _a(gold, 0.7) : (i == cur ? ink : _a(Colors.white, 0.13));
      c.drawCircle(Offset(x0 + xs[i], gy), i == cur ? 3.5 : 2.5, dot);
    }
    // 남은 시도: 오른쪽 위 작은 눈금. 실패 직후에만 밝아졌다 사라진다. 마지막 하나는 붉게.
    if (g.attemptsMax > 0 && g.attemptShowT > 0) {
      final al = math.min(1.0, g.attemptShowT / 0.6);
      final tick = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < g.attemptsMax; i++) {
        final on = i < g.attemptsLeft;
        final x = size.width - 18 - (g.attemptsMax - 1 - i) * 9.0;
        tick.color = on ? _a(g.attemptsLeft == 1 ? red : ink, 0.85 * al) : _a(ink, 0.18 * al);
        c.drawLine(Offset(x, gy - 5), Offset(x, gy + 5), tick);
      }
    }
    c.save();
    c.translate(x0 + acc + 6, gy);
    c.rotate(g.time * 0.6);
    c.drawRect(
      const Rect.fromLTWH(-3.5, -3.5, 7, 7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = cur >= total - 1 ? violet : _a(violet, 0.35),
    );
    c.restore();

    // 예산 줄: 끊기(청록 사선) · 잇기(청록 점선 조각) · 껍데기(은백 호). 있는 줄만 위에서부터.
    final R = g.runeRadius;
    var y = math.max(gy + 28, g.oy - R * 2.2);
    final rows = <MoveKind, double>{};
    double shakeX(double s) => s > 0 ? math.sin(g.time * 70) * 4 * s / 0.4 : 0.0;
    if (g.maxCuts > 0) {
      rows[MoveKind.cut] = y;
      final sx = shakeX(g.hudShakeCut);
      final slash = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < g.maxCuts; i++) {
        final x = size.width / 2 + (i - (g.maxCuts - 1) / 2) * 20 + sx;
        slash.color = i < g.cuts ? cyan : _a(cyan, 0.2);
        c.drawLine(Offset(x - 4.5, y + 5.5), Offset(x + 4.5, y - 5.5), slash);
      }
      y += 20;
    }
    if (g.maxLinks > 0) {
      rows[MoveKind.link] = y;
      final sx = shakeX(g.hudShakeLink);
      for (var i = 0; i < g.maxLinks; i++) {
        final x = size.width / 2 + (i - (g.maxLinks - 1) / 2) * 20 + sx;
        final p = Paint()..color = i < g.links ? cyan : _a(cyan, 0.2);
        for (final dx in [-5.0, 0.0, 5.0]) {
          c.drawCircle(Offset(x + dx, y), 1.7, p);
        }
      }
      y += 20;
    }
    if (g.maxShells > 0) {
      rows[MoveKind.shell] = y;
      final sx = shakeX(g.hudShakeShell);
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      for (var i = 0; i < g.maxShells; i++) {
        final x = size.width / 2 + (i - (g.maxShells - 1) / 2) * 20 + sx;
        c.drawArc(Rect.fromCircle(center: Offset(x, y + 2), radius: 5.5), -math.pi * 0.9, math.pi * 0.8, false,
            p..color = i < g.shells ? silver : _a(silver, 0.22));
      }
    }

    // 힌트 1단계: 다음에 할 행동의 종류(끊기·잇기·껍데기)만 HUD에서 짚어 준다
    final hv = g.hintView;
    if (hv != null && hv.level == 1) {
      final kind = hv.move.kind;
      final ry = rows[kind];
      if (ry == null) return; // 정화·해방은 HUD 줄이 없다 (보드에서 짚는다)
      final n = switch (kind) { MoveKind.cut => g.maxCuts, MoveKind.link => g.maxLinks, _ => g.maxShells };
      final col = kind == MoveKind.shell ? silver : cyan;
      final pulse = 0.5 + 0.5 * math.sin(g.idleT * 4);
      final w = math.max(1, n) * 20.0 + 14;
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(size.width / 2, ry), width: w, height: 22), const Radius.circular(11)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = _a(col, 0.35 + 0.5 * pulse),
      );
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter old) => true;

  static final Map<String, List<int>> _trackCache = {};

  /// [st]가 속한 줄기의 위치 목록 (프레임마다 다시 만들지 않게 캐시). 오늘의 봉인은 그날의 [count]판 전부.
  static List<int> _trackOf(StageRef st, int count) => st.daily
      ? _trackCache.putIfAbsent('daily/$count', () => [for (var i = 0; i < count; i++) i])
      : _trackCache.putIfAbsent('${st.chapter.id}/${st.face.name}/${st.phase.isMain}', () {
          final (main, deep) = chapterTracks(st.chapter.id, st.face);
          return st.phase.isMain ? main : deep;
        });
}
