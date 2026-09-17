/// 게임 화면. 보드는 CustomPaint 하나, 버튼과 설명 카드는 일반 위젯.
///
/// 입력 규칙: 손을 14px 이상 움직이면 드래그(선 끊기), 아니면 탭(룬 깨기).
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../levels/hand_levels.dart';
import 'game_controller.dart';
import 'game_painter.dart';
import 'menu_overlay.dart';
import 'rune_icons.dart';

class GameScreen extends StatefulWidget {
  final GameController controller;
  const GameScreen({super.key, required this.controller});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  // 포인터 추적
  int? _pointerId;
  Offset? _start, _lastPos;
  bool _slashing = false;
  final List<(Offset, double)> _trail = [];

  GameController get g => widget.controller;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    g.advance(dt);
    _trail.removeWhere((t) => g.time - t.$2 > 0.2);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent ev) {
    if (_pointerId != null || g.cardOpen || g.menuOpen) return;
    _pointerId = ev.pointer;
    _start = _lastPos = ev.localPosition;
    _slashing = false;
    _trail
      ..clear()
      ..add((ev.localPosition, g.time));
  }

  void _move(PointerMoveEvent ev) {
    if (ev.pointer != _pointerId) return;
    final pos = ev.localPosition;
    if (!_slashing && (pos - _start!).distance > 14) _slashing = true;
    if (_slashing) {
      _trail.add((pos, g.time));
      g.slash(_lastPos!.dx, _lastPos!.dy, pos.dx, pos.dy);
    }
    _lastPos = pos;
  }

  void _up(PointerEvent ev) {
    if (ev.pointer != _pointerId) return;
    if (!_slashing) g.tapAt(_start!.dx, _start!.dy);
    _pointerId = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF15111F),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _up,
            onPointerCancel: _up,
            behavior: HitTestBehavior.opaque,
            child: CustomPaint(
              painter: GamePainter(g),
              foregroundPainter: _TrailPainter(_trail, g),
              isComplex: true,
              willChange: true,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 18,
            child: _ControlBar(g: g),
          ),
          _MechanicCard(g: g),
          MenuOverlay(g: g),
        ],
      ),
    );
  }
}

/// 드래그 궤적. 보드와 분리해 두면 보드 리페인트와 무관하게 가볍게 그려진다.
class _TrailPainter extends CustomPainter {
  final List<(Offset, double)> trail;
  final GameController g;
  _TrailPainter(this.trail, this.g) : super(repaint: g);

  @override
  void paint(Canvas canvas, Size size) {
    if (trail.length < 2) return;
    final p = Paint()..strokeCap = StrokeCap.round;
    for (var i = 1; i < trail.length; i++) {
      final al = (1 - (g.time - trail[i].$2) / 0.2).clamp(0.0, 1.0);
      p
        ..color = const Color(0xFFBEE6F5).withAlpha((al * 0.55 * 255).round())
        ..strokeWidth = 1 + al * 2.5;
      canvas.drawLine(trail[i - 1].$1, trail[i].$1, p);
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter old) => true;
}

class _ControlBar extends StatelessWidget {
  final GameController g;
  const _ControlBar({required this.g});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: g,
      builder: (context, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RoundButton(icon: Icons.apps_rounded, label: '챕터 선택', onTap: () => g.openMenu(MenuPage.chapters)),
          const SizedBox(width: 22),
          _RoundButton(icon: Icons.chevron_left_rounded, label: '이전 단계', onTap: g.prev),
          const SizedBox(width: 22),
          _RoundButton(icon: Icons.refresh_rounded, label: '다시 하기', onTap: g.restart),
          const SizedBox(width: 22),
          _RoundButton(icon: Icons.question_mark_rounded, label: '규칙 보기', onTap: g.showHelp),
          const SizedBox(width: 22),
          _RoundButton(icon: Icons.chevron_right_rounded, label: '다음 단계', onTap: g.next),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: ink.withAlpha(46))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, size: 20, color: ink.withAlpha(140)),
          ),
        ),
      ),
    );
  }
}

/// 규칙 설명 카드. 새 규칙이 처음 나오는 레벨에서만 자동으로 열리고, ? 버튼으로 다시 볼 수 있다.
class _MechanicCard extends StatelessWidget {
  final GameController g;
  const _MechanicCard({required this.g});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: g,
      builder: (context, _) {
        final id = g.currentCard;
        final open = id != null;
        final info = open ? mechanicInfo[id]! : null;
        return IgnorePointer(
          ignoring: !open,
          child: AnimatedOpacity(
            opacity: open ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: Container(
              color: const Color(0xFF08060E).withAlpha(158),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(24),
              child: info == null
                  ? const SizedBox.shrink()
                  : ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D1829),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: gold.withAlpha(90)),
                          boxShadow: [
                            BoxShadow(color: gold.withAlpha(15), spreadRadius: 4),
                            const BoxShadow(color: Color(0x73000000), blurRadius: 40, offset: Offset(0, 18)),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (g.cardTotal > 1)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text('${g.cardIndex} / ${g.cardTotal}',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFFA99C86))),
                              ),
                            SizedBox(width: 132, height: 88, child: CustomPaint(painter: RuneIconPainter(id!))),
                            const SizedBox(height: 14),
                            Text(info.title,
                                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: gold, letterSpacing: 0.4)),
                            const SizedBox(height: 10),
                            Text(info.text,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 15, height: 1.75, color: ink)),
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: g.closeCardStep,
                              style: FilledButton.styleFrom(
                                backgroundColor: gold,
                                foregroundColor: const Color(0xFF15111F),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                                textStyle: const TextStyle(fontSize: 15),
                              ),
                              child: const Text('알겠어요'),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
