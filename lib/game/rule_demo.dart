/// 규칙 시연 (V2): 설명 카드 안에서 도는 작은 판. 글 대신 그 규칙이 실제로 어떻게 움직이는지 보여 준다.
///
/// 규칙마다 도입 판(hand_levels, lesson) 하나를 골라 준비 동작 → 해방 → 연쇄 → 결과를 되풀이한다.
/// 저주 시연은 끊기 판을 준비 없이 해방해 저주에 닿아 실패하는 모습을 보여 준다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/v2/level.dart';
import '../core/v2/solver.dart';
import '../core/v2/world.dart';
import '../levels/v2/hand_levels.dart';
import 'game_painter.dart' show gold, cyan, red, violet, ink, silver, mint, ash;

/// 규칙 id → (도입 판의 lesson, 준비 동작을 보여 줄지).
const _pick = <String, (String, bool)>{
  'release': ('release', true),
  'curse': ('cut', false),
  'cut': ('cut', true),
  'ring': ('ring', true),
  'link': ('link', true),
  'conduit': ('conduit', true),
  'dir': ('dir', true),
  'absorb': ('absorb', true),
  'deflect': ('deflect', true),
  'shell': ('shell', true),
  'purify': ('purify', true),
};

final _planCache = <String, Plan?>{};

/// 시연에 쓸 판과 풀이. 규칙에 맞는 도입 판이 없으면 null.
(Level, Plan?)? demoOf(String id) {
  final p = _pick[id];
  if (p == null) return null;
  final l = handLevelsV2.where((h) => h.lesson == p.$1).firstOrNull;
  if (l == null) return null;
  if (!p.$2) return (l, null);
  final plan = _planCache.putIfAbsent(id, () {
    if (l.plan != null) return l.plan;
    final s = solveLevel(l, maxCuts: l.cuts, maxLinks: l.links, maxShells: l.shells);
    return s == null ? null : Plan(cuts: s.cuts, links: s.links, shells: s.shells, launches: s.launches);
  });
  return (l, plan);
}

class RuleDemo extends StatefulWidget {
  final String id;
  const RuleDemo({super.key, required this.id});

  @override
  State<RuleDemo> createState() => _RuleDemoState();
}

class _RuleDemoState extends State<RuleDemo> with SingleTickerProviderStateMixin {
  static const prepAt = 0.7, releaseAt = 1.5, holdFor = 1.6, speed = 1.1;

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Level? _level;
  Plan? _plan;
  late World _world;
  double _t = 0, _clock = 0, _doneT = -1;
  bool _prepped = false;
  final _stamp = <int, double>{}; // 룬 번호 → 마지막으로 맞은 시각 (번쩍임)
  final _lineStamp = <int, double>{};

  @override
  void initState() {
    super.initState();
    final d = demoOf(widget.id);
    if (d != null) {
      _level = d.$1;
      _plan = d.$2;
    }
    _reset();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void didUpdateWidget(covariant RuleDemo old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      final d = demoOf(widget.id);
      _level = d?.$1;
      _plan = d?.$2;
      _reset();
    }
  }

  void _reset() {
    final l = _level;
    if (l == null) return;
    _world = World(l);
    _t = 0;
    _clock = 0;
    _doneT = -1;
    _prepped = false;
    _stamp.clear();
    _lineStamp.clear();
  }

  void _prep() {
    final p = _plan;
    if (p == null) return;
    for (final k in p.cuts) {
      if (_world.cutEdge(k)) _lineStamp[k] = _t;
    }
    for (final j in p.links) {
      if (_world.link(j)) _lineStamp[_world.baseLines + j] = _t;
    }
    for (final i in p.shells) {
      if (_world.addShell(i)) _stamp[i] = _t;
    }
    for (var j = 0; j + 1 < p.launches.length; j += 2) {
      _world.setDrop(p.launches[j], p.launches[j + 1]);
    }
  }

  void _tick(Duration now) {
    if (_level == null) return;
    final dt = math.min(0.05, (now - _last).inMicroseconds / 1e6);
    _last = now;
    _t += dt;
    if (!_prepped && _t >= prepAt) {
      _prepped = true;
      _prep();
    }
    if (_t >= releaseAt) {
      if (!_world.released) _world.release();
      _clock += dt * speed;
      final before = <int>{for (final q in _world.queue) q.seq};
      _world.step(_clock);
      // 이번 틱에 도착한 힘: 큐에서 사라진 이벤트의 목적지를 번쩍이게 한다
      final after = <int>{for (final q in _world.queue) q.seq};
      for (final s in before.difference(after)) {
        _stamp[_arrived[s] ?? -1] = _t;
      }
      _arrived
        ..clear()
        ..addEntries([for (final q in _world.queue) MapEntry(q.seq, q.to)]);
      if (_world.finished && _doneT < 0) _doneT = _t;
      if (_doneT >= 0 && _t - _doneT > holdFor) _reset();
    }
    setState(() {});
  }

  final _arrived = <int, int>{};

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = _level;
    if (l == null) return const SizedBox(height: 150);
    return SizedBox(
      width: 250,
      height: 150,
      child: CustomPaint(painter: _DemoPainter(l, _world, _t, _clock, _stamp, _lineStamp, _prepped)),
    );
  }
}

Color _a(Color c, double a) => c.withAlpha((a.clamp(0, 1) * 255).round());

class _DemoPainter extends CustomPainter {
  final Level level;
  final World w;
  final double t, clock;
  final Map<int, double> stamp, lineStamp;
  final bool prepped;
  _DemoPainter(this.level, this.w, this.t, this.clock, this.stamp, this.lineStamp, this.prepped);

  static const pad = 16.0, R = 8.0;

  Offset pos(Size s, int i) {
    final n = level.nodes[i];
    // 판의 실제 범위를 상자에 맞춘다 (도입 판은 좌우로 긴 것이 많다)
    var minX = 1.0, maxX = 0.0, minY = 1.0, maxY = 0.0;
    for (final o in level.nodes) {
      minX = math.min(minX, o.x);
      maxX = math.max(maxX, o.x);
      minY = math.min(minY, o.y);
      maxY = math.max(maxY, o.y);
    }
    final sw = maxX - minX, sh = maxY - minY;
    final k = math.min((s.width - pad * 2) / math.max(sw, 0.2), (s.height - pad * 2) / math.max(sh, 0.2));
    final ox = (s.width - sw * k) / 2, oy = (s.height - sh * k) / 2;
    return Offset(ox + (n.x - minX) * k, oy + (n.y - minY) * k);
  }

  @override
  void paint(Canvas c, Size s) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint();
    // 선
    for (var k = 0; k < level.lineCount; k++) {
      final a = pos(s, w.lineA[k]), b = pos(s, w.lineB[k]);
      final d = b - a;
      final len = d.distance;
      if (len < 1) continue;
      final u = d / len;
      final since = lineStamp.containsKey(k) ? t - lineStamp[k]! : 99.0;
      if (w.cut[k]) {
        // 끊긴 선: 끊는 순간 청록으로 번쩍이고 양끝 토막만 남는다
        stroke
          ..color = _a(cyan, math.max(0, 0.7 - since))
          ..strokeWidth = 4;
        if (since < 0.7) c.drawLine(a, b, stroke);
        stroke
          ..color = _a(ash, 0.35)
          ..strokeWidth = 1.5;
        c.drawLine(a + u * R, a + u * (R + 6), stroke);
        c.drawLine(b - u * R, b - u * (R + 6), stroke);
        continue;
      }
      if (w.off[k]) {
        // 점선 자리
        stroke
          ..color = _a(cyan, 0.5)
          ..strokeWidth = 1.5;
        _dashed(c, a + u * R, b - u * R, 2, 5, stroke);
        continue;
      }
      if (w.cursed[k]) {
        stroke
          ..color = _a(red, 0.8)
          ..strokeWidth = 2.2;
        c.drawLine(a + u * R, b - u * R, stroke);
        continue;
      }
      final linked = w.isSlot(k);
      stroke
        ..color = linked && since < 0.7 ? _a(cyan, 0.9) : _a(cyan, 0.4)
        ..strokeWidth = linked && since < 0.7 ? 2.5 : 1.4;
      c.drawLine(a + u * R, b - u * R, stroke);
      if (w.lineDirected[k]) {
        final n = Offset(-u.dy, u.dx);
        final m = (a + b) / 2;
        final p = Path()
          ..moveTo(m.dx - u.dx * 4 + n.dx * 4, m.dy - u.dy * 4 + n.dy * 4)
          ..lineTo(m.dx + u.dx * 2, m.dy + u.dy * 2)
          ..lineTo(m.dx - u.dx * 4 - n.dx * 4, m.dy - u.dy * 4 - n.dy * 4);
        c.drawPath(p, stroke..color = _a(cyan, 0.9)..strokeWidth = 1.6);
      }
    }
    // 이동 중인 힘
    for (final q in w.queue) {
      final f = ((clock - q.start) / math.max(1e-6, q.t - q.start)).clamp(0.0, 1.0);
      final p = Offset.lerp(pos(s, q.from), pos(s, q.to), f)!;
      final col = q.violet ? violet : gold;
      c.drawCircle(p, 5, fill..color = _a(col, 0.35));
      c.drawCircle(p, 2.5, fill..color = col);
    }
    // 룬
    for (var i = 0; i < level.nodes.length; i++) {
      final n = level.nodes[i];
      final p = pos(s, i);
      final since = stamp.containsKey(i) ? t - stamp[i]! : 99.0;
      final flash = math.max(0.0, 1 - since * 2.5);
      c.save();
      c.translate(p.dx, p.dy);
      switch (n.type) {
        case RuneType.source:
          final done = w.released;
          c.drawCircle(Offset.zero, R * 1.1, fill..color = const Color(0xFF221A0A));
          c.drawCircle(Offset.zero, R * 1.1, stroke..color = _a(gold, done ? 0.4 : 1)..strokeWidth = 1.8);
          c.drawCircle(Offset.zero, R * 0.7, stroke..color = _a(gold, done ? 0.3 : 0.8)..strokeWidth = 1.2);
          if (!done && t > 0.2) {
            // 누르고 있는 손가락 대신 차오르는 원호
            final k = ((t - 0.2) / (_RuleDemoState.releaseAt - 0.2)).clamp(0.0, 1.0);
            c.drawArc(Rect.fromCircle(center: Offset.zero, radius: R * 1.6), -math.pi / 2, math.pi * 2 * k, false,
                stroke..color = _a(gold, 0.8)..strokeWidth = 2);
          }
        case RuneType.core:
          c.drawCircle(Offset.zero, R * 0.9, fill..color = const Color(0xFF1B1626));
          c.drawCircle(Offset.zero, R * 0.9, stroke..color = _a(ink, 0.6)..strokeWidth = 1.4);
          final need = level.need;
          for (var k = 0; k < need; k++) {
            final a0 = -math.pi / 2 + k * math.pi * 2 / need + 0.12;
            final sweep = math.pi * 2 / need - 0.24;
            final on = k < w.got;
            c.drawArc(Rect.fromCircle(center: Offset.zero, radius: R * 1.35), a0, sweep, false,
                stroke..color = on ? gold : _a(ink, 0.35)..strokeWidth = 2.2);
          }
          if (w.failed && w.failNode < 0 && w.failLine < 0) {
            c.drawCircle(Offset.zero, R * 1.7, stroke..color = _a(red, 0.7)..strokeWidth = 1.5);
          }
        case RuneType.seal:
          if (w.broken[i]) {
            _dashedCircle(c, R * 0.7, 2, 4, stroke..color = _a(gold, 0.25 + flash * 0.6)..strokeWidth = 1.2);
          } else {
            c.drawCircle(Offset.zero, R * 0.7, fill..color = const Color(0xFF1D1608));
            c.drawCircle(Offset.zero, R * 0.7, stroke..color = gold..strokeWidth = 1.6);
            for (var k = 1; k < w.hp[i]; k++) {
              _dashedCircle(c, R * (0.7 + k * 0.28), 3, 3, stroke..color = _a(gold, 0.7)..strokeWidth = 1.4);
            }
            if (flash > 0) c.drawCircle(Offset.zero, R * 0.7, stroke..color = _a(violet, flash)..strokeWidth = 2.5);
          }
        case RuneType.conduit:
          c.drawCircle(Offset.zero, R * 0.32, stroke..color = _a(w.relayed[i] ? gold : ash, 0.9)..strokeWidth = 1.4);
          c.drawCircle(Offset.zero, R * 0.1, fill..color = _a(ash, 0.9));
        case RuneType.curse:
        case RuneType.shield:
          final hit = w.failed && w.failNode == i;
          c.drawCircle(Offset.zero, R * 0.72, fill..color = const Color(0xFF240812));
          c.drawCircle(Offset.zero, R * 0.72, stroke..color = red..strokeWidth = 1.6);
          c.drawLine(Offset(-R * .3, -R * .3), Offset(R * .3, R * .3), stroke);
          c.drawLine(Offset(R * .3, -R * .3), Offset(-R * .3, R * .3), stroke);
          if (n.type == RuneType.shield && w.sh[i] > 0) {
            _dashedCircle(c, R * 1.05, 3, 4, stroke..color = _a(red, 0.8)..strokeWidth = 1.5);
          }
          if (hit) c.drawCircle(Offset.zero, R * 1.5, stroke..color = _a(red, 0.5 + 0.3 * math.sin(t * 8))..strokeWidth = 2);
        case RuneType.deflect:
          final live = w.sh[i] > 0;
          final dia = Path()
            ..moveTo(0, -R * .85)
            ..lineTo(R * .72, 0)
            ..lineTo(0, R * .85)
            ..lineTo(-R * .72, 0)
            ..close();
          c.drawPath(dia, fill..color = const Color(0xFF1A1230));
          c.drawPath(dia, stroke..color = _a(violet, live ? 1 : 0.35)..strokeWidth = 1.6);
        case RuneType.warden:
          final hex = Path();
          for (var k = 0; k < 6; k++) {
            final a = -math.pi / 2 + k * math.pi / 3;
            final pt = Offset(math.cos(a) * R * 0.85, math.sin(a) * R * 0.85);
            k == 0 ? hex.moveTo(pt.dx, pt.dy) : hex.lineTo(pt.dx, pt.dy);
          }
          hex.close();
          c.drawPath(hex, fill..color = const Color(0xFF161A22));
          c.drawPath(hex, stroke..color = _a(silver, 0.9)..strokeWidth = 1.6);
        case RuneType.purifier:
          final tri = Path()
            ..moveTo(0, -R * .8)
            ..lineTo(R * .7, R * .45)
            ..lineTo(-R * .7, R * .45)
            ..close();
          c.drawPath(tri, fill..color = const Color(0xFF10201C));
          c.drawPath(tri, stroke..color = _a(mint, w.spent[i] ? 0.3 : 1)..strokeWidth = 1.6);
          if (w.drop[i] < 0 && !w.spent[i]) c.drawCircle(Offset(0, R * 0.05), R * 0.2, fill..color = mint);
      }
      // 껍데기
      for (var k = 0; k < w.shell[i]; k++) {
        c.drawCircle(Offset.zero, R * (1.2 + k * 0.2), stroke..color = _a(silver, 0.9)..strokeWidth = 1.6);
      }
      if (w.purified[i]) c.drawCircle(Offset.zero, R * 1.1, stroke..color = _a(mint, 0.7)..strokeWidth = 1.4);
      c.restore();
    }
    // 놓아 둔 구슬 (터지기 전)
    for (var i = 0; i < level.nodes.length; i++) {
      if (level.nodes[i].isPurifier && w.drop[i] >= 0 && !w.spent[i]) {
        final at = level.nodes[i].path[w.drop[i]];
        c.drawCircle(pos(s, at) + const Offset(0, -R * 1.5), R * 0.25, fill..color = mint);
      }
    }
  }

  void _dashed(Canvas c, Offset a, Offset b, double on, double off, Paint p) {
    final len = (b - a).distance;
    if (len <= 0) return;
    final u = (b - a) / len;
    var d = 0.0;
    while (d < len) {
      c.drawLine(a + u * d, a + u * math.min(len, d + on), p);
      d += on + off;
    }
  }

  void _dashedCircle(Canvas c, double r, double on, double off, Paint p) {
    final circ = 2 * math.pi * r;
    var d = 0.0;
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);
    while (d < circ) {
      c.drawArc(rect, d / r, (math.min(circ, d + on) - d) / r, false, p);
      d += on + off;
    }
  }

  @override
  bool shouldRepaint(covariant _DemoPainter old) => true;
}
