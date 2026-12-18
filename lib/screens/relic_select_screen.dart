/// 유물 선택. 한 화면에 유물 하나, 좌우로 넘긴다. 유물이 몇 개로 늘어도 같은 화면으로 감당한다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/floating_word.dart';
import '../app/progress_store.dart';
import '../app/routes.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/game_painter.dart' show ink, red;
import '../game/sfx.dart';
import '../levels/campaign.dart';
import 'relic_painter.dart';
import 'settings_screen.dart';
import 'stage_select_screen.dart';

class RelicSelectScreen extends StatefulWidget {
  final GameController controller;
  final int initialChapterId;
  const RelicSelectScreen({super.key, required this.controller, this.initialChapterId = 1});

  @override
  State<RelicSelectScreen> createState() => _RelicSelectScreenState();
}

class _RelicSelectScreenState extends State<RelicSelectScreen> with TickerProviderStateMixin {
  late final PageController _pages;
  late int _page;

  // ── 뒷면(침식)이 처음 열리는 연출 ──
  // 열린 유물을 차례로 넘기며 바깥에 붉은 고리를 그리고, 첫 유물로 돌아와 한 번 뒤집어 뒷면을 보여 준다.
  // 그동안 "침식" 한 단어가 떴다 사라진다. 아무 데나 누르면 건너뛴다.

  /// 연출 중인 유물들 (비어 있으면 연출 중이 아님).
  List<int> _reveal = const [];

  /// 고리를 다 그린 유물. 연출 중에 아직 차례가 오지 않은 유물은 고리를 숨긴다.
  final Set<int> _ringDone = {};
  int _ringNow = -1;
  late final AnimationController _ring = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  /// 유물이 뒤집혀 뒷면을 보였다가 한 바퀴 돌아 앞면으로 오는 동안.
  late final AnimationController _turn = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  bool _word = false;

  @override
  void initState() {
    super.initState();
    _page = chapters.indexWhere((c) => c.id == widget.initialChapterId).clamp(0, chapters.length - 1).toInt();
    _pages = PageController(initialPage: _page, viewportFraction: 0.86);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeReveal());
  }

  @override
  void dispose() {
    _ring.dispose();
    _turn.dispose();
    _pages.dispose();
    super.dispose();
  }

  /// 처음 들어올 때와 다른 화면에서 돌아올 때마다 확인한다. 뒷면을 연 판을 풀면 게임·회로 화면이 닫히며 여기로 온다.
  Future<void> _maybeReveal() async {
    final store = widget.controller.store;
    final list = store.erodeRevealPending;
    if (!mounted || list.isEmpty || _reveal.isNotEmpty) return;
    // 시작할 때 기록한다: 도중에 나가도 다시 판을 끊고 돌아오지 않게.
    store.markSeen(ProgressStore.seenErodeReveal);
    setState(() {
      _reveal = list;
      _ringDone.clear();
    });
    try {
      for (final id in list) {
        await _goTo(id);
        if (!mounted || _reveal.isEmpty) return;
        setState(() => _ringNow = id);
        Sfx.play(SfxEvent.erodeRing);
        await _ring.forward(from: 0).orCancel;
        _ringDone.add(id);
        _ringNow = -1;
      }
      await _goTo(list.first);
      if (!mounted || _reveal.isEmpty) return;
      setState(() => _word = true);
      Future.delayed(const Duration(milliseconds: 2100), () {
        if (mounted) setState(() => _word = false);
      });
      Sfx.play(SfxEvent.unlock);
      Sfx.play(SfxEvent.erodeReveal);
      await _turn.forward(from: 0).orCancel;
    } on TickerCanceled {
      // 건너뛰었거나 화면을 떠났다
    }
    if (mounted) _endReveal();
  }

  void _skipReveal() {
    _ring.stop();
    _turn.stop();
    setState(() => _word = false);
    _endReveal();
  }

  void _endReveal() {
    if (_reveal.isEmpty) return;
    setState(() {
      _reveal = const [];
      _ringNow = -1;
    });
  }

  Future<void> _goTo(int chapterId) async {
    final i = chapters.indexWhere((c) => c.id == chapterId);
    if (i < 0 || !_pages.hasClients || _page == i) return;
    final dist = (i - _page).abs();
    await _pages.animateToPage(i, duration: Duration(milliseconds: 240 + 80 * math.min(dist, 5)), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.controller.store;
    final revealing = _reveal.isNotEmpty;
    return MenuScaffold(
      child: AnimatedBuilder(
        animation: Listenable.merge([store, _ring, _turn]),
        builder: (context, _) => Stack(
          children: [
            Column(
              children: [
                TopBar(
                  title: '유물',
                  onSettings: () => Navigator.of(context).push(fadeRoute(SettingsScreen(store: store))).then((_) => _maybeReveal()),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: chapters.length,
                    onPageChanged: (i) {
                      if (!revealing) Sfx.play(SfxEvent.ui);
                      setState(() => _page = i);
                    },
                    itemBuilder: (context, i) {
                      final id = chapters[i].id;
                      double? draw;
                      var glow = 0.0;
                      if (_reveal.contains(id)) {
                        if (id == _ringNow) {
                          // 앞 60% 동안 한 바퀴 그리고, 밝게 번진 빛은 뒤 40% 동안 가라앉는다
                          final v = _ring.value;
                          draw = math.min(1.0, v / 0.6);
                          glow = v < 0.6 ? 1 : 1 - (v - 0.6) / 0.4;
                        } else {
                          draw = _ringDone.contains(id) ? 1 : 0;
                        }
                      }
                      final first = revealing && id == _reveal.first;
                      return _RelicPage(
                        controller: widget.controller,
                        chapter: chapters[i],
                        index: i,
                        ringDraw: draw,
                        ringGlow: glow,
                        turn: first && _turn.isAnimating ? _turn.value : null,
                        word: first && _word,
                        onReturn: _maybeReveal,
                      );
                    },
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
            // 연출 중에는 입력을 막고, 누르면 건너뛴다.
            if (revealing)
              Positioned.fill(
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _skipReveal),
              ),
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

  /// 뒷면이 열리는 연출 중: 침식 고리가 그려진 정도(null이면 평소대로)와 번지는 빛.
  final double? ringDraw;
  final double ringGlow;

  /// 뒷면이 열리는 연출 중 한 바퀴 뒤집히는 진행 (0~1, null이면 뒤집지 않음).
  final double? turn;

  /// 이름 자리에 "침식"을 띄운다.
  final bool word;

  /// 회로 화면에서 돌아왔을 때.
  final VoidCallback onReturn;
  const _RelicPage({
    required this.controller,
    required this.chapter,
    required this.index,
    required this.onReturn,
    this.ringDraw,
    this.ringGlow = 0,
    this.turn,
    this.word = false,
  });

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final open = store.chapterUnlocked(chapter.id);
    final (a, b) = chapterRange(chapter.id);
    final total = b - a;
    final cleared = store.clearedIn(chapter.id);
    final opened = store.chapterOpened(chapter.id);
    final accent = accentOf(chapter.id);
    final (ea, eb) = chapterRange(chapter.id, Face.erode);
    final hasErode = eb > ea && store.faceUnlocked(chapter.id, Face.erode);
    // 진행은 글자 대신 고리로: 바깥 고리가 차오르고, 다음 유물이 열리는 자리에 눈금이 있다.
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
          onTap: open
              ? () {
                  Sfx.play(SfxEvent.ui);
                  Navigator.of(context).push(fadeRoute(StageSelectScreen(controller: controller, chapterId: chapter.id))).then((_) => onReturn());
                }
              : () => Sfx.play(SfxEvent.denied),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              children: [
                Text(roman[index % roman.length], style: TextStyle(fontSize: 18, letterSpacing: 3, color: accent.withAlpha(open ? 255 : 90))),
                const Spacer(),
                AspectRatio(
                  aspectRatio: 1,
                  child: _turned(
                    CustomPaint(
                      painter: RelicPainter(
                        accent: accent,
                        open: open,
                        opened: opened,
                        progress: total == 0 ? 0 : cleared / total,
                        sides: 3 + index % 6,
                        mark: total == 0 ? -1 : unlockNeed(chapter.id) / total,
                        erode: hasErode ? store.clearedIn(chapter.id, Face.erode) / (eb - ea) : -1,
                        erodeDraw: ringDraw ?? 1,
                        erodeGlow: ringGlow,
                        full: store.fullIn(chapter.id),
                        fullTotal: store.gradeTotal(chapter.id),
                      ),
                    ),
                    // 뒷면: 회로 화면의 침식 면과 같은 그림
                    CustomPaint(
                      painter: RelicPainter(
                        accent: erodeAccentOf(chapter.id),
                        open: true,
                        opened: false,
                        progress: eb > ea ? store.clearedIn(chapter.id, Face.erode) / (eb - ea) : 0,
                        sides: 3 + index % 6,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 30,
                  child: word
                      ? OverflowBox(maxHeight: 64, child: FloatingWord(text: '침식', color: Color.lerp(red, ink, 0.35)!))
                      : open
                          ? Text(chapter.name, textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: ink.withAlpha(240), letterSpacing: 1))
                          : Icon(Icons.lock_outline_rounded, size: 22, color: ink.withAlpha(90)),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 20,
                  child: open && !word ? Text(chapter.rule, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: ink.withAlpha(160))) : null,
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 뒤집히는 연출: 앞 30%에 뒷면으로 넘어가 40% 동안 보이고, 같은 방향으로 마저 돌아 앞면으로 온다.
  Widget _turned(Widget front, Widget back) {
    final t = turn;
    if (t == null) return front;
    final double angle;
    if (t < 0.3) {
      angle = math.pi * Curves.easeInOut.transform(t / 0.3);
    } else if (t < 0.7) {
      angle = math.pi;
    } else {
      angle = math.pi + math.pi * Curves.easeInOut.transform((t - 0.7) / 0.3);
    }
    final showBack = angle > math.pi / 2 && angle < 3 * math.pi / 2;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateY(showBack ? angle - math.pi : angle),
      child: showBack ? back : front,
    );
  }
}
