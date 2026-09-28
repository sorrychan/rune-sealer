/// 메뉴 화면 공통 색·부품.
///
/// 규칙 색(금=봉인, 붉은=저주, 보라=굴절, 청록=끊기, 은백=보호막)은 game_painter.dart에 있고 어디서나 같다.
/// 여기 유물 색은 분위기용 강조색일 뿐이다.
library;

import 'package:flutter/material.dart';

import '../game/game_painter.dart' show ink, red;
import '../game/sfx.dart';

const bgTop = Color(0xFF231C35);
const bgBottom = Color(0xFF0D0A15);
const panel = Color(0xFF1D1829);

/// 유물 강조색 (챕터 id 1~6 순).
const relicAccent = <Color>[
  Color(0xFFE2B866), // 아우렌의 태양판: 금·모래
  Color(0xFFB5544A), // 모르카의 가면: 적갈
  Color(0xFF4FB8B0), // 네리스의 성배: 청록
  Color(0xFF8FA37A), // 브론트의 방패: 녹청
  Color(0xFF7C8BE0), // 아스텔의 천구: 남색
  Color(0xFFCFD6E4), // 세라의 고치: 은백
  Color(0xFFA9F1D5), // 루미아의 등불: 민트(정화)
];

Color accentOf(int chapterId) => relicAccent[(chapterId - 1) % relicAccent.length];

/// 뒷면(침식)의 유물 색: 유물 색에 붉은 기를 섞는다.
Color erodeAccentOf(int chapterId) => Color.alphaBlend(red.withAlpha(110), accentOf(chapterId));

const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII'];

/// 메뉴 화면의 공통 바탕.
class MenuScaffold extends StatelessWidget {
  final Widget child;
  const MenuScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bgTop, bgBottom]),
        ),
        child: SafeArea(child: child),
      ),
    );
  }
}

/// 위쪽 줄: 뒤로 가기 · 제목 · 설정.
class TopBar extends StatelessWidget {
  final String? title;
  final bool showBack;
  final VoidCallback? onSettings;
  const TopBar({super.key, this.title, this.showBack = true, this.onSettings});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 4),
          if (showBack)
            IconButton(
              tooltip: '뒤로',
              icon: Icon(Icons.arrow_back_rounded, color: ink.withAlpha(190)),
              onPressed: () {
                Sfx.play(SfxEvent.ui);
                Navigator.of(context).maybePop();
              },
            )
          else
            const SizedBox(width: 48),
          Expanded(
            child: Text(title ?? '',
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, color: ink.withAlpha(220), letterSpacing: 1.5)),
          ),
          if (onSettings != null)
            IconButton(
              tooltip: '설정',
              icon: Icon(Icons.settings_outlined, color: ink.withAlpha(190)),
              onPressed: () {
                Sfx.play(SfxEvent.ui);
                onSettings!();
              },
            )
          else
            const SizedBox(width: 48),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
