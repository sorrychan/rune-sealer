import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/backup_sync.dart';
import 'app/firebase_backup.dart';
import 'app/progress_store.dart';
import 'firebase_options.dart';
import 'game/game_controller.dart';
import 'game/game_screen.dart';
import 'game/particle_pool.dart';
import 'game/sfx.dart';
import 'screens/title_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(Sfx.init()); // 소리 엔진은 기다리지 않는다. 준비되기 전의 소리는 넘어간다
  // 웹: 길게 누르기(해방)·우클릭에 브라우저 메뉴가 뜨지 않게 한다
  if (kIsWeb) unawaited(BrowserContextMenu.disableContextMenu());
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF15111F),
  ));
  final store = ProgressStore();
  await store.init();
  unawaited(_startBackup(store)); // 서버 백업은 기다리지 않는다. 안 되면 기기 기록만으로 돈다
  final atlas = await GlowAtlas.build();
  runApp(RuneSealApp(controller: GameController(atlas, store)));
}

/// 진행 기록의 서버 백업을 켠다 (익명 로그인 → 서버 기록 받기 → 이후 변경을 올림).
/// Firebase 에 등록하지 않은 플랫폼(지금은 웹만 등록)이나 네트워크가 없을 때는 조용히 넘어간다.
Future<void> _startBackup(ProgressStore store) async {
  try {
    final backup = await FirebaseBackup.connect(DefaultFirebaseOptions.currentPlatform);
    await BackupSync(store, backup).start();
  } catch (e) {
    debugPrint('backup: 시작하지 못함 ($e)');
  }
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
      title: '루네로',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF15111F),
        // 명조 계열을 쓰려면 pubspec에 폰트를 추가하고 여기 fontFamily를 지정
        useMaterial3: true,
        // 터치 지점에서 퍼지는 Material 잉크 물결은 이 게임의 분위기와 맞지 않는다.
        // 버튼·카드·유물·판은 누르는 동안 옅게 밝아졌다가 페이드로 돌아오는 것으로 대신한다.
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: const Color(0x14EFE4CF),
      ),
      // 웹·데스크톱의 기본값은 마우스로 끌어 넘기기를 막는다. 유물 카드 넘기기가 마우스로도 되게 모든 입력 장치를 허용한다.
      scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      builder: (context, child) => _PortraitFrame(child: child!),
      home: store.titleSeen ? TitleScreen(controller: controller) : GameScreen(controller: controller, startIndex: coldStart, coldOpen: true),
    );
  }
}

/// 모든 화면이 세로 화면 배치다. 가로로 넓은 창(웹·데스크톱)에서는 가운데에 세로 화면 폭만큼만 쓴다.
/// 폰과 세로로 긴 창에서는 아무것도 하지 않는다.
class _PortraitFrame extends StatelessWidget {
  final Widget child;
  const _PortraitFrame({required this.child});

  /// 이보다 넓으면 양옆을 비운다 (가로:세로 = 9:16).
  static const maxAspect = 9 / 16;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.height * maxAspect;
    if (mq.size.width <= width) return child;
    return ColoredBox(
      color: const Color(0xFF0E0B15),
      child: Center(
        child: SizedBox(
          width: width,
          child: MediaQuery(
            data: mq.copyWith(size: Size(width, mq.size.height)),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}
