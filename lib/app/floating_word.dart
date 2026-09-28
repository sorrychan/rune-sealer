/// 단어 하나를 잠깐 띄웠다가 사라지게 한다. 글을 줄이는 방침에서 이름만은 한 번 보여 주고 싶을 때
/// (뒷면이 처음 열릴 때의 "침식", 5단계의 유물 이름).
library;

import 'package:flutter/material.dart';

class FloatingWord extends StatefulWidget {
  final String text;
  final Color color;

  /// 나타나서 사라질 때까지. 앞 20%에 떠오르고 뒤 20%에 사라진다.
  final Duration duration;
  const FloatingWord({super.key, required this.text, required this.color, this.duration = const Duration(seconds: 2)});

  @override
  State<FloatingWord> createState() => _FloatingWordState();
}

class _FloatingWordState extends State<FloatingWord> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: widget.duration)..forward();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, child) {
          final t = _t.value;
          final a = t < 0.2 ? t / 0.2 : (t > 0.8 ? (1 - t) / 0.2 : 1.0);
          final e = Curves.easeOut.transform(a.clamp(0.0, 1.0));
          return Opacity(opacity: e, child: Transform.translate(offset: Offset(0, 6 * (1 - e)), child: child));
        },
        child: Text(
          widget.text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, letterSpacing: 10, color: widget.color, shadows: [
            Shadow(color: widget.color.withAlpha(120), blurRadius: 14),
          ]),
        ),
      ),
    );
  }
}
