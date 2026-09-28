/// 보드 렌더링. 배경은 Picture로 캐시하고, 파티클은 ParticlePool이 1 드로우콜로 그린다.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/v1/level.dart';
import '../levels/campaign.dart';
import '../core/v1/hint.dart';
import 'game_controller.dart';
import 'particle_pool.dart';

const _tau = math.pi * 2;
const gold = Color(0xFFD9AE5F);
const cyan = Color(0xFF7FD4E8);
const red = Color(0xFFD4485C);
const violet = Color(0xFFA987F0);
const ink = Color(0xFFEFE4CF);

/// 수호 룬·보호막의 규칙 색.
const silver = Color(0xFFCFD6E4);

/// 정화 룬·정화의 규칙 색 (침식 뒷면).
const mint = Color(0xFFA9F1D5);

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
    _edges(canvas);
    _energies(canvas);
    _nodes(canvas);
    g.particles.draw(canvas, g.atlas);
    _hint(canvas);
    final drag = g.shellDrag;
    if (drag != null) {
      // 끌고 있는 껍데기. 놓을 수 있는 룬 위에서는 그 룬에 고리를 미리 보여준다.
      final R = g.runeRadius;
      final over = g.nodeAt(drag.dx, drag.dy);
      if (over >= 0 && !g.level.nodes[over].isWarden) {
        canvas.drawCircle(
            _p(g.level.nodes[over]),
            R * 1.2,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = _a(silver, 0.55));
      }
      g.atlas.drawGlow(canvas, GlowColor.silver, drag, R * 1.3, 0.5);
      canvas.drawCircle(
          drag,
          R * 0.62,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = silver);
    }
    if (GameController.showHitAreas) {
      final hp = Paint()..color = const Color(0x3300FF88);
      for (final n in g.level.nodes) {
        canvas.drawCircle(_p(n), g.hitRadius, hp);
      }
    }
    canvas.restore();

    _hud(canvas, size);
    if (g.failFlash > 0) canvas.drawRect(Offset.zero & size, Paint()..color = _a(const Color(0xFF781423), g.failFlash * 0.12));
    if (g.levelFade > 0) canvas.drawRect(Offset.zero & size, Paint()..color = _a(const Color(0xFF0D0A15), g.levelFade));
  }

  Offset _p(RuneNode n) => Offset(g.px(n.x), g.py(n.y));

  // ── 바깥 봉인진 ──
  void _sealCircle(Canvas c) {
    final cx = g.width / 2, cy = g.oy + g.boardSize / 2, r0 = g.boardSize * 0.53;
    final seals = g.level.nodes.where((o) => o.isSeal).length;
    var brokenCount = 0;
    for (var i = 0; i < g.level.nodes.length; i++) {
      if (g.level.nodes[i].isSeal && g.world.broken[i]) brokenCount++;
    }
    final done = brokenCount / math.max(1, seals);
    c.save();
    c.translate(cx, cy);
    c.rotate(g.time * 0.03);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _a(gold, 0.06 + done * 0.1);
    final path = Path();
    for (var i = 0; i < 48; i++) {
      final an = i * _tau / 48, l = i % 4 == 0 ? 9.0 : 4.0;
      path.moveTo(math.cos(an) * r0, math.sin(an) * r0);
      path.lineTo(math.cos(an) * (r0 - l), math.sin(an) * (r0 - l));
    }
    c.drawPath(path, p);
    c.restore();
    if (g.winRing > 0) {
      // 완벽이면 금빛 고리와 네 갈래 별(회로의 완벽 표시와 같은 모양), 여유 탭을 썼으면 은빛 고리만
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

  // ── 레이라인 ──
  void _edges(Canvas c) {
    final R = g.runeRadius;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var k = 0; k < g.level.edges.length; k++) {
      final ed = g.level.edges[k];
      final na = g.level.nodes[ed.a], nb = g.level.nodes[ed.b];
      final a = _p(na), b = _p(nb);
      final ev = g.edgeVis[k];

      if (g.world.cut[k]) {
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
      if (ev.vpulse > 0) {
        stroke
          ..color = _a(violet, ev.vpulse * 0.55)
          ..strokeWidth = 3;
        c.drawLine(a, b, stroke);
      }
      if (ev.purT > 0) {
        // 정화된 순간의 잔광 (붉은 선을 끊으려 했을 때도 짧게 깜빡인다)
        stroke
          ..color = _a(g.world.cursed[k] ? red : mint, ev.purT * 0.6)
          ..strokeWidth = 4;
        c.drawLine(a, b, stroke);
      }
      if (g.world.cursed[k]) {
        // 붉은 선(침식): 붉은 후광 위에 어두운 심, 안쪽으로 가시가 돋는다
        stroke
          ..color = _a(red, 0.22 + 0.06 * math.sin(g.time * 3 + k))
          ..strokeWidth = 7;
        c.drawLine(a, b, stroke);
        stroke
          ..color = _a(const Color(0xFF3A0A12), 0.9)
          ..strokeWidth = 2.5;
        c.drawLine(a, b, stroke);
        final lenR = (b - a).distance;
        final uR = (b - a) / lenR;
        final nR = Offset(-uR.dy, uR.dx);
        stroke
          ..color = _a(red, 0.8)
          ..strokeWidth = 1.4;
        for (var dd = R * 1.1; dd < lenR - R; dd += 9) {
          final m = a + uR * dd;
          final side = ((dd / 9).floor().isEven ? 1 : -1) * 4.0;
          c.drawLine(m, m + nR * side, stroke);
        }
        continue;
      }
      final spent = g.world.broken[ed.a] && g.world.broken[ed.b];
      final toCurse = g.world.isCurseLikeAt(ed.b) || (!ed.directed && g.world.isCurseLikeAt(ed.a));
      final touchD = na.type == RuneType.deflect || nb.type == RuneType.deflect;
      var col = toCurse ? const Color(0xFFE0445A) : (touchD ? violet : cyan);
      if (spent) col = gold;
      stroke
        ..color = _a(col, spent ? 0.07 : 0.16)
        ..strokeWidth = 2.5;
      c.drawLine(a, b, stroke);
      if (spent) continue;

      final len = (b - a).distance;
      final u = (b - a) / len;
      if (ed.directed) {
        // 흐르는 화살표 a → b
        const gap = 22.0;
        final off = (g.time * 22) % gap;
        stroke
          ..color = _a(col, 0.5)
          ..strokeWidth = 1.6;
        final path = Path();
        for (var dd = R + off; dd < len - R; dd += gap) {
          final m = a + u * dd;
          final n = Offset(-u.dy, u.dx); // 법선
          path.moveTo(m.dx - u.dx * 4 + n.dx * 4, m.dy - u.dy * 4 + n.dy * 4);
          path.lineTo(m.dx, m.dy);
          path.lineTo(m.dx - u.dx * 4 - n.dx * 4, m.dy - u.dy * 4 - n.dy * 4);
        }
        c.drawPath(path, stroke);
      } else {
        // 양방향: 은은한 점선
        stroke
          ..color = _a(col, 0.32 + 0.08 * math.sin(g.time * 1.5 + k))
          ..strokeWidth = 1.5;
        _dashedLine(c, a + u * R, b - u * R, 2, 8, stroke);
      }
    }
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

  // ── 이동 중인 힘 ──
  void _energies(Canvas c) {
    final R = g.runeRadius;
    for (final q in g.world.queue) {
      final k = math.min(1.0, (g.clock - q.start) / q.duration);
      if (k < 0) continue;
      final na = g.level.nodes[q.from], nb = g.level.nodes[q.to];
      final pos = Offset(g.px(na.x + (nb.x - na.x) * k), g.py(na.y + (nb.y - na.y) * k));
      g.atlas.drawGlow(c, q.curse ? GlowColor.violet : GlowColor.gold, pos, R * 0.55, 0.85);
      c.drawCircle(pos, 2.5, Paint()..color = q.curse ? const Color(0xFFD6C6FB) : const Color(0xFFF3DFB4));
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
    final fill = Paint();
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < g.level.nodes.length; i++) {
      final n = g.level.nodes[i];
      final v = g.vis[i];
      var pos = _p(n);
      if (v.wob > 0) pos = pos.translate(math.sin(g.time * 50) * v.wob * 3, 0);
      c.save();
      c.translate(pos.dx, pos.dy);
      switch (g.world.typeOf(i)) {
        case RuneType.purifier:
          final gone = g.world.spent[i];
          final dragging = g.orbDrag == i;
          if (!gone && !dragging) {
            g.atlas.drawGlow(c, GlowColor.mint, Offset.zero, R * 1.5, 0.16 + 0.05 * math.sin(g.time * 2.4));
            // 걸을 길: 다음 룬 쪽으로 옅은 점 셋
            var prev = pos;
            stroke..color = _a(mint, 0.45)..strokeWidth = 1.2;
            for (final q in n.path) {
              final next = _p(g.level.nodes[q]);
              for (var f = 0.25; f < 0.9; f += 0.25) {
                final m = Offset.lerp(prev, next, f)! - pos;
                c.drawCircle(m, 1.6, Paint()..color = _a(mint, 0.4));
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
          c.drawPath(tri, stroke..color = _a(mint, gone ? 0.25 : (dragging ? 0.5 : 1))..strokeWidth = 1.8);
          if (!gone && !dragging) c.drawCircle(Offset(0, R * 0.05), R * 0.2, Paint()..color = _a(mint, 0.9));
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
          if (n.type == RuneType.shield && g.world.sh[i] > 0) {
            c.save();
            c.rotate(-g.time * 0.4);
            _dashedCircle(c, R * 1.02, 3, 6, stroke..color = _a(red, 0.8)..strokeWidth = 1.8);
            c.restore();
          }
        case RuneType.deflect:
          final live = g.world.sh[i] > 0;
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
          if (g.world.broken[i]) {
            _dashedCircle(c, R * 0.7, 2, 5, stroke..color = _a(gold, 0.14 + v.flash * 0.45)..strokeWidth = 1.3);
          } else {
            g.atlas.drawGlow(c, GlowColor.gold, Offset.zero, R * 1.45, 0.12 + 0.04 * math.sin(g.time * 1.8 + n.x * 9) + v.flash * 0.25);
            if (v.vflash > 0) g.atlas.drawGlow(c, GlowColor.violet, Offset.zero, R * 1.6, v.vflash * 0.4);
            c.drawCircle(Offset.zero, R * 0.7, fill..color = const Color(0xFF1D1608));
            c.drawCircle(Offset.zero, R * 0.7, stroke..color = gold..strokeWidth = 1.8);
            _glyph(c, v.glyph, R * 0.34, stroke..strokeWidth = 1.6);
            final hp = g.world.hp[i];
            for (var k = 1; k < hp; k++) {
              c.save();
              c.rotate(g.time * (k.isOdd ? 0.35 : -0.3));
              _dashedCircle(c, R * (0.7 + k * 0.22), R * 0.34, R * 0.16, stroke..color = _a(gold, 0.7 - k * 0.12)..strokeWidth = 1.8);
              c.restore();
            }
          }
      }
      // 보호막 껍데기: 룬 종류와 무관하게 바깥에 은백 실선 고리
      final sh = g.world.shell[i];
      for (var k = 0; k < sh; k++) {
        final rr = R * (1.18 + k * 0.16);
        g.atlas.drawGlow(c, GlowColor.silver, Offset.zero, rr * 1.25, 0.10);
        c.drawCircle(Offset.zero, rr, stroke..color = _a(silver, 0.9)..strokeWidth = 2);
      }
      if (v.vring > 0) {
        c.drawCircle(Offset.zero, R * (0.7 + (1 - v.vring) * 1.1), stroke..color = _a(violet, v.vring * 0.7)..strokeWidth = 2);
      }
      c.restore();
    }
    // 끌고 있는 정화 구슬: 경로, 놓으면 터질 룬과 거기서 정화될 붉은 선·저주 룬
    final wp = g.orbPos;
    if (wp != null) {
      final p = g.orbDrag;
      final stops = g.orbStops(p);
      for (var j = 0; j + 1 < stops.length; j++) {
        c.drawLine(stops[j], stops[j + 1], stroke..color = _a(mint, 0.22)..strokeWidth = 2);
      }
      if (g.orbSlot > 0) {
        final at = g.level.nodes[p].path[g.orbSlot - 1];
        final w = g.world;
        for (final k in w.inc[at]) {
          final ed = g.level.edges[k];
          if (w.cursed[k]) c.drawLine(_p(g.level.nodes[ed.a]), _p(g.level.nodes[ed.b]), stroke..color = _a(mint, 0.5)..strokeWidth = 3);
          final o = ed.other(at);
          if (w.isCurseLikeAt(o)) c.drawCircle(_p(g.level.nodes[o]), R * 1.1, stroke..color = _a(mint, 0.55)..strokeWidth = 1.6);
        }
        if (w.isCurseLikeAt(at)) c.drawCircle(stops[g.orbSlot], R * 1.1, stroke..color = _a(mint, 0.55)..strokeWidth = 1.6);
        c.drawCircle(stops[g.orbSlot], R * (1.3 + 0.08 * math.sin(g.time * 8)), stroke..color = _a(mint, 0.85)..strokeWidth = 2);
      }
      g.atlas.drawGlow(c, GlowColor.mint, wp, R * 1.6, 0.5);
      c.drawCircle(wp, R * 0.42, Paint()..color = _a(mint, 0.95));
    }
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
    final v = g.hintView;
    if (v == null) return;
    final t = g.isTutorial ? g.idleT - GameController.hintDelay : g.idleT;
    final ph = (t % 2) / 2;
    final R = g.runeRadius;
    final m = v.move;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    if (v.level <= 1) return; // 1단계는 HUD에서 행동의 종류만 짚어 준다 (_hud)
    if (v.level == 2) {
      // 2단계: 정답이 속한 대칭 자리들을 함께, 은은하게
      final a = 0.22 + 0.22 * math.sin(ph * 2 * math.pi);
      final col = m.kind == MoveKind.shell ? silver : (m.kind == MoveKind.cut ? const Color(0xFFBEE6F5) : (m.kind == MoveKind.launch ? mint : ink));
      for (final i in g.hintGroup(m)) {
        if (m.kind == MoveKind.cut) {
          final ed = g.level.edges[i];
          final p0 = _p(g.level.nodes[ed.a]), p1 = _p(g.level.nodes[ed.b]);
          c.drawLine(Offset.lerp(p0, p1, 0.3)!, Offset.lerp(p0, p1, 0.7)!, stroke..color = _a(col, a + 0.1)..strokeWidth = 6);
        } else {
          c.drawCircle(_p(g.level.nodes[i]), R * 1.25, stroke..color = _a(col, a)..strokeWidth = 2);
        }
      }
      return;
    }
    // 3단계(그리고 도입 판의 길잡이): 정확한 한 수
    if (m.kind == MoveKind.launch) {
      // 정화 룬의 고리 + 터뜨릴 룬까지 길을 따라 흐르는 민트 점
      final path = g.level.nodes[m.index].path;
      final stops = <Offset>[_p(g.level.nodes[m.index]), for (var j = 0; j <= m.arg && j < path.length; j++) _p(g.level.nodes[path[j]])];
      final total = ph * (stops.length - 1);
      final seg = math.min(stops.length - 2, total.floor());
      final dot = Offset.lerp(stops[seg], stops[seg + 1], total - seg)!;
      c.drawCircle(stops.first, R * 1.15, stroke..color = _a(mint, 0.35 + 0.3 * (1 - ph))..strokeWidth = 1.6);
      c.drawCircle(dot, R * 0.24, Paint()..color = _a(mint, 0.9));
      c.drawCircle(stops.last, R * 1.2, stroke..color = _a(mint, 0.25 + 0.4 * ph)..strokeWidth = 1.6);
    } else if (m.kind == MoveKind.shell) {
      // 수호 룬에서 대상 룬으로 흘러가는 은백 점 + 대상 룬의 고리
      final wi = g.level.nodes.indexWhere((o) => o.isWarden);
      final to = _p(g.level.nodes[m.index]);
      if (wi >= 0) {
        final from = _p(g.level.nodes[wi]);
        c.drawCircle(Offset.lerp(from, to, ph)!, R * 0.22, Paint()..color = _a(silver, 0.85 * (1 - ph * 0.5)));
      }
      c.drawCircle(to, R * 1.2, stroke..color = _a(silver, 0.25 + 0.35 * ph)..strokeWidth = 1.6);
    } else if (m.kind == MoveKind.tap) {
      c.drawCircle(_p(g.level.nodes[m.index]), R * (0.9 + ph), stroke..color = _a(ink, (1 - ph) * 0.5)..strokeWidth = 1.5);
    } else {
      final ed = g.level.edges[m.index];
      final a = _p(g.level.nodes[ed.a]), b = _p(g.level.nodes[ed.b]);
      final mid = (a + b) / 2;
      final an = math.atan2(b.dy - a.dy, b.dx - a.dx) + math.pi / 2;
      final L = R * 1.4, p = math.min(1.0, ph * 1.6);
      final s0 = Offset(mid.dx - math.cos(an) * L, mid.dy - math.sin(an) * L);
      c.drawLine(s0, Offset(s0.dx + math.cos(an) * L * 2 * p, s0.dy + math.sin(an) * L * 2 * p),
          stroke..color = _a(const Color(0xFFBEE6F5), (1 - ph) * 0.6)..strokeWidth = 2);
    }
  }

  // ── HUD: 진행 점 · 남은 탭 · 남은 끊기 ──
  void _hud(Canvas c, Size size) {
    // 지금 있는 줄기(본편 또는 심화 해독)의 판만 점으로 보여준다. 구간이 바뀌는 곳에서 간격을 띄운다.
    final st = g.stage ?? campaign.last;
    final track = _trackOf(st);
    final total = track.length;
    final cur = g.stage == null ? total : track.indexOf(g.levelIdx);
    final gy = math.max(24.0, g.oy * 0.2);
    final xs = <double>[];
    var acc = 0.0;
    for (var i = 0; i < total; i++) {
      if (i > 0 && campaign[track[i]].phase != campaign[track[i - 1]].phase) acc += 7;
      xs.add(acc);
      acc += 10;
    }
    final x0 = size.width / 2 - (acc + 20) / 2;
    final line = Paint()
      ..strokeWidth = 1
      ..color = _a(gold, 0.25);
    for (var i = 1; i < total; i++) {
      if (campaign[track[i]].phase == campaign[track[i - 1]].phase) {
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
      final tick = Paint()..strokeWidth = 2..strokeCap = StrokeCap.round;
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

    final R = g.runeRadius;
    final ty = math.max(gy + 28, g.oy - R * 2.2);
    var sx = g.hudShakeTap > 0 ? math.sin(g.time * 70) * 4 * g.hudShakeTap / 0.4 : 0.0;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    // 탭 눈금: 왼쪽부터 쓴다. 최소 탭만큼은 금색, 여유 탭은 은색 (은색까지 쓰면 완벽이 아니다)
    final used = g.maxTaps - g.taps;
    for (var i = 0; i < g.maxTaps; i++) {
      final x = size.width / 2 + (i - (g.maxTaps - 1) / 2) * 20 + sx;
      final on = i >= used;
      final col = i < g.parTaps ? gold : silver;
      c.drawCircle(Offset(x, ty), 5.5, ring..color = on ? _a(col, i < g.parTaps ? 1 : 0.6) : _a(col, 0.22));
      if (on) c.drawCircle(Offset(x, ty), 2.6, dot..color = _a(col, i < g.parTaps ? 1 : 0.6));
    }
    if (g.maxCuts > 0) {
      final cy = ty + 20;
      sx = g.hudShakeCut > 0 ? math.sin(g.time * 70) * 4 * g.hudShakeCut / 0.4 : 0.0;
      final slash = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < g.maxCuts; i++) {
        final x = size.width / 2 + (i - (g.maxCuts - 1) / 2) * 20 + sx;
        slash.color = i < g.cuts ? cyan : _a(cyan, 0.2);
        c.drawLine(Offset(x - 4.5, cy + 5.5), Offset(x + 4.5, cy - 5.5), slash);
      }
    }
    if (g.maxShells > 0) _hudShells(c, size, ty + (g.maxCuts > 0 ? 40 : 20));

    // 힌트 1단계: 다음에 할 행동의 종류(탭·끊기·보호막)만 HUD에서 짚어 준다
    final hv = g.hintView;
    if (hv != null && hv.level == 1) {
      final kind = hv.move.kind;
      if (kind == MoveKind.launch) return; // 정화 룬은 HUD 줄이 없다 (2단계부터 룬을 짚는다)
      final row = kind == MoveKind.tap ? 0 : (kind == MoveKind.cut ? 1 : (g.maxCuts > 0 ? 2 : 1));
      final n = kind == MoveKind.tap ? g.maxTaps : (kind == MoveKind.cut ? g.maxCuts : g.maxShells);
      final col = kind == MoveKind.tap ? gold : (kind == MoveKind.cut ? cyan : silver);
      final pulse = 0.5 + 0.5 * math.sin(g.idleT * 4);
      final w = math.max(1, n) * 20.0 + 14;
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(size.width / 2, ty + row * 20.0), width: w, height: 22), const Radius.circular(11)),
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

  /// [st]가 속한 줄기의 캠페인 위치 목록 (프레임마다 다시 만들지 않게 캐시).
  static List<int> _trackOf(StageRef st) => _trackCache.putIfAbsent('${st.chapter.id}/${st.face.name}/${st.phase.isMain}', () {
        final (main, deep) = chapterTracks(st.chapter.id, st.face);
        return st.phase.isMain ? main : deep;
      });

  /// 남은 보호막 껍데기 (은백 작은 고리). 탭·끊기 줄 아래.
  void _hudShells(Canvas c, Size size, double y) {
    final sx = g.hudShakeShell > 0 ? math.sin(g.time * 70) * 4 * g.hudShakeShell / 0.4 : 0.0;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (var i = 0; i < g.maxShells; i++) {
      final x = size.width / 2 + (i - (g.maxShells - 1) / 2) * 20 + sx;
      c.drawArc(Rect.fromCircle(center: Offset(x, y + 2), radius: 5.5), -math.pi * 0.9, math.pi * 0.8, false,
          p..color = i < g.shells ? silver : _a(silver, 0.22));
    }
  }
}
