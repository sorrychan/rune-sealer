/// 스테이지 선택. 풀어야 할 유물을 배경에 두고, 회로를 따라가며 봉인을 푸는 모습으로 진행도를 보여준다.
///
/// 줄기(본편)는 위에서 아래로 굽이치는 회로이고, 심화 해독은 줄기에서 갈라져 나온 마름모 곁가지다.
/// 푼 구간은 유물 색으로 빛나고, 다음에 풀 자리는 맥박처럼 뛴다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/progress_store.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../core/level.dart';
import '../game/game_controller.dart';
import '../game/game_painter.dart' show ink, red, gold;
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

class _StageSelectScreenState extends State<StageSelectScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
  final ScrollController _scroll = ScrollController();
  bool _scrolled = false;
  Face _face = Face.front;

  void _setFace(Face f) {
    if (f == _face) return;
    setState(() {
      _face = f;
      _scrolled = false;
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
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
    final accent = erode ? Color.alphaBlend(red.withAlpha(110), accentOf(id)) : accentOf(id);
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
          final hasNext = index + 1 < chapters.length;
          final frontCleared = store.clearedIn(id);
          final hasErode = chapterRange(id, Face.erode).$2 > chapterRange(id, Face.erode).$1;
          final erodeOpen = hasErode && store.faceUnlocked(id, Face.erode);
          final prereqName = chapters.firstWhere((c) => c.id == erodePrereqChapters.first).name;
          final erodeLabel = erodeOpen
              ? '침식'
              : (!store.chapterOpened(id) ? '침식 · ${(unlockRatio * 100).round()}% 후' : '침식 · $prereqName 후');
          final status = erode
              ? (cleared >= total ? '침식을 모두 걷어냈습니다' : '침식 $cleared / $total')
              : frontCleared >= need
                  ? (hasNext ? '다음 유물이 열렸습니다' : '모든 봉인의 흐름을 읽었습니다')
                  : (hasNext ? '다음 유물까지 ${need - frontCleared}' : '해독 완료까지 ${need - frontCleared}');
          return Stack(
            children: [
              // 배경: 풀어야 할 유물. 진행할수록 밝아진다.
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
                            opened: cleared >= need,
                            progress: total == 0 ? 0 : cleared / total,
                            sides: 3 + index % 6,
                            dim: 0.22 + 0.33 * (total == 0 ? 0 : cleared / total),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  TopBar(
                    title: chapter.name,
                    onSettings: () => Navigator.of(context).push(fadeRoute(SettingsScreen(store: store))),
                  ),
                  Text(erode ? status : '봉인 $cleared / $total   ·   $status',
                      style: TextStyle(fontSize: 13, color: ink.withAlpha(170), letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  // 앞면(봉인) / 뒷면(침식) 전환. 뒷면은 앞면 80% + 정화 룬 유물 80%가 필요하다.
                  if (hasErode)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FaceChip(label: '봉인', selected: !erode, enabled: true, accent: accentOf(id), onTap: () => _setFace(Face.front)),
                        const SizedBox(width: 8),
                        _FaceChip(
                          label: erodeLabel,
                          selected: erode,
                          enabled: erodeOpen,
                          accent: Color.alphaBlend(red.withAlpha(110), accentOf(id)),
                          onTap: erodeOpen ? () => _setFace(Face.erode) : Sfx.denied,
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Expanded(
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
                                for (final i in [...main, ...deep])
                                  _node(context, store, layout, i, i - a + 1, accent, i == resume),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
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
        label: '${isDeep ? '심화 해독 ' : ''}$number번 판${cleared ? ', 완료' : ''}${perfect ? ', 완벽' : ''}${open ? '' : ', 잠김'}${lockedUntil != null ? ', 잠시 닫힘' : ''}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: !open
              ? Sfx.denied
              : lockedUntil != null
                  ? () => _showLocked(context, store, s, lockedUntil)
                  : () async {
                      final r = await Navigator.of(context).push(fadeRoute(GameScreen(controller: widget.controller, startIndex: i)));
                      if (r == 'locked' && context.mounted) {
                        final until = store.lockedUntil(s);
                        if (until != null) _showLocked(context, store, s, until);
                      }
                    },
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
                  pulse: current ? _pulse.value : -1,
                  label: open ? (lockedUntil != null ? _remaining(lockedUntil) : '$number') : '',
                  dim: lockedUntil != null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _remaining(DateTime until) {
  final s = until.difference(DateTime.now()).inSeconds.clamp(0, 359999);
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// 시도를 다 써서 닫힌 판: 남은 시간과 "바로 열기"(토큰·광고 보상 자리, 지금은 무료).
Future<void> _showLocked(BuildContext context, ProgressStore store, StageRef s, DateTime until) async {
  final open = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: panel,
      title: const Text('봉인이 저항합니다', style: TextStyle(fontSize: 18, color: ink)),
      content: Text('시도를 다 썼습니다. ${_remaining(until)} 뒤에 다시 열립니다.\n그동안 다른 판은 풀 수 있습니다.',
          style: TextStyle(fontSize: 14, height: 1.6, color: ink.withAlpha(200))),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('기다리기', style: TextStyle(color: ink.withAlpha(200)))),
        TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('바로 열기', style: TextStyle(color: gold))),
      ],
    ),
  );
  if (open == true) store.unlockNow(s);
}

/// 회로 위 각 판의 자리. 본편은 4칸씩 굽이치고, 심화 해독은 갈라져 나오는 본편 판의 대각선 아래에 둔다.
/// 앞면·뒷면 전환 칩.
class _FaceChip extends StatelessWidget {
  final String label;
  final bool selected, enabled;
  final Color accent;
  final VoidCallback onTap;
  const _FaceChip({required this.label, required this.selected, required this.enabled, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withAlpha(46) : Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: selected ? accent : ink.withAlpha(enabled ? 60 : 24))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(label, style: TextStyle(fontSize: 12, letterSpacing: 1, color: selected ? accent : ink.withAlpha(enabled ? 170 : 70))),
        ),
      ),
    );
  }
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
      trace(Path()..moveTo(p0.dx, p0.dy)..lineTo(p1.dx, p1.dy), Offset.lerp(p0, p1, 0.5)!, on);
    }
    // 곁가지: 본편 판에서 수직으로 조금 내려온 뒤 45°로 꺾인다
    for (final e in layout.anchorOf.entries) {
      final p0 = layout.pos[e.value]!, p1 = layout.pos[e.key]!;
      final on = store.isCleared(campaign[e.value]);
      final dx = p1.dx - p0.dx;
      final drop = (p1.dy - p0.dy) - dx.abs();
      final knee = Offset(p0.dx, p0.dy + math.max(0.0, drop));
      trace(Path()..moveTo(p0.dx, p0.dy)..lineTo(knee.dx, knee.dy)..lineTo(p1.dx, p1.dy), knee, on);
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter old) => old.layout != layout || old.accent != accent;
}

class _NodePainter extends CustomPainter {
  final Color accent;
  final bool deep, open, cleared, perfect;

  /// 0~1이면 다음에 풀 자리의 맥박, 음수면 없음.
  final double pulse;
  final String label;

  /// 잠시 닫힌 판 (남은 시간이 label로 온다).
  final bool dim;
  _NodePainter({required this.accent, required this.deep, required this.open, required this.cleared, required this.perfect, required this.pulse, required this.label, this.dim = false});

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
    canvas.drawPath(_shape(c, r), Paint()..color = cleared ? Color.alphaBlend(accent.withAlpha(52), panel) : panel.withAlpha(open ? 255 : 150));
    canvas.drawPath(
        _shape(c, r),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = cleared || pulse >= 0 ? 2 : 1.4
          ..strokeJoin = StrokeJoin.round
          ..color = cleared ? accent : ink.withAlpha(open ? 120 : 34));
    if (label.isNotEmpty) {
      final tp = TextPainter(
        text: TextSpan(
            text: label,
            style: TextStyle(fontSize: dim ? 11 : (deep ? 13 : 16), fontWeight: FontWeight.w600, color: dim ? red.withAlpha(220) : (cleared ? accent : ink.withAlpha(220)))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    } else {
      // 잠긴 자리: 가운데 작은 점
      canvas.drawCircle(c, 2.2, Paint()..color = ink.withAlpha(50));
    }
    if (perfect) {
      // 완벽: 오른쪽 위 작은 네 갈래 별
      final s = Offset(c.dx + r * 0.72, c.dy - r * 0.72);
      final star = Paint()
        ..color = accent
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(s.translate(-4, 0), s.translate(4, 0), star);
      canvas.drawLine(s.translate(0, -4), s.translate(0, 4), star);
    }
  }

  @override
  bool shouldRepaint(covariant _NodePainter old) =>
      old.pulse != pulse || old.cleared != cleared || old.open != open || old.perfect != perfect || old.label != label || old.accent != accent || old.dim != dim;
}
