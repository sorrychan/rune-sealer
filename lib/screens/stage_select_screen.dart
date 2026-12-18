/// 스테이지 선택. 풀어야 할 유물을 배경에 두고, 회로를 따라가며 봉인을 푸는 모습으로 진행도를 보여준다.
///
/// 줄기(본편)는 위에서 아래로 굽이치는 회로이고, 심화 해독은 줄기에서 갈라져 나온 마름모 곁가지다.
/// 푼 구간은 유물 색으로 빛나고, 다음에 풀 자리는 맥박처럼 뛴다.
/// 앞면·뒷면은 위의 유물 조각 표식으로 뒤집고, 시도를 다 써 닫힌 판은 붉은 원호(남은 시간)로 보이며 길게 누르면 바로 연다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/ghost_finger.dart';
import '../app/progress_store.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../core/v2/level.dart';
import '../game/game_controller.dart';
import '../game/game_painter.dart' show ink, red;
import '../game/game_screen.dart';
import '../game/sfx.dart';
import '../levels/campaign.dart';
import 'relic_painter.dart';
import 'settings_screen.dart';

const _cols = 4;
const _rowH = 96.0;
const _topPad = 36.0;
const _mainSize = 52.0;
const _deepSize = 42.0;

class StageSelectScreen extends StatefulWidget {
  final GameController controller;
  final int chapterId;
  const StageSelectScreen({super.key, required this.controller, required this.chapterId});

  @override
  State<StageSelectScreen> createState() => _StageSelectScreenState();
}

class _StageSelectScreenState extends State<StageSelectScreen> with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);

  /// 앞면↔뒷면 뒤집기. 절반을 지날 때 내용이 바뀐다.
  late final AnimationController _flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  /// 잠긴 면을 눌렀을 때 표식이 붉게 한 번 깜빡인다.
  late final AnimationController _deny = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  final ScrollController _scroll = ScrollController();
  bool _scrolled = false;
  Face _face = Face.front;
  bool _holdGuide = false;

  @override
  void initState() {
    super.initState();
    _flip.addStatusListener((st) {
      if (st == AnimationStatus.completed) _flip.value = 0;
    });
  }

  void _setFace(Face f) {
    if (f == _face || _flip.isAnimating) return;
    Sfx.play(SfxEvent.ui);
    _flip.forward(from: 0);
    Future.delayed(_flip.duration! ~/ 2, () {
      if (!mounted) return;
      setState(() {
        _face = f;
        _scrolled = false;
      });
    });
  }

  void _denyFace() {
    Sfx.play(SfxEvent.denied);
    _deny.forward(from: 0);
  }

  /// 처음 잠긴 판을 만났을 때 한 번: 길게 누르면 바로 열린다는 안내.
  void _showHoldGuide() {
    final store = widget.controller.store;
    if (store.hasSeen('lock-hold')) return;
    store.markSeen('lock-hold');
    setState(() => _holdGuide = true);
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _holdGuide = false);
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _flip.dispose();
    _deny.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.controller.store;
    final id = widget.chapterId;
    final chapter = chapters.firstWhere((c) => c.id == id);
    final index = chapters.indexOf(chapter);
    final erode = _face == Face.erode;
    final erodeAccent = erodeAccentOf(id);
    final accent = erode ? erodeAccent : accentOf(id);
    final (a, b) = chapterRange(id, _face);
    final (main, deep) = chapterTracks(id, _face);
    return MenuScaffold(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final cleared = store.clearedIn(id, _face);
          final need = unlockNeed(id);
          final total = b - a;
          final resume = store.resumeIndex(id, _face);
          final hasErode = chapterRange(id, Face.erode).$2 > chapterRange(id, Face.erode).$1;
          final erodeOpen = hasErode && store.faceUnlocked(id, Face.erode);
          // 뒷면이 닫힌 까닭: 이 유물이 80%가 안 됐으면 고리 눈금이 말해 주고, 정화 룬 유물이 안 열렸으면 그 유물의 번호를 옆에 둔다.
          final needsPrereq = hasErode && !erodeOpen && store.chapterOpened(id);
          final prereqRoman = roman[chapters.indexWhere((c) => c.id == erodePrereqChapters.first) % roman.length];
          final frontTotal = chapterRange(id).$2 - chapterRange(id).$1;
          final tokenGuide = erodeOpen && !erode && !store.hasSeen(ProgressStore.seenErodeToken);
          return Column(
            children: [
              TopBar(
                title: chapter.name,
                onSettings: () => Navigator.of(context).push(fadeRoute(SettingsScreen(store: store))),
              ),
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      top: 34,
                      child: AnimatedBuilder(
                        animation: _flip,
                        builder: (context, child) {
                          final t = _flip.value;
                          final angle = t < 0.5 ? t * math.pi : (t - 1) * math.pi;
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateY(angle),
                            child: child,
                          );
                        },
                        child: Stack(
                          children: [
                            // 배경: 풀어야 할 유물. 진행할수록 밝아진다. 앞면의 고리 눈금이 다음 유물이 열리는 자리다.
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Center(
                                  child: FractionallySizedBox(
                                    widthFactor: 0.95,
                                    child: AspectRatio(
                                      aspectRatio: 1,
                                      child: CustomPaint(
                                        painter: RelicPainter(
                                          accent: accent,
                                          open: true,
                                          opened: erode ? cleared >= total : cleared >= need,
                                          progress: total == 0 ? 0 : cleared / total,
                                          sides: 3 + index % 6,
                                          mark: erode || frontTotal == 0 ? -1 : need / frontTotal,
                                          dim: 0.22 + 0.33 * (total == 0 ? 0 : cleared / total),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: LayoutBuilder(
                                builder: (context, box) {
                                  final layout = _CircuitLayout(box.maxWidth, main, deep, id, _face);
                                  if (!_scrolled) {
                                    _scrolled = true;
                                    final target = layout.pos[resume];
                                    if (target != null) {
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (!_scroll.hasClients) return;
                                        final y = (target.dy - box.maxHeight / 2).clamp(0.0, _scroll.position.maxScrollExtent).toDouble();
                                        _scroll.jumpTo(y);
                                      });
                                    }
                                  }
                                  return SingleChildScrollView(
                                    controller: _scroll,
                                    child: SizedBox(
                                      width: box.maxWidth,
                                      height: math.max(layout.height, box.maxHeight),
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: CustomPaint(painter: _TracePainter(layout: layout, store: store, accent: accent)),
                                          ),
                                          for (final i in [...main, ...deep]) _node(context, store, layout, i, i - a + 1, accent, i == resume),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            // 첫 잠금 안내 (한 번만)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 8,
                              child: IgnorePointer(
                                child: AnimatedOpacity(
                                  opacity: _holdGuide ? 1 : 0,
                                  duration: const Duration(milliseconds: 300),
                                  child: Text('길게 누르면 바로 열립니다', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, letterSpacing: 1, color: ink.withAlpha(170))),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // 앞면(봉인) / 뒷면(침식) 표식. 유물 조각 두 개, 지금 보는 면이 채워진다.
                    // 회로보다 나중에 그려서, 안내하는 유령 손가락이 회로 위로 보이게 한다.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 34,
                      child: hasErode
                          ? AnimatedBuilder(
                              animation: tokenGuide ? Listenable.merge([_deny, _pulse]) : _deny,
                              builder: (context, _) => Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _FaceToken(selected: !erode, enabled: true, accent: accentOf(id), sides: 3 + index % 6, label: '봉인', onTap: () => _setFace(Face.front)),
                                  const SizedBox(width: 14),
                                  // 뒷면이 열렸는데 아직 한 번도 눌러 보지 않았으면: 맥동 + 유령 손가락이 누르는 시연
                                  GhostTap(
                                    active: tokenGuide,
                                    child: _FaceToken(
                                      selected: erode,
                                      enabled: erodeOpen,
                                      accent: erodeAccent,
                                      sides: 3 + index % 6,
                                      label: erodeOpen ? '침식' : '침식 · 잠김',
                                      deny: _deny.isAnimating ? 1 - _deny.value : 0,
                                      pulse: tokenGuide ? _pulse.value : -1,
                                      onTap: erodeOpen
                                          ? () {
                                              store.markSeen(ProgressStore.seenErodeToken);
                                              _setFace(Face.erode);
                                            }
                                          : _denyFace,
                                    ),
                                  ),
                                  if (needsPrereq) ...[
                                    const SizedBox(width: 6),
                                    Text(prereqRoman, style: TextStyle(fontSize: 11, letterSpacing: 1, color: accentOf(erodePrereqChapters.first).withAlpha(150))),
                                  ],
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _node(BuildContext context, ProgressStore store, _CircuitLayout layout, int i, int number, Color accent, bool current) {
    final s = campaign[i];
    final p = layout.pos[i]!;
    final isDeep = !s.phase.isMain;
    final size = isDeep ? _deepSize : _mainSize;
    final open = store.stageUnlocked(i);
    final cleared = store.isCleared(s);
    final perfect = store.isPerfect(s);
    final lockedUntil = store.isLocked(s) ? store.lockedUntil(s) : null;
    // 터치 영역은 보이는 크기보다 넉넉하게
    const hit = 64.0;
    return Positioned(
      left: p.dx - hit / 2,
      top: p.dy - hit / 2,
      width: hit,
      height: hit,
      child: Semantics(
        button: true,
        enabled: open,
        label: '${isDeep ? '심화 해독 ' : ''}$number번 판${cleared ? ', 완료' : ''}${perfect ? ', 완벽' : ''}${open ? '' : ', 잠김'}${lockedUntil != null ? ', 잠시 닫힘. 길게 누르면 바로 엽니다' : ''}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: !open
              ? () => Sfx.play(SfxEvent.denied)
              : lockedUntil != null
                  ? () {
                      Sfx.play(SfxEvent.denied);
                      _showHoldGuide();
                    }
                  : () async {
                      Sfx.play(SfxEvent.ui);
                      final r = await Navigator.of(context).push(fadeRoute(GameScreen(controller: widget.controller, startIndex: i)));
                      if (!mounted) return;
                      if (r == routeErodeReveal) {
                        Navigator.of(this.context).maybePop(); // 회로 화면도 닫는다. 유물 선택 화면이 연출을 이어 받는다
                      } else if (r == 'locked') {
                        _showHoldGuide();
                      }
                    },
          // 닫힌 판을 길게 누르면 바로 연다 (토큰·광고 보상 자리, 지금은 무료)
          onLongPress: lockedUntil != null
              ? () {
                  Sfx.play(SfxEvent.unlock);
                  store.unlockNow(s);
                }
              : null,
          child: Center(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => CustomPaint(
                size: Size.square(size),
                painter: _NodePainter(
                  accent: accent,
                  deep: isDeep,
                  open: open,
                  cleared: cleared,
                  perfect: perfect,
                  graded: s.gradeMax > 0,
                  pulse: current ? _pulse.value : -1,
                  label: open && lockedUntil == null ? '$number' : '',
                  lock: lockedUntil == null ? -1 : _lockFraction(lockedUntil),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 잠금이 남은 비율 (1 = 방금 닫힘, 0 = 열림).
double _lockFraction(DateTime until) {
  final left = until.difference(DateTime.now()).inMilliseconds;
  return (left / ProgressStore.cooldown.inMilliseconds).clamp(0.0, 1.0).toDouble();
}

/// 앞면·뒷면 표식: 작은 유물 조각. 보는 면은 채워지고, 잠긴 면은 옅다.
class _FaceToken extends StatelessWidget {
  final bool selected, enabled;
  final Color accent;
  final int sides;
  final String label;
  final double deny;

  /// 0~1이면 눌러 보라는 맥동, 음수면 없음.
  final double pulse;
  final VoidCallback onTap;
  const _FaceToken({required this.selected, required this.enabled, required this.accent, required this.sides, required this.label, required this.onTap, this.deny = 0, this.pulse = -1});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 34,
          child: CustomPaint(painter: _TokenPainter(accent: accent, selected: selected, enabled: enabled, sides: sides, deny: deny, pulse: pulse)),
        ),
      ),
    );
  }
}

class _TokenPainter extends CustomPainter {
  final Color accent;
  final bool selected, enabled;
  final int sides;
  final double deny, pulse;
  _TokenPainter({required this.accent, required this.selected, required this.enabled, required this.sides, required this.deny, this.pulse = -1});

  Path _poly(Offset c, double r) {
    final path = Path();
    for (var k = 0; k < sides; k++) {
      final an = -math.pi / 2 + k * 2 * math.pi / sides;
      final pt = c + Offset(math.cos(an), math.sin(an)) * r;
      if (k == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const r = 9.0;
    final path = _poly(c, r);
    final col = deny > 0 ? Color.lerp(accent, red, deny)! : accent;
    if (pulse >= 0) {
      // 회로의 다음 판 맥박과 같은 모양: 바깥 윤곽이 번졌다 옅어진다
      canvas.drawPath(
          _poly(c, r + 3 + pulse * 4),
          Paint()
            ..color = col.withAlpha((50 * (1 - pulse)).round())
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      canvas.drawPath(
          _poly(c, r + 3 + pulse * 4),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeJoin = StrokeJoin.round
            ..color = col.withAlpha((190 * (1 - pulse * 0.7)).round()));
    }
    if (selected) {
      canvas.drawPath(
          path,
          Paint()
            ..color = col.withAlpha(60)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawPath(path, Paint()..color = col.withAlpha(90));
    }
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 1.8 : 1.2
          ..strokeJoin = StrokeJoin.round
          ..color = col.withAlpha(selected ? 255 : (enabled ? 150 : 60)));
    if (!enabled) {
      // 잠김: 가운데 작은 점
      canvas.drawCircle(c, 1.8, Paint()..color = col.withAlpha(deny > 0 ? 255 : 90));
    }
  }

  @override
  bool shouldRepaint(covariant _TokenPainter old) => old.selected != selected || old.enabled != enabled || old.accent != accent || old.sides != sides || old.deny != deny || old.pulse != pulse;
}

class _CircuitLayout {
  final Map<int, Offset> pos = {};
  final List<int> main;
  final List<int> deep;

  /// 심화 해독 판 → 갈라져 나온 본편 판.
  final Map<int, int> anchorOf = {};
  late final double height;

  _CircuitLayout(double width, this.main, this.deep, int chapterId, Face face) {
    final cw = width / _cols;
    for (var k = 0; k < main.length; k++) {
      final row = k ~/ _cols;
      final c = k % _cols;
      final col = row.isEven ? c : _cols - 1 - c;
      pos[main[k]] = Offset((col + 0.5) * cw, _topPad + row * _rowH);
    }
    final used = <String>{};
    for (var j = 0; j < deep.length; j++) {
      final anchor = deepAnchor(chapterId, j, face);
      final ap = pos[anchor];
      if (ap == null) continue;
      anchorOf[deep[j]] = anchor;
      // 화면 가운데 쪽으로 반 칸, 아래로 반 줄. 자리가 겹치면 반대쪽으로.
      var dir = ap.dx < width / 2 ? 1.0 : -1.0;
      var p = Offset(ap.dx + dir * cw / 2, ap.dy + _rowH / 2);
      if (!used.add('${p.dx.round()}/${p.dy.round()}')) {
        dir = -dir;
        p = Offset((ap.dx + dir * cw / 2).clamp(cw * 0.3, width - cw * 0.3).toDouble(), ap.dy + _rowH / 2);
        used.add('${p.dx.round()}/${p.dy.round()}');
      }
      pos[deep[j]] = p;
    }
    final rows = (main.length + _cols - 1) ~/ _cols;
    height = _topPad + rows * _rowH + 40;
  }
}

/// 회로 선. 직각으로 꺾이는 줄기와 45° 곁가지, 중간중간의 납땜 점.
class _TracePainter extends CustomPainter {
  final _CircuitLayout layout;
  final ProgressStore store;
  final Color accent;
  _TracePainter({required this.layout, required this.store, required this.accent}) : super(repaint: store);

  @override
  void paint(Canvas canvas, Size size) {
    final dimLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = ink.withAlpha(34);
    final litGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = accent.withAlpha(46)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    final lit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = accent.withAlpha(230);

    void trace(Path path, Offset via, bool on) {
      if (on) canvas.drawPath(path, litGlow);
      canvas.drawPath(path, on ? lit : dimLine);
      canvas.drawCircle(via, 2.6, Paint()..color = on ? accent : ink.withAlpha(46));
    }

    // 줄기: 같은 줄은 수평선, 줄이 바뀌는 곳은 아래로 내려가는 수직선
    final m = layout.main;
    for (var k = 1; k < m.length; k++) {
      final p0 = layout.pos[m[k - 1]]!, p1 = layout.pos[m[k]]!;
      // 앞 판을 풀었으면 이 구간에 힘이 흐른다
      final on = store.isCleared(campaign[m[k - 1]]);
      trace(
          Path()
            ..moveTo(p0.dx, p0.dy)
            ..lineTo(p1.dx, p1.dy),
          Offset.lerp(p0, p1, 0.5)!,
          on);
    }
    // 곁가지: 본편 판에서 수직으로 조금 내려온 뒤 45°로 꺾인다
    for (final e in layout.anchorOf.entries) {
      final p0 = layout.pos[e.value]!, p1 = layout.pos[e.key]!;
      final on = store.isCleared(campaign[e.value]);
      final dx = p1.dx - p0.dx;
      final drop = (p1.dy - p0.dy) - dx.abs();
      final knee = Offset(p0.dx, p0.dy + math.max(0.0, drop));
      trace(
          Path()
            ..moveTo(p0.dx, p0.dy)
            ..lineTo(knee.dx, knee.dy)
            ..lineTo(p1.dx, p1.dy),
          knee,
          on);
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter old) => old.layout != layout || old.accent != accent;
}

class _NodePainter extends CustomPainter {
  final Color accent;
  final bool deep, open, cleared, perfect;

  /// 등급 판인가 (완벽을 얻을 수 있는 판). 본편 판에는 별 자리가 없다.
  final bool graded;

  /// 0~1이면 다음에 풀 자리의 맥박, 음수면 없음.
  final double pulse;
  final String label;

  /// 잠시 닫힌 판: 남은 잠금 비율 (1 = 방금 닫힘). 음수면 열려 있음.
  final double lock;
  _NodePainter({required this.accent, required this.deep, required this.open, required this.cleared, required this.perfect, required this.pulse, required this.label, this.graded = false, this.lock = -1});

  Path _shape(Offset c, double r) {
    if (!deep) return Path()..addOval(Rect.fromCircle(center: c, radius: r));
    return Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r, c.dy)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 2;
    if (pulse >= 0) {
      canvas.drawPath(
          _shape(c, r + 5 + pulse * 5),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = accent.withAlpha((170 * (1 - pulse * 0.7)).round()));
    }
    if (cleared) {
      canvas.drawPath(
          _shape(c, r + 3),
          Paint()
            ..color = accent.withAlpha(50)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    }
    canvas.drawPath(_shape(c, r), Paint()..color = cleared ? Color.alphaBlend(accent.withAlpha(52), panel) : panel.withAlpha(open && lock < 0 ? 255 : 150));
    canvas.drawPath(
        _shape(c, r),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = cleared || pulse >= 0 ? 2 : 1.4
          ..strokeJoin = StrokeJoin.round
          ..color = cleared ? accent : ink.withAlpha(open ? 120 : 34));
    if (label.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(text: label, style: TextStyle(fontSize: deep ? 13 : 16, fontWeight: FontWeight.w600, color: cleared ? accent : ink.withAlpha(220))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    } else if (lock >= 0) {
      // 잠시 닫힘: 남은 시간만큼 붉은 원호가 줄어든다. 길게 누르면 바로 연다.
      canvas.drawArc(
          Rect.fromCircle(center: c, radius: r * 0.55),
          -math.pi / 2,
          2 * math.pi * lock,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = red.withAlpha(220));
      canvas.drawCircle(c, 2.0, Paint()..color = red.withAlpha(160));
    } else {
      // 잠긴 자리: 가운데 작은 점
      canvas.drawCircle(c, 2.2, Paint()..color = ink.withAlpha(50));
    }
    if (graded) {
      final s = Offset(c.dx + r * 0.72, c.dy - r * 0.72);
      if (perfect) {
        // 완벽: 오른쪽 위 작은 네 갈래 별
        final star = Paint()
          ..color = accent
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(s.translate(-4, 0), s.translate(4, 0), star);
        canvas.drawLine(s.translate(0, -4), s.translate(0, 4), star);
      } else if (cleared) {
        // 풀었지만 아직 완벽이 아닌 등급 판: 같은 자리에 테두리만 있는 네 갈래 별. 안 푼 판(열림·잠김)에는 별이 없다
        const o = 5.0, n = 1.5;
        final outline = Path()..moveTo(s.dx, s.dy - o);
        for (var k = 1; k < 8; k++) {
          final an = -math.pi / 2 + k * math.pi / 4;
          final rad = k.isEven ? o : n;
          outline.lineTo(s.dx + math.cos(an) * rad, s.dy + math.sin(an) * rad);
        }
        canvas.drawPath(
            outline..close(),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..strokeJoin = StrokeJoin.round
              ..color = accent.withAlpha((255 * 0.3).round()));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NodePainter old) =>
      old.pulse != pulse || old.cleared != cleared || old.open != open || old.perfect != perfect || old.graded != graded || old.label != label || old.accent != accent || old.lock != lock;
}
