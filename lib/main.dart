import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/progress_store.dart';
import 'game/game_controller.dart';
import 'game/game_screen.dart';
import 'game/particle_pool.dart';
import 'screens/title_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF15111F),
  ));
  final store = ProgressStore();
  await store.init();
  final atlas = await GlowAtlas.build();
  runApp(RuneSealApp(controller: GameController(atlas, store)));
}

class RuneSealApp extends StatelessWidget {
  final GameController controller;
  const RuneSealApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    // 첫 실행(타이틀을 아직 못 본 상태)은 메뉴 없이 곧장 첫 판: 콜드 오픈.
    // 도중에 앱을 껐다 켜면 '룬과 연쇄' 중 아직 안 깬 판부터 이어 간다.
    final coldStart = store.resumeIndex(1).clamp(0, GameController.coldOpenEnd - 1).toInt();
    return MaterialApp(
      title: 'Rune Seal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF15111F),
        // 명조 계열을 쓰려면 pubspec에 폰트를 추가하고 여기 fontFamily를 지정
        useMaterial3: true,
      ),
      home: store.titleSeen ? TitleScreen(controller: controller) : GameScreen(controller: controller, startIndex: coldStart, coldOpen: true),
    );
  }
}
