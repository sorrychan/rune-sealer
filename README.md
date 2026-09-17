# Rune Seal — 봉인 해제 퍼즐 (Flutter 프로토타입)

글 없는 모바일 퍼즐. 금색 룬을 눌러 봉인을 깨고, 힘이 레이라인을 타고 퍼지는 연쇄를 설계한다.
웹 프로토타입 v3와 규칙·레벨이 같다.

## 실행

이 저장소에는 `lib/`, `test/`, `pubspec.yaml`만 들어 있다. 플랫폼 폴더는 로컬에서 생성한다.

```bash
cd rune_seal
flutter create . --project-name rune_seal --org com.example --platforms ios,android
flutter pub get
flutter test          # 규칙 엔진·솔버·생성기 검증 (JS 프로토타입과 같은 기대값)
flutter run
```

Flutter 3.22+ / Dart 3.5+ 기준.

## 구조

```
lib/
  core/
    level.dart        레벨 데이터 (RuneNode, Edge, Level)
    world.dart        규칙 엔진. 이벤트 큐 기반 결정론 시뮬레이션. 화면과 솔버가 공유
    solver.dart       최소 탭 → 최소 끊기 탐색
    generator.dart    시드 기반 절차적 생성 (데일리 퍼즐). mulberry32 + FNV-1a
  levels/
    hand_levels.dart  튜토리얼 21단계 (개념당 3~5단계) + 규칙 설명 텍스트
  game/
    game_controller.dart  상태·입력·고정 타임스텝(1/60) 업데이트. ChangeNotifier
    game_painter.dart     보드 렌더링 CustomPainter
    particle_pool.dart    Float32List SoA 파티클 + drawRawAtlas (1 드로우콜)
    game_screen.dart      Listener 입력, 하단 버튼, 규칙 카드
    rune_icons.dart       카드 아이콘
    sfx.dart              햅틱. 사운드는 엔진 연결 자리만
  main.dart
test/
  solver_test.dart
```

## 규칙 요약

| 요소 | 동작 |
|---|---|
| 금색 룬 | 누르면 깨지고 이웃으로 힘이 퍼짐. 고리 수만큼 더 맞아야 함 |
| 붉은 저주 룬 | 힘이 닿거나 누르면 실패 |
| 방패 저주 | 첫 힘은 흡수, 두 번째에 실패 |
| 보라 굴절 룬 | 받은 힘을 한 번만 튕겨 냄. 튕긴 힘은 룬에 고리를 씌우고 깨진 룬을 재봉인 |
| 흐르는 선 | 화살표 방향으로만 힘이 감 |
| 드래그 | 선 끊기 (횟수 제한) |

튜토리얼 구간(`Level.isTutorial`)은 실패해도 아무것도 차감하지 않고 길잡이를 바로 보여준다.
이후 유료 재도전 토큰·광고를 붙일 때는 `GameController.onFail`에서 `isTutorial`이 false일 때만 처리한다.

## 성능 메모

- 파티클은 최대 900개, 객체 없이 배열로 관리. `drawRawAtlas`로 한 번에 그린다.
- 발광은 런타임에 구운 48px 스프라이트 4종 + `BlendMode.plus`. 블러 필터는 쓰지 않는다.
- 배경은 `ui.Picture`로 캐시.
- 시뮬레이션은 고정 타임스텝, 렌더는 Ticker마다 보간 없이 그린다 (힘 위치는 clock 기준이라 프레임 독립).
- 먼저 저사양 Android 기기에서 DevTools 성능 탭으로 측정한 뒤 손댈 것.

## 다음 단계 후보

- 사운드 엔진 연결 (`sfx.dart`). flutter_soloud 권장 — 연쇄 음정 상승이 핵심 손맛
- 데일리 퍼즐: `generateLevel(dayKey, depth)`를 서버 시간 기준으로 호출
- 레벨 에디터: `Level`을 JSON으로 직렬화하면 바로 가능
