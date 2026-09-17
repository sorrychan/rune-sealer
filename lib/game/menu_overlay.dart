/// 타이틀과 챕터 선택. 게임 화면 위에 덮이는 오버레이라 뒤에서는 다음 판이 이미 준비돼 있다.
///
/// 규칙 색(금=봉인, 붉은=저주, 보라=굴절)은 어디서나 같고, 여기 챕터 색은 분위기용 강조색일 뿐이다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../levels/campaign.dart';
import 'game_controller.dart';
import 'game_painter.dart' show gold, ink;

const _bgTop = Color(0xFF231C35);
const _bgBottom = Color(0xFF0D0A15);

/// 챕터 강조색 (1~5).
const chapterAccent = <Color>[
  Color(0xFFE2B866), // 태양 성소: 금·모래
  Color(0xFFB5544A), // 망자의 묘실: 적갈
  Color(0xFF4FB8B0), // 물길의 신전: 청록
  Color(0xFF8FA37A), // 청동 요새: 녹청
  Color(0xFF7C8BE0), // 별의 관측소: 남색
];

const _roman = ['I', 'II', 'III', 'IV', 'V'];

class MenuOverlay extends StatelessWidget {
  final GameController g;
  const MenuOverlay({super.key, required this.g});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: g,
      builder: (context, _) {
        final page = g.menu;
        return IgnorePointer(
          ignoring: page == MenuPage.none,
          child: AnimatedOpacity(
            opacity: page == MenuPage.none ? 0 : 1,
            duration: const Duration(milliseconds: 350),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bgTop, _bgBottom]),
              ),
              child: SafeArea(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: switch (page) {
                    MenuPage.title => _Title(key: const ValueKey('title'), g: g),
                    MenuPage.chapters => _Chapters(key: const ValueKey('chapters'), g: g),
                    MenuPage.none => const SizedBox.expand(key: ValueKey('none')),
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  final GameController g;
  const _Title({super.key, required this.g});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => g.openMenu(MenuPage.chapters),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 3),
          SizedBox(width: 168, height: 168, child: CustomPaint(painter: _EmblemPainter(g))),
          const SizedBox(height: 36),
          const Text('RUNE SEAL', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600, color: gold, letterSpacing: 9)),
          const SizedBox(height: 10),
          Text('봉인 해제', style: TextStyle(fontSize: 15, color: ink.withAlpha(170), letterSpacing: 6)),
          const Spacer(flex: 2),
          _Pulse(g: g, child: Text('화면을 눌러 시작', style: TextStyle(fontSize: 14, color: ink.withAlpha(200), letterSpacing: 2))),
          const Spacer(),
        ],
      ),
    );
  }
}

/// g.time은 메뉴가 열린 동안 멈추므로 자체 시계로 깜빡인다.
class _Pulse extends StatefulWidget {
  final GameController g;
  final Widget child;
  const _Pulse({required this.g, required this.child});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: Tween(begin: 0.35, end: 1.0).animate(_c), child: widget.child);
}

/// 타이틀 문양: 앱 아이콘과 같은 구도. 위 룬이 깨지며 선을 타고 아래 두 룬으로 힘이 퍼진다.
class _EmblemPainter extends CustomPainter {
  final GameController g;
  _EmblemPainter(this.g);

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
    // 위 룬의 균열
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
    // 아래 두 룬 안의 점
    for (final p in [l, r]) {
      canvas.drawCircle(p, rr * 0.28, Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(covariant _EmblemPainter old) => false;
}

class _Chapters extends StatelessWidget {
  final GameController g;
  const _Chapters({super.key, required this.g});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 28),
        Text('유물을 고르세요', style: TextStyle(fontSize: 15, color: ink.withAlpha(190), letterSpacing: 3)),
        const SizedBox(height: 18),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
            itemCount: chapters.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _ChapterTile(g: g, index: i),
          ),
        ),
      ],
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final GameController g;
  final int index;
  const _ChapterTile({required this.g, required this.index});

  @override
  Widget build(BuildContext context) {
    final ch = chapters[index];
    final open = g.chapterUnlocked(ch.id);
    final (a, b) = chapterRange(ch.id);
    final total = b - a;
    final cleared = g.chapterCleared(ch.id);
    final done = cleared >= total;
    final current = g.stage?.chapter.id == ch.id;
    final accent = chapterAccent[index];
    return Semantics(
      button: true,
      enabled: open,
      label: open ? '${ch.name}, $total판 중 $cleared판 완료' : '잠긴 챕터',
      child: Material(
        color: const Color(0xFF1D1829).withAlpha(open ? 255 : 120),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: (current ? accent : ink).withAlpha(current ? 200 : (open ? 50 : 22)), width: current ? 1.4 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => g.enterChapter(ch.id),
          child: SizedBox(
            height: 84,
            child: Row(
              children: [
                Container(width: 5, color: accent.withAlpha(open ? 255 : 70)),
                const SizedBox(width: 18),
                SizedBox(
                  width: 34,
                  child: Text(_roman[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: accent.withAlpha(open ? 255 : 90), letterSpacing: 1)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(open ? ch.name : '봉인된 유물',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: ink.withAlpha(open ? 240 : 90))),
                      const SizedBox(height: 9),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: open ? math.min(1.0, cleared / total) : 0,
                          minHeight: 3,
                          backgroundColor: ink.withAlpha(26),
                          valueColor: AlwaysStoppedAnimation(accent),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  !open ? Icons.lock_outline_rounded : (done ? Icons.check_rounded : Icons.chevron_right_rounded),
                  size: 22,
                  color: (done ? accent : ink).withAlpha(open ? 200 : 70),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
