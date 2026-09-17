import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game/game_controller.dart';
import 'game/game_screen.dart';
import 'game/particle_pool.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF15111F),
  ));
  final atlas = await GlowAtlas.build();
  final controller = GameController(atlas);
  await controller.init();
  runApp(RuneSealApp(controller: controller));
}

class RuneSealApp extends StatelessWidget {
  final GameController controller;
  const RuneSealApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rune Seal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF15111F),
        // 명조 계열을 쓰려면 pubspec에 폰트를 추가하고 여기 fontFamily를 지정
        useMaterial3: true,
      ),
      home: GameScreen(controller: controller),
    );
  }
}
