/// 파티클 풀.
/// - 객체 대신 Float32List(SoA)로 상태를 들고 프레임 중 할당을 하지 않는다.
/// - 발광 스프라이트 4종을 아틀라스 하나에 구워 두고 drawRawAtlas 한 번으로 그린다 (드로우콜 1).
/// - 가산 블렌드(plus)로 겹칠수록 밝아지되, 알파와 개수를 낮게 잡아 눈이 편하게.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum GlowColor { gold, cyan, red, violet, silver, mint }

class GlowAtlas {
  static const int cell = 48;
  final ui.Image image;
  GlowAtlas._(this.image);

  static const _colors = <GlowColor, (Color, Color)>{
    GlowColor.gold: (Color(0xFFD9AE5F), Color(0xFFF0D7A0)),
    GlowColor.cyan: (Color(0xFF7FD4E8), Color(0xFFC8ECF5)),
    GlowColor.red: (Color(0xFFE0445A), Color(0xFFF08C96)),
    GlowColor.violet: (Color(0xFFA987F0), Color(0xFFCDB9FA)),
    GlowColor.silver: (Color(0xFFCFD6E4), Color(0xFFF4F7FC)),
    GlowColor.mint: (Color(0xFFA9F1D5), Color(0xFFE6FFF5)),
  };

  /// 색 수만큼 칸이 있는 가로 아틀라스를 런타임에 굽는다. 앱 시작 시 한 번.
  static Future<GlowAtlas> build() async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    for (var i = 0; i < GlowColor.values.length; i++) {
      final (rgb, core) = _colors[GlowColor.values[i]]!;
      final cx = i * cell + cell / 2, cy = cell / 2;
      final paint = Paint()
        ..shader = ui.Gradient.radial(
          Offset(cx, cy),
          cell / 2,
          [core.withAlpha(230), rgb.withAlpha(115), rgb.withAlpha(0)],
          [0, 0.35, 1],
        );
      canvas.drawRect(Rect.fromLTWH(i * cell.toDouble(), 0, cell.toDouble(), cell.toDouble()), paint);
    }
    final img = await rec.endRecording().toImage(cell * GlowColor.values.length, cell);
    return GlowAtlas._(img);
  }

  Rect rectOf(GlowColor c) => Rect.fromLTWH(c.index * cell.toDouble(), 0, cell.toDouble(), cell.toDouble());

  /// 단일 발광 스프라이트 그리기 (룬 후광 등 소량 용도)
  void drawGlow(Canvas canvas, GlowColor c, Offset center, double radius, double alpha) {
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..color = Colors.white.withAlpha((alpha.clamp(0.0, 1.0) * 255).round())
      ..filterQuality = FilterQuality.low;
    canvas.drawImageRect(image, rectOf(c), Rect.fromCircle(center: center, radius: radius), paint);
  }
}

class ParticlePool {
  static const int max = 900;
  final Float32List px = Float32List(max), py = Float32List(max);
  final Float32List vx = Float32List(max), vy = Float32List(max);
  final Float32List life = Float32List(max), maxLife = Float32List(max), size = Float32List(max);
  final Uint8List col = Uint8List(max);
  int count = 0;

  // drawRawAtlas 버퍼 (재사용)
  final Float32List _rst = Float32List(max * 4);
  final Float32List _rects = Float32List(max * 4);
  final Int32List _colors = Int32List(max);

  final math.Random _rnd = math.Random();

  void clear() => count = 0;

  void emit(double x, double y, int n, GlowColor c, double speed, double sz, double lifeSec,
      {double angle = 0, double spread = math.pi * 2}) {
    for (var i = 0; i < n && count < max; i++) {
      final an = angle + (_rnd.nextDouble() - 0.5) * spread;
      final sp = speed * (0.35 + _rnd.nextDouble() * 0.65);
      px[count] = x;
      py[count] = y;
      vx[count] = math.cos(an) * sp;
      vy[count] = math.sin(an) * sp;
      final l = lifeSec * (0.7 + _rnd.nextDouble() * 0.3);
      life[count] = l;
      maxLife[count] = l;
      size[count] = sz * (0.7 + _rnd.nextDouble() * 0.5);
      col[count] = c.index;
      count++;
    }
  }

  void update(double dt) {
    final drag = math.pow(0.05, dt).toDouble();
    var i = 0;
    while (i < count) {
      life[i] -= dt;
      if (life[i] <= 0) {
        count--;
        px[i] = px[count];
        py[i] = py[count];
        vx[i] = vx[count];
        vy[i] = vy[count];
        life[i] = life[count];
        maxLife[i] = maxLife[count];
        size[i] = size[count];
        col[i] = col[count];
        continue;
      }
      vx[i] *= drag;
      vy[i] *= drag;
      px[i] += vx[i] * dt;
      py[i] += vy[i] * dt;
      i++;
    }
  }

  void draw(Canvas canvas, GlowAtlas atlas) {
    if (count == 0) return;
    const cell = GlowAtlas.cell;
    for (var i = 0; i < count; i++) {
      final k = life[i] / maxLife[i];
      final sz = size[i] * (0.5 + k * 0.5); // 반지름
      final scale = (sz * 2) / cell;
      // 회전 0: scos = scale, ssin = 0, tx/ty = 좌상단
      _rst[i * 4] = scale;
      _rst[i * 4 + 1] = 0;
      _rst[i * 4 + 2] = px[i] - sz;
      _rst[i * 4 + 3] = py[i] - sz;
      _rects[i * 4] = col[i] * cell.toDouble();
      _rects[i * 4 + 1] = 0;
      _rects[i * 4 + 2] = (col[i] + 1) * cell.toDouble();
      _rects[i * 4 + 3] = cell.toDouble();
      final a = (k * 0.55 * 255).round().clamp(0, 255);
      _colors[i] = (a << 24) | 0xFFFFFF;
    }
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..filterQuality = FilterQuality.low;
    canvas.drawRawAtlas(
      atlas.image,
      Float32List.sublistView(_rst, 0, count * 4),
      Float32List.sublistView(_rects, 0, count * 4),
      Int32List.sublistView(_colors, 0, count),
      BlendMode.modulate,
      null,
      paint,
    );
  }
}
