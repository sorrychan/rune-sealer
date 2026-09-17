/// 유물 선택. 한 화면에 유물 하나, 좌우로 넘긴다. 유물이 몇 개로 늘어도 같은 화면으로 감당한다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/game_painter.dart' show ink;
import '../levels/campaign.dart';
import 'settings_screen.dart';
import 'stage_select_screen.dart';

class RelicSelectScreen extends StatefulWidget {
  final GameController controller;
  final int initialChapterId;
  const RelicSelectScreen({super.key, required this.controller, this.initialChapterId = 1});

  @override
  State<RelicSelectScreen> createState() => _RelicSelectScreenState();
}

class _RelicSelectScreenState extends State<RelicSelectScreen> {
  late final PageController _pages;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = chapters.indexWhere((c) => c.id == widget.initialChapterId).clamp(0, chapters.length - 1).toInt();
    _pages = PageController(initialPage: _page, viewportFraction: 0.86);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.controller.store;
    return MenuScaffold(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) => Column(
          children: [
            TopBar(
              title: '유물',
              onSettings: () => Navigator.of(context).push(fadeRoute(SettingsScreen(store: store))),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: chapters.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _RelicPage(controller: widget.controller, chapter: chapters[i], index: i),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < chapters.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: i == _page ? accentOf(chapters[i].id) : ink.withAlpha(50),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

class _RelicPage extends StatelessWidget {
  final GameController controller;
  final ChapterDef chapter;
  final int index;
  const _RelicPage({required this.controller, required this.chapter, required this.index});

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final open = store.chapterUnlocked(chapter.id);
    final (a, b) = chapterRange(chapter.id);
    final total = b - a;
    final cleared = store.clearedIn(chapter.id);
    final perfect = store.perfectIn(chapter.id);
    final opened = store.isCleared(campaign[finaleIndex(chapter.id)]);
    final accent = accentOf(chapter.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Material(
        color: panel.withAlpha(open ? 235 : 120),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: (open ? accent : ink).withAlpha(open ? 120 : 28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open ? () => Navigator.of(context).push(fadeRoute(StageSelectScreen(controller: controller, chapterId: chapter.id))) : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              children: [
                Text(roman[index % roman.length], style: TextStyle(fontSize: 18, letterSpacing: 3, color: accent.withAlpha(open ? 255 : 90))),
                const Spacer(),
                AspectRatio(
                  aspectRatio: 1,
                  child: CustomPaint(painter: _RelicPainter(accent: accent, open: open, opened: opened, progress: total == 0 ? 0 : cleared / total, sides: 3 + index % 6)),
                ),
                const Spacer(),
                Text(open ? chapter.name : '봉인된 유물',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: ink.withAlpha(open ? 240 : 100), letterSpacing: 1)),
                const SizedBox(height: 8),
                Text(open ? chapter.rule : '앞 유물의 마지막 봉인을 풀면 열립니다',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: ink.withAlpha(open ? 160 : 90))),
                const SizedBox(height: 22),
                if (open) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : math.min(1.0, cleared / total),
                      minHeight: 3,
                      backgroundColor: ink.withAlpha(26),
                      valueColor: AlwaysStoppedAnimation(accent),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('봉인 $cleared / $total   ·   완벽 $perfect', style: TextStyle(fontSize: 13, color: ink.withAlpha(170), letterSpacing: 0.5)),
                ] else
                  Icon(Icons.lock_outline_rounded, size: 22, color: ink.withAlpha(90)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 유물 실루엣 자리. 챕터 테마 작업에서 유물별 그림으로 바꿀 곳.
/// 지금은 다각형 틀 + 진행만큼 차오르는 바깥 고리로 대신한다.
class _RelicPainter extends CustomPainter {
  final Color accent;
  final bool open, opened;
  final double progress;
  final int sides;
  const _RelicPainter({required this.accent, required this.open, required this.opened, required this.progress, required this.sides});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.36;
    final a = open ? 1.0 : 0.3;
    if (open) {
      canvas.drawCircle(
          c,
          r * 1.25,
          Paint()
            ..color = accent.withAlpha(opened ? 70 : 36)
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

    canvas.drawPath(poly(r, -math.pi / 2), Paint()..color = const Color(0xFF15111F).withAlpha(open ? 255 : 120));
    canvas.drawPath(poly(r, -math.pi / 2), stroke);
    canvas.drawPath(poly(r * 0.55, math.pi / 2), stroke..strokeWidth = 1.4);
    canvas.drawCircle(c, r * 0.12, Paint()..color = accent.withAlpha((255 * a * (opened ? 1 : 0.5)).round()));
    // 바깥 고리: 바탕 + 진행
    final ring = Rect.fromCircle(center: c, radius: r * 1.28);
    canvas.drawArc(ring, 0, 2 * math.pi, false, stroke..color = ink.withAlpha(open ? 30 : 16)..strokeWidth = 2);
    if (open && progress > 0) {
      canvas.drawArc(ring, -math.pi / 2, 2 * math.pi * progress.clamp(0.0, 1.0).toDouble(), false,
          stroke..color = accent..strokeWidth = 2.6..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(covariant _RelicPainter old) =>
      old.accent != accent || old.open != open || old.opened != opened || old.progress != progress || old.sides != sides;
}
