# 루네로 감각·성취감 보강 계획

작성: 2026-09-24 · 목표: 아이와 어른 모두에게 왁뿌볼 같은 "꾹 → 뽀각" 촉감 경험 + 스스로 풀었다는 성취감

> Claude Code에게: 이 문서와 `HANDOFF.md`를 먼저 읽을 것. 작업 규칙은 HANDOFF 0절과 같다(진단 먼저, 커밋에 AI 서명 금지, 커밋 명령은 한 번에 복사할 수 있는 형태, 커밋은 요청할 때만).
> 이 환경에서는 `flutter analyze && flutter test`를 직접 돌릴 수 있으니, 단계마다 돌려서 통과를 확인하고 사용자의 실기기 확인을 받은 뒤 다음 단계로 간다.

---

## 작업 순서

각 단계는 따로 커밋할 수 있는 크기로 나눈다. 앞 단계를 실기기에서 확인한 뒤 다음 단계로 간다.

### 1단계. 소리·햅틱 뼈대 (소리 파일 없이도 동작)
- 먼저 진단: 지금 `Sfx`의 호출 지점을 전부 나열하고, 아래 "소리 이벤트 표"와 대조해 빠진 이벤트를 찾는다.
- `Sfx`를 이벤트 이름 기반으로 정리한다(`Sfx.play(SfxEvent.sealBreak, relic: 1, step: n)` 같은 형태). 파일이 없으면 조용히 넘어간다.
- 에셋 경로 규칙: `assets/sfx/common/<event>_<nn>.wav`, `assets/sfx/relic<N>/<event>_<nn>.wav`. 유물 전용 파일이 있으면 그걸, 없으면 common을 쓴다.
- 오디오 패키지는 지연이 짧고 여러 소리를 겹쳐 낼 수 있는 것으로 고른다(후보: `flutter_soloud`). 고르기 전에 실기기에서 탭→소리 지연을 재 본다.
- 연쇄음은 한 파일을 음높이만 바꿔 재생하는 방식과, 음마다 파일을 따로 두는 방식을 모두 지원한다(스텝 번호로 5음 음계를 오른다).
- 햅틱 매핑(아래 표)을 같은 이벤트에 붙인다. `hapticsOn` 설정을 따른다.

### 2단계. 누르는 촉감 (꾹 → 뽀각)
- 먼저 진단: 탭이 지금 손가락을 누를 때 판정되는지 뗄 때 판정되는지, 14px 탭/드래그 구분이 어디서 되는지 확인한다.
- 손가락이 닿으면 룬이 살짝 눌려 찌그러지고(80~120ms, 스케일 0.9 정도), 떼면 깨진다. 드래그로 바뀌면 원래 모양으로 돌아간다.
- 고리가 있는 룬은 한 겹씩 깨질 때마다 표면의 금이 늘어난다(마지막 겹 직전에는 금이 가득).
- 깨질 때 작은 파편 몇 조각이 튀었다가 사라지게 한다. 파티클은 지금처럼 심플하게.

### 3단계. 실패를 부드럽게
- 본편(익히기·섞기)에서는 시도 횟수를 다 써도 3분 잠금을 걸지 않는다. 잠금은 심화 해독과 침식 면에만 남긴다(`ProgressStore.attemptsMax`/`lockedUntil` 적용 범위만 바꾼다).
- 실패 연출: 힘이 저주·붉은 선에 닿은 경로를 느리게 한 번 다시 보여 준다(되감기처럼). 문구는 넣지 않는다.
- 실패음은 낮고 부드럽게. 아이를 놀라게 하는 날카로운 소리는 쓰지 않는다.
- 출시 전 별도 검토: 아이 이용자를 생각한 "바로 열기 = 광고·토큰" 정책(스토어 키즈 정책).

### 4단계. 클리어 순간
- 판을 풀면 보드 위로 유물 조각 하나가 떠올라 제자리에 맞춰지며 빛난다(1초 안쪽). 회로 화면의 진행이 판 안에서도 느껴지게.
- 완벽 등급이면 종소리 한 겹과 빛을 조금 더.

### 5단계. 글 대신 시연
- 규칙 설명 카드를 2~3초짜리 반복 시연으로 바꾼다(유령 손가락이 누르면 → 결과). 글은 한 줄 이하로 줄이거나 없앤다.
  - 유령 손가락(`lib/app/ghost_finger.dart`의 `paintGhostFinger`/`GhostTap`)과 단어 띄우기(`lib/app/floating_word.dart`)는 뒷면 안내 작업에서 먼저 만들었다(HANDOFF 13절). 첫 뒷면 판의 `purify` 카드도 여기서 시연으로 바뀐다.
- 규칙 다시 보기: HUD 길게 누르기는 그대로 두고, 힌트 전구 옆에 작은 시연 다시 보기 버튼을 둔다.
- 유물 이름은 평소에 표시하지 않는다. 유물이 처음 열릴 때와 앞면을 다 풀었을 때만 2초 동안 떠올랐다 사라진다.

### 6단계. 그냥 만지는 재미
- 타이틀 엠블럼, 유물 선택 화면의 유물, 다 푼 판에 남은 파편을 만지면 작게 반응한다(눌림·소리·햅틱). 진행에는 영향 없음.

### 7단계. 기획 결정이 필요한 것 (사용자와 먼저 상의)
- 유물 I~III을 "하나의 완결"처럼 느끼게 할 연출(예: III을 풀면 짧은 엔딩, 그 뒤 "더 깊은 층").
- 익히기 구간 끝마다 손으로 고른 "아하" 판 1개(배운 규칙을 뒤집어 쓰는 판). `tools/levelgen`에서 후보를 뽑아 사용자가 고른다.
- 진행 중인 기획 변경과 겹침: 모르카의 가면(II) 컨셉을 "힘 전달" 승리 조건으로 바꾸기로 한 것, 정화 룬 속도·조작 변경. 이 둘은 2~5단계의 연출에 영향을 준다.

---

## 소리 설계 원칙

1. **규칙 소리는 고정, 테마는 음색과 배경만.** 규칙 색을 고정한 것과 같다. 봉인이 깨지는 소리, 저주에 닿는 소리는 어느 유물에서나 같은 "모양"(길이·리듬·높낮이 흐름)이어야 귀로 규칙을 배운다. 유물마다 바뀌는 것은 재질감(모래·나무·유리·청동…)과 배경음, 연쇄음의 음계뿐이다.
2. **연쇄는 음계를 오른다.** 5음 음계(펜타토닉)라서 어떤 순서로 울려도 틀린 소리가 나지 않는다. 연쇄가 길수록 높이 올라가 긴 연쇄 자체가 보상이 된다.
3. **짧고 앞이 비지 않게.** 효과음은 첫 소리가 0ms에서 바로 시작해야 한다(앞 무음은 잘라낸다). 깨짐 계열은 100~300ms.
4. **아이 기준으로 부드럽게.** 실패음·경고음도 날카롭거나 크지 않게.

## 소리 이벤트 표 (공통)

| 이벤트 | 느낌 | Splice 검색어 예시 | 길이 | 햅틱 |
|---|---|---|---|---|
| `press` 룬 누름 | 아주 작고 말랑한 눌림 | squish soft, rubber press, foley squeeze | 50~100ms | 없음 또는 selection |
| `sealBreak` 봉인 깨짐 | 바삭한 "뽀각" | wax crack, ceramic snap, glass crack short, ice crack | 100~250ms, 변형 4~6개 | light~medium |
| `chainStep` 연쇄 한 칸 | 맑은 음 하나 | crystal pluck, glass chime one shot, kalimba note | 200~500ms, 5음 또는 1음(음높이 조절) | light |
| `ringCrack` 고리 한 겹 | 작은 "딱" | stone tick, small crack, knuckle knock | 60~150ms | light |
| `ringFinal` 마지막 겹 | sealBreak보다 크고 묵직 | big crack, stone break | 200~400ms | medium |
| `cut` 선 끊기 | 팽팽한 줄이 툭 | string snap, wire cut, short whoosh | 100~200ms | light |
| `shieldAbsorb` 방패 저주가 막음 | 둔한 금속 | muted metal clank, dampened hit | 100~200ms | medium |
| `deflect` 굴절(보라) | 튕겨 나가는 유리음 | glass ping, reverse chime, boing magic | 200~400ms | light |
| `reseal` 굴절 힘이 고리를 씌움·다시 봉인 | 낮게 잠기는 유리음 | glass lock low, reverse chime low | 200~400ms | medium |
| `shellPick` / `shellPlace` 보호막 | 집기: 천 스침 / 놓기: 부드러운 막 | cloth grab / bubble soft, force field short | 100~300ms | selection / light |
| `shellAbsorb` 껍데기 흡수 | 퐁 하고 꺼지는 막 | bubble pop soft | 100ms | light |
| `purifierWalk` 정화 룬 이동 | 걸음마다 작은 방울 | wind chime tick, bell tiny | 50~100ms | 없음 |
| `purifierBurst` 정화 폭발 | 반짝이며 퍼짐 | sparkle burst, magic whoosh bright | 300~600ms | medium |
| `purified` 붉은 선·저주 정화 | 지글 → 맑음 | sizzle to chime, cleanse | 300~500ms | light |
| `fail` 저주에 닿음 | 낮고 부드럽게 꺼짐 | low soft boom, reverse swell down, deflate | 400~800ms | heavy 한 번(약하게) |
| `clear` 판 해결 | 짧게 풀리는 화음 | magic reveal, resolve chord, harp gliss short | 0.8~1.5s | success 패턴 |
| `perfect` 완벽 | clear 위에 종 한 겹 | bell shimmer, high chime | 0.5~1s | 없음 |
| `relicPiece` 유물 조각 맞춤 | 돌이 제자리에 딸깍 | stone click, heavy latch | 200~400ms | medium |
| `unlock` 판·유물 열림 | 무거운 돌이 밀림 | stone slide, door open ancient | 0.5~1.5s | medium |
| `erodeRing` 뒷면이 열릴 때 유물마다 붉은 고리가 그려짐 | 낮게 스치며 번지는 소리 | dark swipe soft, low shimmer, ember whoosh | 300~600ms | light |
| `erodeReveal` 뒷면이 열릴 때 유물이 뒤집힘 (unlock 위에 겹침) | 낮은 드론 | dark drone low, sub swell, tension pad hit | 1.5~2.5s | 없음 |
| `hint` 힌트 | 은은한 반짝 | shimmer soft | 300~500ms | 없음 |
| `ui` 버튼·넘김 | 작고 건조한 딸깍 | ui click soft, wood tap | 30~80ms | selection |
| `denied` 할 수 없는 동작(횟수 소진·붉은 선·잠긴 판) | 작고 둔한 톡 | ui error soft, muted tick | 50~120ms | selection |

## 유물별 테마 레이어

유물마다 필요한 것은 ① 배경음 루프 하나, ② `sealBreak`·`chainStep`의 재질 변형(없으면 공통을 씀), ③ 연쇄음 음계의 조성이다. 조성은 유물마다 달리해 넘어갈 때 분위기가 바뀌게 한다.

| 유물 | 색·분위기 | 배경음 | 깨짐 재질 | 연쇄음 악기 | 조성 예시 | 검색어 예시 |
|---|---|---|---|---|---|---|
| I 아우렌의 태양판 | 금·모래, 따뜻함, 첫 만남 | 사막 바람, 멀리 흐르는 모래 | 사암·점토 | 황동 벨, 싱잉볼 | D 장조 5음 | desert wind ambience, sand trickle, singing bowl, clay crack |
| II 모르카의 가면 | 적갈, 부족·의식 | 낮은 북 맥동, 모닥불 | 마른 나무 | 칼림바, 마림바, 나무 블록 | A 단조 5음 | wood mask foley, kalimba, marimba one shot, wood crack |
| III 네리스의 성배 | 청록, 물·신전 | 물방울, 동굴 잔향 | 얼음·유리 | 글라스 하프, 물잔 | E 장조 5음 | water drop cave, glass harp, wine glass ring, ice crack |
| IV 브론트의 방패 | 녹청, 청동·요새 | 먼 대장간, 바람 부는 성벽 | 얇은 금속판(둔하게) | 징, 탱 드럼 | G 장조 5음 | bronze hit muted, gong soft, tank drum, metal plate crack |
| V 아스텔의 천구 | 남색, 밤하늘·별 | 넓은 패드, 반짝이 | 수정 | 첼레스타, 오르골 | C 장조 5음(높게) | celesta, music box, star shimmer, ambient pad night |
| VI 세라의 고치 | 은백, 부드러움·보호 | 숨결 같은 공기, 비단 스침 | 얇은 껍질·종이 | 펠트 피아노, 부드러운 벨 | F 장조 5음 | felt piano one shot, silk foley, airy pad, paper crack soft |
| VII 루미아의 등불 | 민트, 빛·정화 | 촛불 타닥임, 밤 벌레 | 유리 등갓 | 핸드벨, 유리 풍경 | B♭ 장조 5음 | candle crackle, handbell, glass wind chime, lantern glass |
| 침식 면(공통) | 붉은 기, 긴장 | 해당 유물 배경음 + 낮은 드론 | 같음 | 같음(살짝 어둡게) | 같은 으뜸음의 단조 5음 | dark drone low, tension pad subtle |

## 파일 규격

- 효과음: WAV 44.1kHz 16bit 모노, 앞 무음 제거, 피크 −3dBFS 근처, 같은 계열끼리 체감 음량을 맞춤.
  - 좌우가 서로 다른 소리(좌우 상관이 낮은 파일, 예: `clear_01`, `ringCrack_01`)는 모노로 합치면 작아지고 울림이 바뀌므로 스테레오로 둔다. 앞 무음은 −60dBFS 아래만 자르고 1ms 페이드인을 넣는다.
- 배경음: 30~90초 끊김 없는 루프, 스테레오, 효과음보다 한참 작게(−18~−24 LUFS 정도). 용량이 크면 OGG로.
- 연쇄음을 음마다 따로 둘 경우 `chainStep_1`~`chainStep_5`(낮은 음 → 높은 음).
- 이름 예: `assets/sfx/common/sealBreak_01.wav`, `assets/sfx/relic3/amb_loop.ogg`, `assets/sfx/relic3/chainStep_1.wav`.
- 라이선스: Splice 이용 약관에서 게임 효과음 사용 범위(가공 필요 여부, 원본 재배포 금지 등)를 한 번 확인해 둘 것.
