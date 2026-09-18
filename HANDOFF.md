# rune_seal 인수인계 문서

작성일: 2026-09-17 (구조 개편·보호막 반영판) · 마지막으로 확인한 커밋: `1b0b1f4`, 그 위에 미커밋 변경이 있을 수 있음
저장소: https://github.com/sorrychan/rune-sealer.git (로컬 폴더명 `rune_seal`)

> **새 PC에서 Claude에게 이어서 시킬 때:** 이 파일을 첨부하거나 저장소 폴더를 연결한 뒤
> "HANDOFF.md 읽고 이어서 진행해 줘"라고 하면 됩니다. 아래 0번이 Claude용 작업 규칙, 5번이 다음 할 일입니다.

---

## 0. Claude에게: 작업 규칙

사용자(Chan)는 Flutter 개발자이고 Mac에서 VSCode/Cursor로 개발한다. 한국어로 대화한다.

1. **진단 먼저, 수정은 그다음.** 원인을 추론으로 짐작해 고치지 말 것. 확인 가능한 결과를 본 뒤 그에 맞춰 수정한다.
2. **커밋 메시지·PR 본문에 AI 서명 금지.** `Co-Authored-By: Claude`, `Claude-Session:`, `Generated with Claude Code` 등을 넣지 않는다.
3. **커밋 명령은 한 번에 복사해 실행할 수 있는 터미널 명령 형태**(heredoc 또는 다중 `-m`)로 준다. 메시지 본문을 별도 블록으로 따로 주지 않는다. 커밋·푸시는 사용자가 요청할 때만 한다.
4. **외부 협업 도구(Linear 등)에 쓰는 작업은 건건이 승인**받는다. 묶어서 처리하지 않는다.
5. **Claude의 클라우드 작업 환경에는 Flutter/Dart SDK를 설치할 수 없었다**(다운로드 호스트 차단). Dart 코드는 Claude 쪽에서 실행 검증이 안 되므로, 수정 후에는 사용자가 Mac에서 아래를 돌려 결과를 붙여 주는 방식으로 확인한다.
   ```bash
   cd ~/rune_seal && flutter analyze && flutter test && flutter run
   ```
   규칙 엔진·솔버·생성기 로직은 `tools/verify/`의 Python 포트로 Claude가 직접 돌려볼 수 있다(4번 참고).
6. 사용자 폴더에서 `git status`/`git diff`를 돌릴 때는 `GIT_OPTIONAL_LOCKS=0`을 붙인다. 안 붙이면 지울 수 없는 `.git/index.lock`이 남아 사용자의 git이 막힌 적이 있다.
7. `--dart-define=SHOW_HIT=true`는 판정 원 확인용이다. 켜면 초록 원이 룬을 덮어 색이 탁해 보인다. 평소 실행 명령에는 넣지 않는다.

---

## 1. 게임 개요와 확정된 기획 방침

- **컨셉:** 고대 유물의 룬 봉인을 푸는 모바일 퍼즐. 금색 봉인 룬을 누르면 깨지고, 그 힘이 선을 타고 옆 룬으로 퍼진다(연쇄). 글 설명을 최소화하고 색과 형태로 규칙을 전달한다.
- **조작:** 탭 = 룬 깨기, 드래그 = 선 끊기. 판마다 탭 수·끊기 수가 정해져 있고 솔버가 구한 최소 해와 같다.
- **규칙(룬 종류):** 봉인(금) · 봉인 고리(여러 번 맞아야 깨짐) · 저주(붉은, 힘이 닿으면 실패) · 흐르는 선(한 방향) · 방패 저주(첫 힘 흡수) · 굴절(보라, 힘을 튕겨 이웃 봉인 룬에 고리를 씌우거나 깨진 룬을 다시 봉인).
- **규칙 색은 고정:** 금=봉인, 붉은=저주, 보라=굴절, 청록=끊기. 챕터가 바뀌어도 바꾸지 않는다. 챕터별로 달라지는 것은 배경 재질, 유물 디자인, 룬 안쪽 문양, 레이라인 톤, 파티클 강조색뿐이다.
- **튜토리얼 방침:** 새 개념마다 3~5판 튜토리얼. 튜토리얼 구간은 실패해도 차감·광고 유도 없음, 실패 직후 길잡이 표시. 굴절은 어려워서 개념을 나눠 가이드 단계를 앞에 둠.
- **파티클:** 심플하고 눈 안 아프게. 선 연결 없는 단독 룬 퍼즐은 넣지 않는다.
- **수익·리텐션 구상:** 데일리 퍼즐(전 세계 공통 시드) + 클리어 시 심화 도전, 연속 기록, 실패 시 유료 토큰 재도전.
- **앱 아이콘:** B안(위 룬이 깨지며 선을 타고 아래 두 룬으로 힘이 퍼지는 구도)으로 확정, `flutter_launcher_icons`로 적용 완료. 원본은 `assets/icon/`.
- **이력:** 웹 프로토타입 v3(튜토리얼 21단계)을 Flutter로 옮김. 웹 프로토타입 파일은 저장소에 없다. 실기기에서 화면 효과·성능은 문제없었음.

---

## 2. 코드 구조 (2026-09-17 구조 개편 후, 미커밋 상태일 수 있음 → `git status` 확인)

```
lib/
  main.dart                  ProgressStore.init → GlowAtlas → 첫 화면 결정(타이틀을 본 적 없으면 콜드 오픈 GameScreen, 있으면 TitleScreen)
  app/
    progress_store.dart      저장되는 모든 것: 판별 클리어/완벽 기록, 본 설명 카드, 설정(소리·진동), titleSeen, lastStage. 해금 판정도 여기
    routes.dart              fadeRoute
    theme.dart               메뉴 공통 색, 유물 강조색(relicAccent), MenuScaffold, TopBar
  core/                      Flutter 의존 없음
    level.dart               RuneType(seal, curse, shield, deflect, warden), Level.shells, Hint(tap/cut/shell), Phase(intro, learn, mix, finale, trial)
    world.dart               규칙 엔진. shell[i] = 보호막 겹 수, addShell(i), WorldFx.onShellAbsorb
    solver.dart              solveLevel(level, maxTaps, maxCuts, [budget, maxShells]). 최소 탭 → (끊기+보호막) 총합 최소 → 보호막 적은 쪽
    generator.dart           generateLevel(데일리, 난수 순서 고정), generateFromSpec(캠페인), GenSpec(cutCap/shellCap/minShells 포함), difficultyOf
  levels/
    hand_levels.dart         튜토리얼 25판(기존 21 + 보호막 4) + 설명 카드 문구
    campaign.dart            유물 6개 × (도입 + 익히기 8 + 섞기 8 + 마무리 1 + 시련 3) = 145판. Profile/ChapterDef/chapterSpecs/StageRef(key)
  game/
    game_controller.dart     판 하나의 플레이(세션). 저장은 store에 위임. start(i, coldOpen:), onColdOpenEnd/onChapterEnd 콜백
    game_painter.dart        보드·HUD. 규칙 색 gold/cyan/red/violet/silver
    game_screen.dart         입력(수호 룬 위에서 시작한 드래그 = 껍데기 끌기, 그 밖 14px 넘으면 선 끊기), 컨트롤 바, 설명 카드
    particle_pool.dart (GlowColor.silver 추가), rune_icons.dart ('shell' 아이콘), sfx.dart (soundOn/hapticsOn)
  screens/
    title_screen.dart        타이틀(문양은 앱 아이콘 B안 구도) → 유물 선택 / 오늘의 봉인(전 유물 마무리 후 개방) / 설정
    relic_select_screen.dart 한 화면에 유물 하나, 좌우 넘김(PageView). 유물 실루엣은 임시 도형(_RelicPainter)
    stage_select_screen.dart 구간별 격자. 잠김/열림/완료/완벽 표시
    settings_screen.dart     소리·진동·진행 기록 지우기
test/
  solver_test.dart           튜토리얼 최소 해(보호막 포함), 규칙 동작, 데일리 결정론
  campaign_test.dart         145판 생성·풀이, 구간 구성, 미학습 규칙 금지, 난이도 곡선, 결정론
```

### 확정·구현된 것

- **터치 판정 1.2배:** `hitScale = 1.8`, `hitRadius = max(24, runeRadius×1.8)`. `--dart-define=SHOW_HIT=true`로 판정 원 표시. 진단 당시 판정 반경은 `runeRadius×1.5`(390dp 폭에서 약 32dp)였고 "가장 가까운 룬 하나만" 규칙은 이미 있었다.
- **유물(챕터) 이름과 색:** I 아우렌의 태양판(금·모래 `E2B866`) · II 모르카의 가면(적갈 `B5544A`) · III 네리스의 성배(청록 `4FB8B0`) · IV 브론트의 방패(녹청 `8FA37A`) · V 아스텔의 천구(남색 `7C8BE0`) · VI 세라의 고치(은백 `CFD6E4`).
- **챕터 구성:** 도입(튜토리얼) → 익히기 8 → 섞기 8 → 마무리 1 → 시련 3(선택). 판 수는 `campaign.dart`의 `learnCount/mixCount/trialCount` 상수. 구간별 조건은 챕터마다 `Profile` 5개(learn, learnLate=익히기 마지막 2판, mix, mixLate=섞기 뒤 절반, finale=마무리·시련).
- **난이도 창:** 익히기 중심 2.75→5.0, 섞기 5.25→7.0(±0.5), 마무리 8.25(±0.75), 시련 7.5→8.0(±0.75). I은 −0.5(마무리·시련 −1), VI은 +0.5(learnLate 이후 +1).
- **`difficultyOf`** = 탭+끊기+보호막 + 0.5×max(0, 룬−5) + 특수 룬 수(수호 룬 제외) + 0.5×추가 고리 + 0.25×min(4, 흐르는 선).
- **시드:** `c{유물}-{learn|mix|fin|trial}-{i}/{v}`. 이 문자열(슬래시 앞)이 진행 저장 키이기도 하다. 도입 판 키는 `c{유물}-intro-{n}`. `_variantHint`는 첫 로딩을 빠르게 하려는 시작 번호 표이고 틀려도 결과는 같다.
- **해금:** 유물은 앞 유물의 마무리 판을 깨면 열림. 판은 바로 앞 판을 깨면 열림. 시련 3판은 마무리 판을 깨면 함께 열림.
- **"완벽":** 실패·다시 하기 없이 첫 시도에 깬 판. 탭·끊기 수에 여유를 주는 방식은 퍼즐이 쉬워져서 쓰지 않았다(제안 당시엔 +1 여유안을 언급했으나 구현은 이쪽). 지금은 표시만 하고 해금 조건에는 안 쓴다.
- **보호막 규칙:** 은백 수호 룬(육각)은 힘을 받지 않고 누를 수도 없다. 거기서 껍데기를 끌어 아무 룬에나 씌운다(수호 룬 자신, 이미 깨진 봉인 룬 제외, 룬당 최대 3겹). 껍데기 한 겹은 보라색이 아닌 힘(직접 탭 포함)을 한 번 흡수한다. 보라색(굴절) 힘은 껍데기를 무시한다. 판마다 껍데기 수(`Level.shells`)가 정해져 있고 HUD 셋째 줄에 은백 호로 표시.
- **첫 실행(콜드 오픈):** 메뉴 없이 첫 판 → 길잡이가 바로 떠 터치 유도(카드 없음) → 2번째 판에서 설명 카드 → '룬과 연쇄' 3판 뒤 타이틀. 두 번째 실행부터 타이틀에서 시작. 유물의 마무리 판이나 마지막 판을 깨면 스테이지 선택으로 돌아감.
- **컨트롤 바:** 나가기 · 다시 하기 · 규칙 보기. 이전/다음 판 버튼은 디버그 빌드에서만 보인다(해금 무시).
- **저장 키(SharedPreferences):** `cleared`, `perfect`, `seen`, `titleSeen`, `soundOn`, `hapticsOn`, `lastStage`. 예전 `stage`/`maxStage`는 읽지 않고 지운다(이전 진행은 초기화됨).
- 데일리용 `generateLevel(seed, depth)`은 난수 소비 순서를 유지했다. **`_buildGraph`와 이 함수 안의 난수 호출 순서를 바꾸면 데일리 결과가 바뀐다.** 솔버의 조합 정렬은 결과 고정을 위해 명시적 순서를 쓴다.

### 검증 상태
- Python 포트로 확인함: 튜토리얼 최소 해 일치(보호막 4판 포함), 생성 120판 전부 생성(FAIL 0), 난이도 곡선(구간 내 최대 상승 2.0, 마무리가 최고점, 새 유물 첫 판이 앞 유물 섞기 끝보다 쉬움).
- **구조 개편·보호막·화면 4종은 Dart로 한 번도 실행·컴파일해 보지 못했다.** 괄호 짝 검사만 했다. 사용자가 `flutter analyze && flutter test && flutter run` 결과를 주면 그에 맞춰 고친다.
- 이전 커밋(`0e1b54c`)은 사용자가 iOS 시뮬레이터에서 실행 확인함. 색 가시성 문제는 `SHOW_HIT` 옵션 탓이었다.
- 실기기에서 아직 안 본 것: 터치 1.8배 체감, 탭/드래그 구분 14px(Flutter 기본 18보다 작음. 살짝 밀린 탭이 드래그로 처리될 가능성, 추정·미확인), 껍데기 끌기 조작감.

---

## 3. 아직 정해지지 않은 것 / 임시인 것

- 유물 실루엣은 임시 도형이다. 챕터 테마 작업에서 유물별 그림으로 교체.
- 임시 문구: "RUNE SEAL / 봉인 해제", "유물 보러 가기", "오늘의 봉인", 구간 이름(도입·익히기·섞기·마무리·시련).
- 데일리는 모든 유물의 마무리 판을 깬 뒤 타이틀에서 열린다. "배운 규칙만 쓰는 연습 데일리"는 미정.
- "완벽" 기록을 해금 조건(예: 완벽 N개로 시련 개방)에 쓸지 미정.
- 껍데기를 아무 룬에나 놓을 수 있게 했다. 수호 룬과 이어진 룬으로 제한하는 변형은 보류.
- 소리 설정 스위치는 있으나 사운드 엔진이 아직 없다(`Sfx.tone`이 비어 있음).
- 언어 설정은 넣지 않았다(문구가 한국어 하나뿐).

---

## 4. 검증 도구 (`tools/verify/`)

Claude 환경에서 Dart를 못 돌리기 때문에 만든 Python 포트다. `lib/core`의 World·솔버·`_buildGraph`·`generateFromSpec`·`difficultyOf`와 1:1로 맞춰져 있다.

- `rs.py` — 엔진·솔버·생성기 포트.
- `camp.py` — 캠페인 스펙(= `campaign.dart`와 같은 값·같은 계산). `python3 camp.py`(전체, 수 분) 또는 `python3 camp.py 6`(유물 하나)를 돌리면 생성 판의 시드 변형, 룬 수, 탭·끊기, 특수 룬, 난이도 점수가 나온다.
- **`campaign.dart`의 스펙을 바꾸면 `camp.py`도 같이 바꾼다.** 새 규칙을 넣을 때는 `rs.py`의 World에도 같은 규칙을 넣고 먼저 Python으로 튜닝한 뒤 Dart에 옮긴다.
- 데일리용 `generateLevel(seed, depth)`은 포팅하지 않았다.

---

## 5. 다음 할 일

원래 계획: ① 터치 판정 → ② 챕터 데이터 구조 → ③ 생성기·난이도 테스트 → ④ 챕터 테마 → ⑤ 앱 아이콘.
①②③⑤ + 구조 개편(라우트·ProgressStore) + 유물 이름 + 145판 + 보호막(VI)까지 코드 반영. ④는 미착수.

1. 사용자에게 `flutter analyze && flutter test` 결과를 받아 컴파일 오류·실패를 먼저 고친다. (Python과 Dart의 생성 결과가 같은지는 `campaign_test.dart` 통과로 확정된다.)
2. 시뮬레이터/실기기 확인: 콜드 오픈 → 타이틀 → 유물 선택 → 스테이지 선택 → 게임 → 복귀 흐름, VI 유물의 껍데기 끌기.
3. 챕터 테마(④): I부터. 배경 재질, 룬 안쪽 문양, 레이라인 톤, 파티클 강조색, 유물 실루엣(`_RelicPainter` 교체).
4. 사운드 엔진 연결(`Sfx.tone`), 데일리 진입 조건 재검토.

---

## 6. 새 PC 준비

```bash
git clone https://github.com/sorrychan/rune-sealer.git rune_seal
cd rune_seal && flutter pub get && flutter test
```

- 포맷 전에 `git status`로 미커밋 변경이 없는지 확인하고 푸시한다.
- Claude 앱의 프로젝트 "M G D"에도 같은 내용이 `claude/rune_seal-handoff.md`로 저장돼 있다. 계정에 묶여 있어 PC를 포맷해도 남는다.
- 기기의 앱 진행 저장(SharedPreferences)은 옮길 필요 없다.

---

## 7. 2026-09-18 변경 (위 내용과 다르면 이 절이 우선)

사용자 피드백: 1유물을 깨 보니 분량이 데모 같고 풀어가는 느낌이 적다 → 대칭·기하 문양, 화면을 채우는 큰 판, 회로형 진행도, 마무리 판 없이 80% 해금, 나머지 20%는 "심화 해독".

- **캠페인 판을 앱에서 생성하지 않고 미리 굽는다.** `tools/levelgen/`(Python + C 솔버)이 만들어 `lib/levels/campaign_data.dart`(GENERATED, 156판)로 넣는다. `generateFromSpec`/`GenSpec`/`Profile`/`difficultyOf`/`_variantHint`는 삭제했다. `generateLevel`(데일리)은 그대로. 굽는 법은 `tools/levelgen/README.md`. `tools/verify/`는 쓸모없어졌다(`git rm -r tools/verify`).
- **문양:** 대칭군(mirror, dihedral 2~6, cyclic 3~6)으로 점과 선을 궤도 단위로 만든다. 고리·흐르는 선도 궤도 단위로 주고, 특수 룬만 대칭을 깨고 놓는다. 좌표는 소수 3자리(Dart 리터럴과 같은 double).
- **생각할 거리의 지표 = 풀이 밀도.** 최소 해의 준비 동작(끊기·보호막)에서 성공하는 탭 조합의 비율 × 같은 크기의 준비 동작 중 풀리는 것의 비율. 상한: 익히기 0.34, 섞기 0.16, 심화 0.08. 난이도 점수 = 이동 수 + 0.8×(−log2 밀도) + 0.12×룬 수 + 0.5×특수 룬 수. 구간 안에서 점수 오름차순.
- **진단에서 나온 설계 사실:** 저주 룬은 규칙상 "닿는 선을 전부 끊는다" 말고 해법이 없어서 그것만으로는 밀도가 1.0(아무 데나 눌러도 풀림)이 된다. 그래서 II 이후의 판에도 항상 봉인 고리를 섞어 "어디를 누를지"가 퍼즐이 되게 했다. 저주 자체에 깊이를 주려면 새 규칙이 필요하다(미정).
- **유물당 구성:** 도입(튜토리얼 3~6) + 익히기 8(룬 6~9) + 섞기 12(룬 8~12) = 본편, 심화 해독 6(룬 13~19, 탭 최대 6). `Phase { intro, learn, mix, deep }`, `phase.isMain`. 마무리·시련 구간은 없앴다. 전체 181판.
- **해금:** 유물의 약 80%(`unlockNeed` = 전체×0.8 내림, 본편 분량 이하)를 풀면 다음 유물. 본편은 앞 판을 풀면 다음 판. 심화 해독 j번째는 본편의 `deepAnchor` 판을 풀면 열린다(본편을 따라 고르게 갈라져 나옴). 데일리는 마지막 유물까지 80%를 채우면 열린다.
- **게임 흐름:** 본편은 끝까지 이어서 진행하고 마지막 판에서 회로 화면으로 복귀. 심화 해독은 한 판 풀 때마다 복귀.
- **스테이지 선택 = 회로 화면.** 배경에 유물(진행할수록 밝아짐, `RelicPainter`의 `dim`), 그 위로 4칸씩 굽이치는 줄기와 45° 곁가지(마름모 = 심화 해독). 푼 구간은 유물 색으로 빛나고 다음에 풀 자리는 맥박. `lib/screens/stage_select_screen.dart`, `relic_painter.dart`.
- **테스트:** `campaign_test.dart`는 구운 풀이를 Dart World로 재생, 룬 9개 이하 판은 Dart 솔버로 최소 해 재확인, 심화 비율 15~25%, 본편만으로 해금 가능, 미학습 규칙 금지, 점수 오름차순을 본다.
- **검증 상태:** C 솔버는 Python 솔버와 46판 비교해 일치. 구운 156판 전부 Python World 재생 통과. **Dart 쪽 변경(회로 화면, 해금 규칙, 데이터 파일)은 컴파일·실행 미확인.**
- 직전 커밋(`155e31d`, 화면 분리·보호막)은 사용자가 실행해 1유물을 깨 봤으므로 동작 확인된 것으로 본다.

---

## 8. 2026-09-18 힌트 시스템 (코드 반영, 실행 미확인)

- **결정:** 3단계 힌트(① 행동의 종류를 HUD에서 강조 → ② 정답이 속한 대칭 자리들을 은은하게 → ③ 정확한 한 수). 지금은 무제한, 판별 사용 횟수만 기록(`ProgressStore.hintUses`, 키 `hints`). 힌트를 본 판은 "완벽"에서 제외.
- **자동 길잡이는 도입(튜토리얼) 판에만.** 이전에는 모든 판에서 3초 가만히 있으면 첫 수가 떴다(퍼즐 무력화). 이제 그 밖의 판은 컨트롤 바의 전구 버튼(`_HintButton`)을 눌러야 한다. 힘이 이동 중이거나 계산 중이면 버튼이 꺼진다.
- **엔진 `lib/core/hint.dart`:** `findHint(HintQuery)`. ① `followPlan`: 저장된 풀이(`Level.plan`)에서 이미 둔 수(`_doneTaps`/`_doneShells`, 끊은 선)를 뺀 나머지를 지금 상태에 재생 → 풀리면 다음 수(즉시). ② 아니면 `solveFrom(world.copyQuiet(), …)`으로 지금 상태에서 다시 풂(`compute`로 격리에서, 예산 60만 시뮬레이션). ③ 해가 없으면 `deadEnd`(끝까지 찾았음) 또는 `unknown`(예산 소진, `SolveStats.exhausted`) → 화면에 안내 문구(`_HintNotice`).
- **풀이 데이터:** `Level.plan`(`Plan{cuts, shells, taps}`). 구운 156판은 `campaign_data.dart`에, 데일리는 `generateLevel`이 채움. 도입 25판은 plan 없음 → 솔버로 바로 구함(작아서 즉시).
- **2단계의 "대칭 자리":** `BakedStage.nodeOrbit`/`edgeOrbit`(emit_dart.py가 대칭군에서 다시 계산). 대칭 정보가 없는 판은 정답과 그 이웃으로 대신. 플레이어가 수를 두면 힌트 단계는 0으로 돌아간다.
- **주의:** 저장된 풀이는 여러 최소 해 중 하나일 뿐이다. 벗어난 뒤의 "더 풀 수 없다"는 솔버의 탐색 범위(끊기는 특수 룬에 닿는 선만) 안에서의 결론이다.
- **테스트:** `test/hint_test.dart` — 새 판 첫 수, 풀이에서 벗어난 뒤 다시 풀기, 막힌 상태, 도입 판, 보호막 판.

---

## 9. 2026-09-18 뒷면(침식)과 정화 룬 (코드 반영, 실행 미확인)

**수정(같은 날):** 정화 룬은 뒷면이 아니라 **VII 유물 「루미아의 등불」(민트)의 앞면**에서 새 개념으로 가르친다(도입 4판 + 생성 21판, `bake.py` 7번 밑판에 `erode.py`로 붉은 선·정화 룬을 얹은 것 = `out/erode7.json`이 앞면). 뒷면(침식)은 **그 유물 앞면 80% + `erodePrereqChapters`(=[7]) 80%**를 풀어야 열린다(`ProgressStore.faceUnlocked`). 뒷면에는 도입이 없고, VII에는 뒷면이 없다. 회로 화면의 침식 칩은 잠긴 이유(80% 후 / 루미아의 등불 후)를 표시한다. 아래 본문 중 "첫 유물 뒷면의 도입"은 이 수정으로 없어졌다.

- **결정:** 유물마다 "뒷면"이 있다. 같은 문양을 다른 조건으로 다시 푸는 층. 앞면을 80% 풀면 다음 유물과 함께 그 유물의 뒷면이 열린다. 첫 뒷면은 **침식**: 선 일부가 붉은 선이 되고, 봉인 룬 하나가 정화 룬으로 바뀐다. 다음 뒷면 후보는 "고대의 저주"(봉인이 깨질 때마다 저주가 한 칸 걷는다), "메아리"(두 힘이 만나는 선이 정화됨). 새 규칙 없는 변형(고리 한 겹 추가, 끊기 −1)은 데일리 변형용으로 보류.
- **규칙(엔진 셋 공통 — Dart `world.dart`, `tools/levelgen/rs.py`, `solver.c`):** 붉은 선(`Edge.cursed`)은 힘이 닿으면 실패하고 끊을 수 없다(`cutEdge`가 false). 정화 룬(`RuneType.purifier`, `RuneNode.path`)은 누르면 경로를 따라 걷고(탭 횟수를 쓰지 않는다), 걷는 중에 한 번 더 누르면 다음 룬에서, 아니면 끝에서 터진다. 터진 룬에 닿은 붉은 선은 보통 선이, 닿은 저주·방패 저주는 고리 1겹의 봉인 룬이 된다(`World.purified`, 깨야 한다). 정화 룬 자체는 힘을 받지 않는다(`isInert`). 타이밍이 아니라 "어느 룬에서 터뜨리는가"의 선택으로 만들어 솔버가 다룰 수 있게 했다.
- **솔버:** 출발(`launches` = [룬, 터지는 순번, …])을 끊기·보호막과 같은 준비 동작으로 열거하고 탭보다 먼저 적용한다(정화는 먼저 해서 손해 볼 일이 없다). 정화 룬이 있는 판에서는 저주 룬도 탭 후보에 넣는다(정화되면 봉인이 되므로). C 솔버와 Python 솔버 46판 비교 일치.
- **데이터:** `Plan.launches`, `Hint.launch`, `Move(kind: launch, index, arg=순번)`. `campaign_data.dart`에 `erodedStages`(유물 id → 판) 추가, 앞면 156 + 뒷면 115 = 271판. 뒷면은 앞면 판마다 붉은 선(선 궤도 1~2개)과 정화 룬(경로 2~4칸)을 얹고 앞면 풀이가 통하지 않으며 새 풀이가 정화 룬을 쓰는 것만 채택했다. 유물 V(굴절)는 13판만 나왔다(조건이 빡빡함, 나중에 재조정).
- **캠페인 구조:** `Face { front, erode }`. `campaign` 목록 = 모든 유물의 앞면 → 모든 유물의 뒷면. `chapterRange/chapterTracks/deepAnchor/resumeIndex/clearedIn` 은 `face` 인자를 받는다(기본 앞면). 뒷면 도입(정화 룬 튜토리얼 4판, lesson `purify`)은 첫 유물 뒷면에만 있다. 저장 키 `c{id}-erode-{intro|learn|mix|deep}-{i}`. 뒷면 해금 `faceUnlocked` = `chapterOpened`. 데일리 개방 조건은 앞면만 본다.
- **화면:** 회로 화면 위에 "봉인 | 침식" 칩. 침식 면은 유물 색에 붉은 기를 섞는다. 유물 선택 카드에 침식 진행 표시. 게임: 붉은 선(붉은 후광 + 가시), 정화 룬(민트 삼각형 + 갈 길의 점), 걷는 구슬(누르면 다음 룬에서 터짐), 정화 파티클·잔광. 규칙 색 추가: 민트 = 정화(`mint`, `GlowColor.mint`).
- **힌트:** 출발 수(launch)를 지원. 3단계 표시는 정화 룬 고리 + 터뜨릴 룬까지 흐르는 민트 점. `followPlan`은 이미 보낸 정화 룬을 대조한다(다른 자리에서 터뜨렸으면 풀이에서 벗어난 것).
- **테스트:** `solver_test.dart`에 정화 규칙 3개, `campaign_test.dart`에 뒷면 검사(붉은 선·정화 룬 존재, 풀이가 출발을 씀, 앞면엔 없음)와 출발 재생.
- **검증 상태:** 규칙·굽기는 Python/C로 확인. **Dart 쪽(엔진 확장, 솔버, 힌트, 화면, 데이터)은 컴파일·실행 미확인.** `flutter analyze && flutter test` 결과를 받아야 한다.

---

## 10. 2026-09-18 실패 조건·시도 횟수·개발자 옵션·잉크 제거 (코드 반영, 실행 미확인)

- **실패 정의:** 저주·붉은 선에 힘이 닿음, 또는 탭을 다 쓰고 힘이 멎었는데 봉인이 남음. 횟수가 남은 상태의 다시 하기·나가기·힌트의 "더 풀 수 없음"은 실패가 아니다.
- **시도 횟수(B):** 익히기·섞기 3회, 심화 4회, 도입 무제한(`ProgressStore.attemptsMax`). 실패마다 `recordFail`. 다 쓰면 그 판만 3분 닫힘(`lockedUntil`, `cooldown`), 회로로 돌아가며 안내 대화상자(남은 시간 + "바로 열기" = 토큰·광고 보상 자리, 지금은 무료 `unlockNow`). 닫힌 판은 회로에서 남은 시간을 붉게 표시. 게임 HUD 오른쪽 위에 남은 시도 눈금(마지막 하나는 붉게). 판을 풀면 시도 묶음·잠금은 지워진다. 데일리는 아직 시도 기록 없음.
- **등급(E):** 완벽(실패 0·다시 하기 0·힌트 0, 기존) ⊂ 깔끔(누적 실패 2회 이하, `isClean`) ⊂ 해독. 아직 해금·보상에는 안 쓴다.
- **저장 키:** `clean`, `fails`, `attempts`, `locks` (`key:value` 목록). 유물별 개발자 지우기·전체 초기화가 함께 지운다.
- **개발자 옵션(디버그 빌드 설정 화면):** 모든 유물·면·판 열기 스위치(`devUnlockAll`, 클리어로 기록하지 않음), 유물별 앞면 80%/앞면 전부/뒷면 전부/지우기.
- **잉크 물결 제거:** `ThemeData.splashFactory = NoSplash`, 누르는 동안의 옅은 밝아짐만 남김.
