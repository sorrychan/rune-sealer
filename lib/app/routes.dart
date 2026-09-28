/// 화면 전환. 모든 화면이 같은 어두운 배경이라 밀기보다 페이드가 어울린다.
library;

import 'package:flutter/material.dart';

/// 게임 화면이 닫히며 돌려주는 값: 뒷면이 처음 열렸다. 회로 화면도 닫고 유물 선택 화면에서 연출을 보여 준다.
const routeErodeReveal = 'erode-reveal';

Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut), child: child),
    );
