/// 상태별 밝기 (docs/rune_seal-v2-plan.md 13-4-1): 색 = 힘, 모양 = 역할, 밝기 = 상태.
///
/// 기원·봉인 룬·통로·핵의 모습과 지나간 선의 밝기를 한곳에서 정한다. 보드(GamePainter)와
/// 규칙 시연 카드(rule_demo)가 같은 함수를 부르므로 두 화면의 상태 표현이 항상 같다.
/// 밝기·지속시간은 [Look]에 모여 있다 — 실기기에서 조정할 때는 여기만 고친다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/v2/world.dart';
import 'game_painter.dart' show gold, ash, ink;

/// 조정용 상수. 밝기는 0~1(금색의 불투명도), 시간은 초.
abstract final class Look {
  // ── 기원 ──
  /// 해방 전 맥동 한 번의 길이.
  static const sourcePulseSec = 1.6;

  /// 해방 전 후광: 바닥 밝기와 맥동으로 더해지는 폭.
  static const sourceGlow = 0.24, sourceGlowPulse = 0.18;

  /// 해방 전 속 채움이 맥동하며 밝은 금 쪽으로 가는 정도 (바닥, 폭).
  static const sourceFillHot = 0.25, sourceFillHotPulse = 0.45;

  /// 해방 뒤(소진) 겹 테두리 밝기.
  static const sourceSpent = 0.4;

  // ── 봉인 룬 ──
  /// 꺼진 돌: 힘이 닿기 전 테두리·각인 밝기.
  static const sealIdle = 0.35;

  /// 고리(겹) 밝기: 가장 안쪽 겹, 바깥으로 한 겹마다 줄어드는 양.
  static const sealRing = 0.5, sealRingStep = 0.08;

  /// 아직 안 깨진 고리 룬에 늘어나는 균열의 밝기.
  static const sealCrack = 0.6;

  /// 힘이 닿는 순간 기원 밝기로 켜져 있는 시간.
  static const sealFlashSec = 0.12;

  /// 잔불: 깨진 뒤 테두리·균열 밝기, 주황 쪽으로 섞는 정도, 속의 옅은 불빛, 후광.
  static const sealEmber = 0.6, emberWarm = 0.35, emberFill = 0.13, emberGlow = 0.07;

  /// 깨진 룬에 그리는 균열 수(고리 룬은 겹 수가 더 많으면 그만큼).
  static const brokenCracks = 3;

  // ── 통로 ──
  /// 전달한 순간 금빛으로 켜져 있는 시간. 지나면 무채색으로 돌아간다.
  static const conduitLitSec = 0.3;

  // ── 선 ──
  /// 힘이 흐르는 구간의 밝기.
  static const lineFlow = 0.85;

  /// 지나간 뒤 남는 금빛 흔적의 밝기.
  static const lineTrail = 0.4;

  /// 도착한 뒤 흐름 밝기에서 흔적 밝기로 가라앉는 시간.
  static const trailSettleSec = 0.35;

  /// 흐름·흔적의 굵기(보드 기준 px).
  static const lineWidth = 2.5;

  // ── 핵 ──
  /// 후광: 비었을 때, 다 찼을 때 더하는 양.
  static const coreGlow = 0.08, coreGlowFull = 0.25;

  /// 속 바탕에 번지는 유물 강조색(다 찼을 때), 가운데 차오르는 원의 밝기.
  static const coreTint = 0.3, coreFill = 0.7;
}

/// 켜진 금(기원의 속, 힘이 닿는 순간).
const goldHot = Color(0xFFF3DFB4);

/// 잔불이 기우는 주황.
const emberOrange = Color(0xFFE8843A);

const _stoneBack = Color(0xFF17131F);
const _sourceBack = Color(0xFF221A0A);
const _tau = math.pi * 2;

Color _a(Color c, double alpha) => c.withAlpha((alpha.clamp(0.0, 1.0) * 255).round());

/// 룬 자리(원점)에 금빛 후광을 그리는 방법. 보드는 발광 아틀라스로, 시연 카드는 흐린 원으로 그린다.
typedef GlowFn = void Function(double radius, double alpha);

/// 기원의 맥동 0~1.
double sourcePulse(double time) => 0.5 + 0.5 * math.sin(time * _tau / Look.sourcePulseSec);

/// 지나간 선의 금빛 밝기. [sinceSec]는 힘이 도착한 뒤 흐른 시간.
double trailAlpha(double sinceSec) =>
    Look.lineTrail + (Look.lineFlow - Look.lineTrail) * (1 - sinceSec / Look.trailSettleSec).clamp(0.0, 1.0);

/// 봉인 룬 [i]에 그릴 균열 수 = 깨진 겹 수. 깨진 룬은 적어도 [Look.brokenCracks].
/// (굴절로 다시 봉인됐거나 겹이 늘어난 룬은 0으로 돌아간다.)
int cracksOf(World w, int i) {
  final lost = w.level.nodes[i].hp - w.hp[i];
  if (w.broken[i]) return math.max(Look.brokenCracks, lost);
  return math.max(0, lost);
}

/// 기원: 해방 전에는 판에서 유일하게 속이 채워진 밝은 금(겹 테두리, 느린 맥동), 해방 뒤에는 속이 비고 겹 테두리만.
void paintSource(Canvas c, double R, {required bool released, required double time, double flash = 0, double sw = 1, GlowFn? glow}) {
  final r = R * 0.86;
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  if (!released) {
    final s = sourcePulse(time);
    glow?.call(R * (1.8 + 0.15 * s), Look.sourceGlow + Look.sourceGlowPulse * s + flash * 0.3);
    c.drawCircle(Offset.zero, r, Paint()..color = _sourceBack);
    c.drawCircle(Offset.zero, r, stroke..color = gold..strokeWidth = 2 * sw);
    c.drawCircle(Offset.zero, r * 0.72, Paint()..color = Color.lerp(gold, goldHot, Look.sourceFillHot + Look.sourceFillHotPulse * s)!);
    _rays(c, r, time * 0.2, _a(_sourceBack, 0.75), 1.4 * sw);
  } else {
    if (flash > 0) glow?.call(R * 2.2, flash * 0.5);
    c.drawCircle(Offset.zero, r, Paint()..color = _stoneBack);
    c.drawCircle(Offset.zero, r, stroke..color = _a(gold, Look.sourceSpent)..strokeWidth = 2 * sw);
    c.drawCircle(Offset.zero, r * 0.72, stroke..color = _a(gold, Look.sourceSpent * 0.7)..strokeWidth = 1.4 * sw);
    _rays(c, r, 0, _a(gold, Look.sourceSpent * 0.5), 1.3 * sw);
  }
}

/// 기원의 안쪽 문양: 여덟 갈래 빛살.
void _rays(Canvas c, double r, double turn, Color col, double width) {
  final ray = Paint()
    ..color = col
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;
  for (var k = 0; k < 8; k++) {
    final d = Offset(math.cos(k * _tau / 8 + turn), math.sin(k * _tau / 8 + turn));
    c.drawLine(d * (r * 0.18), d * (r * (k.isEven ? 0.5 : 0.36)), ray);
  }
}

/// 봉인 룬. 닿기 전에는 꺼진 돌(어두운 금 테두리·각인, 고리는 겹 수만큼), 깨지면 [lit] 동안 기원 밝기로 켜졌다가
/// 금이 간 잔불로 남는다. [lit]은 깨진 순간 1에서 [Look.sealFlashSec]에 걸쳐 0으로, [flash]는 고리 한 겹이 깨질 때의 번쩍임.
/// [glyph]가 0 이상이면 각인을 그린다. [seed]는 균열 모양(룬마다 고정).
void paintSeal(
  Canvas c,
  double R, {
  required bool broken,
  required int hp,
  required int cracks,
  required int seed,
  int glyph = -1,
  double lit = 0,
  double flash = 0,
  double time = 0,
  double sw = 1,
  GlowFn? glow,
}) {
  final r = R * 0.7;
  final fill = Paint();
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  if (broken) {
    final ember = Color.lerp(gold, emberOrange, Look.emberWarm)!;
    glow?.call(R * 1.45, Look.emberGlow + lit * 0.55);
    c.drawCircle(Offset.zero, r, fill..color = _stoneBack);
    c.drawCircle(Offset.zero, r, fill..color = _a(ember, Look.emberFill));
    if (lit > 0) c.drawCircle(Offset.zero, r, fill..color = _a(goldHot, lit));
    final bright = Look.sealEmber + (1 - Look.sealEmber) * lit;
    c.drawCircle(Offset.zero, r, stroke..color = _a(Color.lerp(ember, goldHot, lit)!, bright)..strokeWidth = 1.8 * sw);
    // 켜진 순간에는 밝은 속 위에서 균열이 어둡게, 잔불에서는 잔불 색으로 보인다
    _cracks(c, r, cracks, seed, stroke..color = Color.lerp(_a(ember, Look.sealEmber), _sourceBack, lit)!..strokeWidth = 1.3 * sw);
    return;
  }
  if (flash > 0) glow?.call(R * 1.45, flash * 0.25);
  c.drawCircle(Offset.zero, r, fill..color = _stoneBack);
  c.drawCircle(Offset.zero, r, stroke..color = _a(gold, Look.sealIdle)..strokeWidth = 1.8 * sw);
  if (glyph >= 0) paintGlyph(c, glyph, R * 0.34, stroke..strokeWidth = 1.6 * sw);
  if (cracks > 0) _cracks(c, r, cracks, seed, stroke..color = _a(gold, Look.sealCrack)..strokeWidth = 1.3 * sw);
  for (var k = 1; k < hp; k++) {
    c.save();
    c.rotate(time * (k.isOdd ? 0.35 : -0.3));
    _dashedCircle(c, R * (0.7 + k * 0.22), R * 0.34, R * 0.16, stroke..color = _a(gold, Look.sealRing - (k - 1) * Look.sealRingStep)..strokeWidth = 1.8 * sw);
    c.restore();
  }
}

/// 가운데에서 테두리까지 가는 꺾인 금 [count]줄. 같은 [seed]면 늘 같은 모양이고, 수가 늘어도 앞의 금은 그대로다.
void _cracks(Canvas c, double r, int count, int seed, Paint p) {
  if (count <= 0) return;
  final rnd = math.Random(seed * 7919 + 13);
  final base = rnd.nextDouble() * _tau;
  final path = Path();
  for (var i = 0; i < count; i++) {
    final an = base + i * 2.399963 + (rnd.nextDouble() - 0.5) * 0.5;
    final d = Offset(math.cos(an), math.sin(an)), n = Offset(-d.dy, d.dx);
    final j1 = (rnd.nextDouble() - 0.5) * r * 0.36, j2 = (rnd.nextDouble() - 0.5) * r * 0.36;
    final p0 = d * (r * 0.1), p1 = d * (r * 0.42) + n * j1, p2 = d * (r * 0.72) + n * j2, p3 = d * r;
    path
      ..moveTo(p0.dx, p0.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy);
  }
  c.drawPath(path, p);
}

/// 봉인 룬의 각인 (룬마다 넷 중 하나).
void paintGlyph(Canvas c, int glyph, double R, Paint p) {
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

/// 통로: 무채색 점. 전달한 순간 [lit](1 → 0, [Look.conduitLitSec])만큼 금빛으로 켜졌다가 무채색으로 돌아간다.
void paintConduit(Canvas c, double R, {double lit = 0, double sw = 1, GlowFn? glow}) {
  if (lit > 0) glow?.call(R * 0.9, lit * 0.5);
  final col = _a(Color.lerp(ash, goldHot, lit)!, 0.9);
  c.drawCircle(Offset.zero, R * 0.3, Paint()..color = const Color(0xFF1A1720));
  c.drawCircle(
      Offset.zero,
      R * 0.3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * sw
        ..color = col);
  c.drawCircle(Offset.zero, R * 0.1, Paint()..color = col);
}

/// 핵: 유물 강조색 테두리의 빈 원. [need]칸 고리와 가운데 원이 받은 힘([got])만큼 강조색으로 차오른다.
/// [pulse]는 힘을 받은 순간 1에서 0으로.
void paintCore(Canvas c, double R, {required Color accent, required int need, required int got, double pulse = 0, double time = 0, double sw = 1, GlowFn? glow}) {
  final n = math.max(1, need);
  final f = math.min(1.0, got / n);
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  glow?.call(R * 1.7, Look.coreGlow + (got >= n ? Look.coreGlowFull : 0) + pulse * 0.35);
  c.drawCircle(Offset.zero, R * 0.78, Paint()..color = Color.alphaBlend(_a(accent, Look.coreTint * f), const Color(0xFF15111F)));
  c.drawCircle(Offset.zero, R * 0.78, stroke..color = _a(accent, 0.9)..strokeWidth = 1.8 * sw);
  // need칸 고리
  const gapA = 0.18;
  final seg = _tau / n;
  for (var k = 0; k < n; k++) {
    final on = k < got;
    c.drawArc(Rect.fromCircle(center: Offset.zero, radius: R * 1.05), -math.pi / 2 + k * seg + gapA / 2, seg - gapA, false,
        stroke..color = on ? accent : _a(ink, 0.42 + 0.08 * math.sin(time * 2 + k))..strokeWidth = (on ? 3.4 : 2.6) * sw);
  }
  // 가운데: 빈 원이 찬 만큼 채워진다
  if (f > 0) c.drawCircle(Offset.zero, R * 0.55 * f, Paint()..color = _a(accent, Look.coreFill + (1 - Look.coreFill) * pulse));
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
