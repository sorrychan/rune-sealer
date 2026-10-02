/// 게임 화면 (V2). 보드는 CustomPaint 하나, 버튼과 설명 카드는 일반 위젯.
///
/// 입력 규칙 (손가락이 내려온 자리로 제스처를 정한다):
/// - 기원 룬: 누르고 있으면 원이 차올라 해방. 14px 넘게 움직이면 취소(점선이 닿은 기원이면 잇기 끌기로 바뀐다).
/// - 수호 룬: 껍데기 끌기. 정화 룬: 구슬 끌기(놓아 둔 칸에서 해방 순간 터진다).
/// - 점선이 닿은 룬·껍데기를 쓴 룬: 잇기(되돌리기) / 껍데기 옮기기.
/// - 그 밖: 14px 넘게 움직이면 선 끊기. 룬을 그냥 누르면 살짝 눌릴 뿐 아무 일도 없다.
/// 물음표 버튼(또는 보드 위쪽 HUD 길게 누르기)으로 이 판의 규칙을 시연 카드로 본다. 카드는 저절로 열리지 않는다.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/v2/hint.dart';
import '../levels/mechanics.dart';
import 'game_controller.dart';
import 'game_painter.dart';
import 'rule_demo.dart';
import 'sfx.dart';
import '../app/routes.dart';
import '../app/theme.dart' show accentOf;
import '../screens/title_screen.dart';

/// 프레임 시간 기록 (진단용). 18ms를 넘긴 프레임을 빌드/래스터 시간과 그때의 상태와 함께 콘솔에 찍는다. 확인이 끝나면 false로.
const logFrames = false;

class GameScreen extends StatefulWidget {
  final GameController controller;

  /// 시작할 판 (campaign 인덱스).
  final int startIndex;

  /// 첫 실행: 메뉴 없이 곧장 첫 판. '룬과 연쇄'를 끝내면 타이틀로 넘어간다.
  final bool coldOpen;

  /// 오늘의 봉인: [startIndex] 대신 오늘 아직 안 푼 판부터 시작한다.
  final bool daily;
  const GameScreen({super.key, required this.controller, this.startIndex = 0, this.coldOpen = false, this.daily = false});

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
  bool _shellDragging = false;
  bool _orbDragging = false;
  bool _runeDragging = false;
  bool _holding = false;
  final List<(Offset, double)> _trail = [];

  // HUD 길게 누르기 → 규칙 카드
  Timer? _hold;
  bool _held = false;

  GameController get g => widget.controller;

  // 프레임 진단
  TimingsCallback? _timings;
  PlayState? _loggedState;

  void _onTimings(List<FrameTiming> list) {
    if (!mounted) return;
    for (final f in list) {
      final total = f.totalSpan.inMicroseconds / 1000, build = f.buildDuration.inMicroseconds / 1000, raster = f.rasterDuration.inMicroseconds / 1000;
      if (g.state != _loggedState) {
        _loggedState = g.state;
        debugPrint('[frame] ---- state=${g.state.name} level=${g.levelIdx} particles=${g.particles.count}');
      }
      if (total > 18) {
        debugPrint('[frame] ${total.toStringAsFixed(1)}ms build=${build.toStringAsFixed(1)} raster=${raster.toStringAsFixed(1)} '
            'state=${g.state.name} stateT=${g.stateT.toStringAsFixed(2)} winRing=${g.winRing.toStringAsFixed(2)} particles=${g.particles.count} fade=${g.levelFade.toStringAsFixed(2)}');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (logFrames) {
      _timings = _onTimings;
      SchedulerBinding.instance.addTimingsCallback(_timings!);
    }
    g.onColdOpenEnd = () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(fadeRoute(TitleScreen(controller: g)));
    };
    g.onChapterEnd = (_) {
      if (!mounted) return;
      Navigator.of(context).maybePop();
    };
    g.onStageLocked = () {
      if (!mounted) return;
      Navigator.of(context).maybePop('locked');
    };
    g.onErodeReveal = () {
      if (!mounted) return;
      Navigator.of(context).maybePop(routeErodeReveal);
    };
    if (widget.daily) {
      g.startDaily();
    } else {
      g.start(widget.startIndex, coldOpen: widget.coldOpen);
    }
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
    g.onColdOpenEnd = null;
    g.onChapterEnd = null;
    g.onStageLocked = null;
    g.onErodeReveal = null;
    g.cancelShellDrag();
    g.cancelOrbDrag();
    g.cancelRuneDrag();
    g.cancelHold();
    _hold?.cancel();
    if (_timings != null) SchedulerBinding.instance.removeTimingsCallback(_timings!);
    _ticker.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent ev) {
    if (_pointerId != null || g.cardOpen) return;
    _pointerId = ev.pointer;
    final p = ev.localPosition;
    _start = _lastPos = p;
    _slashing = false;
    _held = false;
    g.touchDown(p.dx, p.dy);
    _shellDragging = g.beginShellDrag(p.dx, p.dy);
    _orbDragging = !_shellDragging && g.beginOrbDrag(p.dx, p.dy);
    _holding = !_shellDragging && !_orbDragging && g.beginHold(p.dx, p.dy);
    _runeDragging = !_shellDragging && !_orbDragging && !_holding && g.beginRuneDrag(p.dx, p.dy);
    // 보드 위쪽(HUD)을 길게 누르면 규칙 카드
    if (!_shellDragging && !_orbDragging && !_holding && !_runeDragging && p.dy < g.oy) {
      _hold = Timer(const Duration(milliseconds: 450), () {
        if (_pointerId != ev.pointer || _slashing || !mounted) return;
        _held = true;
        Sfx.play(SfxEvent.ui);
        g.showHelp();
      });
    }
    _trail
      ..clear()
      ..add((p, g.time));
  }

  void _move(PointerMoveEvent ev) {
    if (ev.pointer != _pointerId) return;
    final pos = ev.localPosition;
    if (_shellDragging) {
      g.moveShellDrag(pos.dx, pos.dy);
      _lastPos = pos;
      return;
    }
    if (_orbDragging) {
      g.moveOrbDrag(pos.dx, pos.dy);
      _lastPos = pos;
      return;
    }
    if (_holding && (pos - _start!).distance > 14) {
      // 기원 룬에서 손이 미끄러졌다: 해방 취소. 점선이 닿은 기원이면 잇기 끌기로 이어 간다.
      _holding = false;
      g.cancelHold();
      _runeDragging = g.beginRuneDrag(_start!.dx, _start!.dy);
    }
    if (_holding) return;
    if (_runeDragging) {
      g.moveRuneDrag(pos.dx, pos.dy);
      _lastPos = pos;
      return;
    }
    if (!_slashing && (pos - _start!).distance > 14) {
      _slashing = true;
      _hold?.cancel();
    }
    if (_slashing) {
      _trail.add((pos, g.time));
      g.slash(_lastPos!.dx, _lastPos!.dy, pos.dx, pos.dy);
    }
    _lastPos = pos;
  }

  void _up(PointerEvent ev) {
    if (ev.pointer != _pointerId) return;
    _hold?.cancel();
    final cancel = ev is PointerCancelEvent;
    final p = ev.localPosition;
    if (_shellDragging) {
      cancel ? g.cancelShellDrag() : g.endShellDrag(p.dx, p.dy);
    } else if (_orbDragging) {
      cancel ? g.cancelOrbDrag() : g.endOrbDrag(p.dx, p.dy);
    } else if (_runeDragging) {
      cancel ? g.cancelRuneDrag() : g.endRuneDrag(p.dx, p.dy);
    } else if (_holding) {
      g.cancelHold(); // 원이 다 차기 전에 뗐다 (다 찼으면 이미 해방됐다)
    } else if (!_slashing && !_held && !cancel) {
      g.tapAt(_start!.dx, _start!.dy);
    }
    _shellDragging = _orbDragging = _runeDragging = _holding = false;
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
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 76,
            child: _HintNotice(g: g),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 76,
            child: _Caption(g: g),
          ),
          _MechanicCard(g: g),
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
          if (!g.coldOpen) ...[
            _RoundButton(icon: Icons.arrow_back_rounded, label: '나가기', onTap: () => Navigator.of(context).maybePop()),
            const SizedBox(width: 22),
          ],
          if (kDebugMode) ...[
            _RoundButton(icon: Icons.chevron_left_rounded, label: '이전 단계 (개발용)', onTap: g.prev),
            const SizedBox(width: 22),
          ],
          _RoundButton(icon: Icons.refresh_rounded, label: '다시 하기', onTap: g.restart),
          const SizedBox(width: 22),
          _HelpButton(g: g),
          if (!g.isTutorial) ...[
            const SizedBox(width: 22),
            _HintButton(g: g),
          ],
          if (kDebugMode) ...[
            const SizedBox(width: 22),
            _RoundButton(icon: Icons.chevron_right_rounded, label: '다음 단계 (개발용)', onTap: g.next),
          ],
        ],
      ),
    );
  }
}

/// 물음표: 이 판의 규칙을 시연으로 본다. 아직 안 본 규칙이 있으면 금색으로 맥동한다.
class _HelpButton extends StatelessWidget {
  final GameController g;
  const _HelpButton({required this.g});

  @override
  Widget build(BuildContext context) {
    final fresh = g.freshRules.isNotEmpty;
    return Semantics(
      button: true,
      label: '규칙 보기',
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: (fresh ? gold : ink).withAlpha(fresh ? 170 : 46))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {
            Sfx.play(SfxEvent.ui);
            g.showHelp();
          },
          child: SizedBox(
            width: 42,
            height: 42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (fresh)
                  _Pulse(child: Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle, color: gold.withAlpha(28)))),
                Icon(Icons.question_mark_rounded, size: 18, color: (fresh ? gold : ink).withAlpha(fresh ? 230 : 140)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 느리게 커졌다 작아지는 맥동.
class _Pulse extends StatefulWidget {
  final Widget child;
  const _Pulse({required this.child});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: Tween(begin: 0.9, end: 1.25).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)), child: widget.child);
}

/// 힌트 버튼. 누를 때마다 한 단계씩 구체적이 되고, 아래 점 세 개가 지금 단계를 보여준다.
class _HintButton extends StatelessWidget {
  final GameController g;
  const _HintButton({required this.g});

  @override
  Widget build(BuildContext context) {
    final on = g.canHint;
    return Semantics(
      button: true,
      enabled: on,
      label: '힌트 ${g.hintLevel}단계',
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: (g.hintLevel > 0 ? gold : ink).withAlpha(g.hintLevel > 0 ? 170 : 46))),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: on ? g.requestHint : null,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (g.hintBusy)
                  SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.6, color: ink.withAlpha(160)))
                else
                  Icon(Icons.lightbulb_outline_rounded, size: 19, color: (g.hintLevel > 0 ? gold : ink).withAlpha(on ? 200 : 70)),
                Positioned(
                  bottom: 5,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 1; i <= GameController.maxHintLevel; i++)
                        Container(
                          width: 3,
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(shape: BoxShape.circle, color: i <= g.hintLevel ? gold : ink.withAlpha(50)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 힌트 결과 안내: 지금 준비로는 풀 수 없는 상태이거나(되돌릴 수는 보드에서 짚는다), 계산을 끝내지 못했을 때.
class _HintNotice extends StatelessWidget {
  final GameController g;
  const _HintNotice({required this.g});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: g,
      builder: (context, _) {
        final n = g.hintNotice;
        final text = n == HintStatus.deadEnd
            ? (g.hintUndo != null ? '이 상태로는 풀 수 없습니다. 표시한 수를 되돌려 보세요.' : '이 상태로는 풀 수 없습니다. 둔 수를 되돌려 보세요.')
            : (n == HintStatus.unknown ? '여기서부터의 풀이를 찾지 못했습니다. 다시 하면 힌트를 볼 수 있습니다.' : '');
        return IgnorePointer(
          child: AnimatedOpacity(
            opacity: n == null ? 0 : 1,
            duration: const Duration(milliseconds: 250),
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1829),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: ink.withAlpha(50)),
                ),
                child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, height: 1.5, color: ink.withAlpha(220))),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 한 줄 안내: 처음 겪은 일을 짚거나, 도입 판에서 길잡이가 가리키는 동작을 적는다. 누르는 것을 막지 않는다.
class _Caption extends StatefulWidget {
  final GameController g;
  const _Caption({required this.g});

  @override
  State<_Caption> createState() => _CaptionState();
}

class _CaptionState extends State<_Caption> {
  String _last = ''; // 사라지는 동안에도 글을 남겨 둔다

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.g,
      builder: (context, _) {
        final text = widget.g.caption;
        if (text != null) _last = text;
        return IgnorePointer(
          child: AnimatedOpacity(
            opacity: text == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            child: Text(
              _last,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.4, color: ink.withAlpha(215), letterSpacing: 0.2),
            ),
          ),
        );
      },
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
          onTap: () {
            Sfx.play(SfxEvent.ui);
            onTap();
          },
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

/// 규칙 카드: 작은 판에서 그 규칙이 실제로 움직이는 시연 + 제목 + 한 줄. 물음표 버튼으로 연다.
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
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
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
                            RuleDemo(id: id!, accent: accentOf(g.stage.chapter.id)),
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
