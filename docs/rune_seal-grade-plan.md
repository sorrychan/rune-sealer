# 심화 해독 등급(완벽 = 봉인 룬 최대치) 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

작성: 2026-12-17 · `docs/HANDOFF.md` 0절 작업 규칙을 그대로 따른다(진단 먼저, 커밋에 AI 서명 금지, 커밋 명령은 한 번에 복사할 수 있는 형태, 커밋·푸시는 사용자가 요청할 때만, `GIT_OPTIONAL_LOCKS=0`).

**Goal:** 유물마다 심화 해독 6판을 "등급 판"으로 만들어, 그 판에서 깰 수 있는 봉인 룬을 최대로 깨면 완벽으로 기록하고 유물 선택 화면에서 유물별 달성 수(0~6)를 보여 준다.

**Architecture:** 굽기 도구(`tools/levelgen2`)가 판마다 예산 안 모든 풀이의 "깨지는 봉인 룬 수"를 세어 심화 자리에는 그 수가 풀이에 따라 달라지는 판만 넣고, 최대치(`maxSeals`)와 최대치 풀이를 데이터에 굽는다. 게임은 연쇄가 멎은 뒤 `World.brokenSeals`를 `maxSeals`와 비교해 완벽을 정한다. 본편(도입·익히기·섞기)에는 등급이 없고 클리어만 기록한다.

**Tech Stack:** Python 3 + C 솔버(`tools/levelgen2`), Flutter/Dart(`lib/`), `flutter_test`, SharedPreferences, Firestore 백업(필드 이름은 그대로).

**Spec:** 이 문서의 「1. 결정과 근거」. 별도 사양 문서는 없다. 승리 조건·예산 규칙은 `docs/rune_seal-v2-plan.md` 13-2, 굽기 조건은 `tools/levelgen2/README.md`.

## 1. 결정과 근거

2026-12-16~17에 지금 생성기로 후보를 다시 뽑아 잰 결과다(섞기·심화 126자리, 후보 1,777개, 자리당 15~45초. 실제 굽기는 120~180초라 후보 수는 더 많다).

| 결정 | 근거 |
|---|---|
| 등급 기준은 그 판의 최대치 대비 | 최선의 풀이도 봉인 룬의 평균 71%만 깬다. "전부 깨기"가 가능한 판은 9% |
| 등급은 2단(클리어 / 완벽) | 개수가 달라지는 후보의 61%가 2단계, 차이는 대부분 1~2개 |
| 등급 판은 유물마다 심화 6판 | II 섞기는 후보 306개 중 302개가 풀이 하나뿐(잇기만 쓰는 퍼즐). 일곱 유물이 같은 개수를 가지려면 심화뿐. 심화 6자리 채움: I·II·III·IV·VII 6/6, V 5/6, VI 4/6(45초 표본) |
| 본편의 완벽 별은 없앤다 | 완벽의 뜻을 하나로. 예전 뜻(첫 해방에 풀기)은 폐기 |
| 예산 여유(+1)는 주지 않는다 | 끊기 +1: 최대치가 커지는 161판 중 134판이 "저주에 닿는 선만 끊기"로 완벽. 잇기 +1: 98판 중 32판은 풀이가 없어짐 |
| 모든 구운 판은 봉인 룬 3개 이상 | 지금 캠페인에 봉인 룬 0개 3판·1개 4판, 데일리에 0개 1판·1개 3판. 조건을 걸어도 II 익히기 자리당 40개 중 27~34개 남음 |
| 심화 안에서 "요령이 안 통하는 판"을 조금 우선 | 끊기만 쓰는 후보의 91%는 저주에 가장 가까이 끊으면 최대치. 필수 조건으로는 후보가 모자라 우선 조건으로만 |
| 등급 판의 힌트는 최대치 풀이를 가리킨다 | 지금 힌트 풀이가 최대치인 후보는 30% |
| 3단계 힌트를 본 판은 완벽이 아니다 (그대로) | 힌트가 최대치 풀이를 알려 주므로 |
| 실패·다시 하기는 완벽과 무관 | 여러 번 시도해 최대치를 찾는 것이 목적 |
| 시도 제한은 이미 푼 판에도 그대로 두고, 닫히는 시간을 3분 → 2분으로 | 사용자 결정(12-17): 시도를 다 쓰면 과부하처럼 잠깐 닫히는 것은 괜찮다. 3분은 길다 |
| 오늘의 봉인에는 등급이 없다 | 지금도 완벽 기록이 없다. 봉인 룬 3개 이상 조건만 적용 |

## Global Constraints

- 예산은 최소 해 그대로다(`Level.cuts/links/shells`). 등급 때문에 예산·`need`·승리 조건을 바꾸지 않는다.
- "봉인 룬 수"는 **원래 종류가 봉인(`seal`)인 룬** 가운데 연쇄가 **멎었을 때** 깨져 있는 것만 센다. 정화로 봉인이 된 저주는 세지 않고, 굴절로 다시 봉인된 룬은 깨진 것으로 치지 않는다. Python·Dart가 같은 값을 내야 한다.
- 등급 판 = 캠페인 앞면 심화 해독(`Phase.deep`) 판 중 `maxSeals > 0`인 판. 유물마다 정확히 6판.
- 봉인 룬 최소 개수 `MIN_SEALS = 3`. 도입 판(손 판)은 예외.
- 판 키(`c{유물}-{구간}-{순번}`)는 바꾸지 않는다. 다시 구우면 같은 키의 판 내용이 바뀐다(실사용자 없음, 확인됨).
- 백업 문서의 필드 이름은 바꾸지 않는다(`firestore.rules`가 필드 목록을 검사한다). 버전 값 `'v'`만 2로 올린다.
- 규칙 색 고정: 판 안의 등급 표시(HUD 눈금·클리어 고리)는 금색(봉인 룬 색), 메뉴 화면의 등급 표시(회로 화면의 별·유물 카드의 칸)는 유물 강조색을 쓴다. 글자를 넣지 않는다.
- Dart 검증은 사용자의 Mac에서: `cd ~/src/rune-sealer && flutter analyze && flutter test`. Python·C는 Claude 쪽에서 돌릴 수 있다(리눅스에서는 `solver2`를 저장소 밖에 따로 빌드해 `csolve2.BIN`으로 가리킨다. 저장소의 `solver2`는 Mac 실행 파일이라 덮어쓰지 않는다).

## Review Focus

1. 굴절로 다시 봉인된 룬 — 연쇄 도중 깨졌다가 다시 봉인되면 최종 개수에서 빠져야 한다(Task 4의 재봉인 테스트).
2. 정화로 봉인이 된 저주 — 깨져도 개수에 들어가지 않아야 한다(Task 4의 정화 테스트).
3. 예전 뜻의 완벽 기록 — 기기의 `v2.perfect`와 서버 백업(`v: 1`)의 `perfect`가 새 완벽으로 넘어오면 안 된다(Task 6).
4. 이미 푼 심화 판을 다시 풀다 시도를 다 씀 — 2분 닫혔다가 열리고, 클리어·완벽 기록은 그대로 남아야 한다(Task 6).
5. 완벽을 얻은 판을 더 적은 개수로 다시 깸 — 완벽이 지워지면 안 된다(Task 6). 3단계 힌트를 보고 최대치를 깨면 완벽이 아니어야 한다(Task 4).

---

## 진행 상황 (2026-12-18)

- **코드 작업은 모두 끝났다.** 굽기 도구와 다시 굽기(Task 1·2·3)는 커밋돼 있고, Dart 쪽(Task 4~8)은 작업 폴더에 있으며 아직 커밋하지 않았다.
  - 깨진 봉인 룬 수와 완벽 판정(Task 4): `World.brokenSeals`, `lib/core/v2/grade.dart`의 `isFullClear`.
  - 구운 데이터에 등급 싣기(Task 5): `BakedStage.maxSeals`, 등급 판의 `plan`은 최대치 풀이, `StageRef.gradeMax`, `gradeStages`. `lib/levels/v2/*.dart`를 다시 내보냈다.
  - 저장(Task 6): 완벽은 등급 판에만, 예전 기록 버리기(`v2.gradeVersion` 3), 백업 `v: 2`, `fullIn`·`gradeTotal`, 닫히는 시간 2분.
  - 게임 화면(Task 7): 완벽 판정과 HUD 봉인 눈금.
  - 회로·유물 선택 화면(Task 8): 등급 판의 빈 별·완벽 별, 유물 카드의 6칸.
  - 문서(Task 9): `HANDOFF.md` 16절, `rune_seal-v2-plan.md` 13-2, `CHANGELOG.md`, `DESIGN_LOG.md`, `ROADMAP.md`, `README.md`.
- **확인한 것:** 이 Mac에서 `flutter analyze` 문제 없음, `flutter test` 전체 136개 통과. 캠페인 177판(등급 판 7 × 6 = 42, 요령이 통하는 등급 판 11), 오늘의 봉인 56일 168판. `check_grade.py report` 종료 코드 0, `curve2.py` 문제 없음.
- **남은 것:** 실기기·웹 확인(아래 목록)과 커밋. 커밋은 사용자가 요청할 때 한다.
- 계획을 쓰고 난 뒤에 정한 것(굽기 쪽):
  - `csolve2.py`는 환경변수 `RS_SOLVER`가 있으면 그 솔버를 쓴다(리눅스 검사용). 없으면 예전과 같다.
  - `check_grade.py report`의 관문은 "`maxSeals > minSeals`인 심화 판이 유물마다 정확히 6".
  - 익히기 끝 → 섞기 첫 판의 허용 하락폭은 1.6이다(`curve2.py`, `test/v2/campaign_test.dart`).
  - 닫히는 시간은 2분이고 이미 푼 판도 시도 제한은 그대로다(1절 표, Task 6에 반영됨).
- 계획과 달라진 점(Dart 쪽. 아래 Task 절의 본문은 고치지 않았으니 다르면 이 목록이 맞다):
  1. 게임 컨트롤러의 `_failsHere`(이 판에서 실패한 해방 수)는 완벽 판정에서 빠지자 읽는 곳이 없어져 필드째 지웠다. Task 7은 "다른 쓰임은 그대로"라고 했지만 다른 쓰임이 없었다.
  2. 저장소는 서버 백업뿐 아니라 기기에서 읽은 `v2.perfect`도 등급 판의 키만 받는다(다시 구워 등급 판에서 빠진 판, 예전 빌드가 쓴 기록을 거른다).
  3. 예전 완벽 기록을 버릴 때 "서버에 올릴 것 있음" 표시(`v2.backup.dirty`)를 세우지 않는다. 세우면 새로 설치한 기기가 서버 기록을 받지 않고 빈 기록으로 서버 사본을 덮는다.
  4. HUD 눈금에서 일부만 채워진 상태의 채운 마름모는 불투명도 0.7이다(최대치에 닿으면 1.0, 빈 칸 테두리는 계획대로 0.35).
  5. 유물 카드의 빈 마름모 아래에 어두운 바탕(`0xFF15111F`)을 깔았다. 진행 고리 선이 빈 칸 안으로 비치지 않게 하려는 것이다.
  6. 유물 선택 화면과 회로 화면을 띄우는 스모크 테스트는 원래 없었다. Task 8은 "기존 테스트에 경우를 더한다"고 했지만 새로 만들었다.
  7. `firestore.rules`는 `v`의 값을 검사하지 않아(필드 목록만 본다) 고칠 필요가 없었다.
- 검토에서 나온 사소한 지적 중 고치지 않은 것: `check_grade.py` 자체 검사의 굽기 부분이 시간(20초)에 기대고 있어 느린 기계에서 후보 0개로 실패할 수 있다. 심화 후보 정렬 순서를 확인하는 단언이 없다. `bake2.py`에 `from rs2 import grade_of`가 따로 한 줄 있다.
- 작업별 검토에서 나온 네 가지와 사용자의 결정(12-18, 모두 반영했다):
  1. 3단계 힌트를 본 뒤 판을 나갔다 다시 들어오면 완벽을 얻을 수 있었다(힌트를 봤다는 사실을 판에 들어와 있는 동안만 기억했다). → 판별로 기기에 저장한다. `ProgressStore`의 키 집합 `v2.exactHint`이고 백업에는 넣지 않는다. 3단계 힌트를 볼 때 넣고 `markCleared`에서 뺀다. 그래서 힌트를 본 판은 한 번 풀 때까지 완벽이 아니고, 풀고 나면 다시 완벽을 얻을 수 있다.
  2. 클리어 연출 중에 다시 하기가 불리면 클리어와 완벽이 기록되지 않았다(기록을 연출이 끝난 뒤에 했다). → 기록은 풀린 순간(`GameController._win`)에 한다. 오늘의 봉인도 같다. `_afterWin`은 다음 판·다른 화면으로의 이동과 뒷면 연출 분기만 한다.
  3. 등급 표시 색이 계획 안에서 어긋났다(Global Constraints는 금색만, Task 8은 유물별 색). → 코드는 그대로 두고 Global Constraints를 고쳤다: 판 안은 금색, 메뉴 화면은 유물 강조색.
  4. 회로 화면의 빈 별이 아직 풀지 않은 심화 판에도 그려졌다. → 빈 별은 풀었지만 완벽이 아닌 등급 판에만 그린다. 안 푼 판(열림·잠김)에는 별이 없다. Task 8 Step 5의 "완벽이 아니어도 … 여기에 등급이 있다를 보인다"와 다르다.
- 실기기·웹에서 볼 것(전부 미확인):
  - 등급 판 42개 중 3개는 구운 풀이로 풀 때 연쇄 도중 눈금이 잠깐 최대치를 넘어 "다 참"으로 보였다가(굴절로 다시 봉인되기 전) 돌아온다. 판정에는 영향이 없다. 어색한지.
  - 등급 판에서 눈금이 연쇄에 맞춰 차는지, 굴절 판에서 다시 봉인될 때 눈금이 줄어드는지, 본편 판에는 눈금이 없는지.
  - 최대치가 2개뿐인 등급 판이 II 심화(봉인 3개 중 2개)와 IV 심화(봉인 5개 중 2개)에 하나씩 있다. 눈금이 2칸이라 어색한지.
  - `c6-deep-3`은 예산이 세 줄이고 눈금이 8칸이다. 작은 화면(360×640)에서 눈금과 가장 가까운 룬 사이 여유가 5px 남짓이다.
  - 유물 카드의 6칸은 진행 고리 선 위에 놓인다. 진행이 44~56% 구간을 지날 때 채운 칸이 고리 선에 묻혀 보일 수 있다. 6칸이 유물마다 같은 자리·같은 크기로 보이는지, 잠긴 유물에는 안 보이는지도 함께 본다.
  - 회로 화면에서 풀었지만 완벽이 아닌 등급 판의 빈 별(불투명도 0.3)이 어두운 유물 색에서 보이는지.

---

## 파일 구성

| 파일 | 하는 일 |
|---|---|
| `tools/levelgen2/rs2.py` (수정) | `seal_solutions`, `trick_ok`, `grade_of` 추가 |
| `tools/levelgen2/check_grade.py` (새로) | 위 함수의 자체 검사 + 구운 판 보고(`report`) |
| `tools/levelgen2/bake2.py` (수정) | `MIN_SEALS`, 심화의 등급 조건·우선순위, JSON에 등급 필드 |
| `tools/levelgen2/emit_dart2.py` (수정) | `BakedStage.maxSeals`, 등급 판의 `plan`을 최대치 풀이로 |
| `lib/core/v2/world.dart` (수정) | `World.brokenSeals` |
| `lib/core/v2/grade.dart` (새로) | `isFullClear` (완벽 판정, Flutter 의존 없음) |
| `lib/levels/campaign.dart` (수정) | `StageRef.gradeMax`, `gradeStages` |
| `lib/app/progress_store.dart` (수정) | 완벽 기록의 새 뜻·옛 기록 버리기, `fullIn`·`gradeTotal`, 닫히는 시간 2분, 백업 `v: 2` |
| `lib/game/game_controller.dart`, `game_painter.dart` (수정) | 완벽 판정, HUD 봉인 눈금 |
| `lib/screens/stage_select_screen.dart`, `relic_select_screen.dart`, `relic_painter.dart` (수정) | 등급 판 표시, 유물별 달성 수 |
| `test/v2/grade_test.dart` (새로), `test/v2/campaign_test.dart`, `test/progress_store_test.dart`, `test/backup_sync_test.dart` (수정) | 테스트 |

테스트에 쓰는 기준 판(지금의 `v2-c1-learn-0`, 값은 Python으로 확인함):

```
룬: 0 핵(0.5,0.5) · 1 봉인(0.22,0.326) · 2 봉인(0.78,0.326) · 3 봉인(0.5,0.272) · 4 저주(0.135,0.609) · 5 기원(0.865,0.609)
선: 0:(0,3) 1:(1,3) 2:(2,3) 3:(1,4) 4:(2,5) 5:(0,1) 6:(0,2)   need 2, 끊기 1
풀이: 선 1을 끊으면 봉인 2개, 선 3을 끊으면 봉인 3개. 그 밖의 선은 실패.
```

---

### Task 1: 풀이별 봉인 룬 수 세기 (Python)

**Files:**
- Modify: `tools/levelgen2/rs2.py` (`solution_set` 아래에 추가)
- Create: `tools/levelgen2/check_grade.py`

**Interfaces:**
- Produces:
  - `rs2.seal_solutions(level) -> list[dict]` — 예산 크기(`level.cuts/links/shells`) 준비 조합 × 정화 선택 가운데 풀리는 것마다 `dict(count=int, cuts=[..], links=[..], shells=[..], launches=[[p, j], ..])`. 순서는 `solution_set`과 같다(`launch_options` 바깥, `_preps` 안쪽).
  - `rs2.trick_ok(level, sols) -> bool | None` — 끊기가 없는 판은 `None`. 끊기가 있으면: 풀이마다 "끊은 선에서 가장 가까운 위험까지의 거리 합"을 구해, 그 합이 가장 작은 풀이들이 모두 최대치면 `True`. 위험 = 저주·방패 룬, 붉은 선의 양 끝. 거리 = 처음 선(점선 제외) 그래프의 걸음 수, 끊은 선의 두 끝 중 가까운 쪽.
  - `rs2.grade_of(level) -> dict(maxSeals, minSeals, full, trick)` — `full`은 최대치 풀이 중 `seal_solutions` 순서로 첫 번째(`cuts/links/shells/launches`).

- [ ] **Step 1: 실패하는 검사 작성** — `check_grade.py`

```python
"""등급(봉인 룬 최대치) 검사.  python3 check_grade.py  /  python3 check_grade.py report"""
import glob, json, sys
import rs2
from rs2 import Node, Edge, Level, seal_solutions, grade_of, trick_ok

def base():
    return Level([Node(.5, .5, 'core'), Node(.22, .326), Node(.78, .326), Node(.5, .272), Node(.135, .609, 'curse'), Node(.865, .609, 'source')],
                 [Edge(0, 3), Edge(1, 3), Edge(2, 3), Edge(1, 4), Edge(2, 5), Edge(0, 1), Edge(0, 2)], sources=[5], core=0, need=2, cuts=1)

def selftest():
    lv = base()
    sols = seal_solutions(lv)
    assert [(s['count'], s['cuts']) for s in sols] == [(2, [1]), (3, [3])], sols
    g = grade_of(lv)
    assert (g['maxSeals'], g['minSeals'], g['full']['cuts']) == (3, 2, [3]), g
    assert trick_ok(lv, sols) is True          # 저주에 닿는 선 3을 끊는 풀이가 최대치
    # 재봉인: 깨졌다가 굴절로 다시 봉인된 룬(4)은 세지 않는다
    rs_ = Level([Node(.1, .5, 'source'), Node(.3, .5), Node(.6, .5, 'deflect'), Node(.3, .8, 'core'), Node(.45, .4)],
                [Edge(0, 1), Edge(1, 2), Edge(1, 3), Edge(1, 4), Edge(2, 4)], sources=[0], core=3, need=1)
    assert [s['count'] for s in seal_solutions(rs_)] == [1]
    # 정화: 봉인이 된 저주(2)는 깨져도 세지 않는다
    pu = Level([Node(.1, .5, 'source'), Node(.3, .5), Node(.5, .5, 'curse'), Node(.7, .5, 'core'), Node(.5, .2, 'purifier', path=[2])],
               [Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(4, 2)], sources=[0], core=3, need=1)
    assert [(s['count'], s['launches']) for s in seal_solutions(pu)] == [(1, [[4, 0]])]
    assert trick_ok(pu, seal_solutions(pu)) is None   # 끊기가 없는 판
    print('check_grade: ok')

if __name__ == '__main__':
    report() if sys.argv[1:] == ['report'] else selftest()
```

- [ ] **Step 2: 실패 확인**

Run: `cd tools/levelgen2 && python3 check_grade.py`
Expected: `ImportError: cannot import name 'seal_solutions'`

- [ ] **Step 3: `rs2.py`에 세 함수 구현**

`seal_solutions`는 `play()`가 돌려준 `World`에서 `level.nodes[i].type == SEAL and w.broken[i]`인 수를 센다(`w.solved`일 때만). `grade_of`는 `seal_solutions` 한 번으로 `maxSeals/minSeals/full/trick`을 만든다. 풀이가 없으면 `None`.

- [ ] **Step 4: 통과 확인**

Run: `python3 check_grade.py`
Expected: `check_grade: ok`

- [ ] **Step 5: `report()` 추가** — `out/v2relic{1..7}.json`을 읽어 유물별로 한 줄씩: 심화 판 수, 그중 `maxSeals > minSeals`인 판 수, 판별 `최대/봉인 수`, 요령이 통하는 판 수. `out/v2daily.json`까지 포함해 봉인 룬이 `bake2.MIN_SEALS` 미만인 판의 키를 나열. 유물 하나라도 등급 판이 6이 아니거나 봉인 룬이 모자란 판이 있으면 `sys.exit(1)`. JSON에 `maxSeals`가 없으면(다시 굽기 전) `grade_of`로 직접 계산한다.

Run: `python3 check_grade.py report; echo $?`
Expected(다시 굽기 전): 유물별 표가 나오고 봉인 룬이 모자란 판으로 `v2-c2-learn-5`, `v2-c2-learn-6`, `v2-c4-mix-3` 등이 찍히며 종료 코드 `1`

- [ ] **Step 6: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add tools/levelgen2/rs2.py tools/levelgen2/check_grade.py && git commit -m "levelgen2: count broken seals per solution and report grade stages"
```

---

### Task 2: 굽기 조건 — 봉인 룬 3개 이상, 심화는 등급 판만

**Files:**
- Modify: `tools/levelgen2/bake2.py` (`make_one`, `to_json`), `tools/levelgen2/README.md`

**Interfaces:**
- Consumes: `rs2.grade_of(level)` (Task 1)
- Produces: 구운 JSON 레코드에 `maxSeals`(등급 판이 아니면 0), `minSeals`, `fullSet`(`dict(cuts, links, shells, launches)`), `trick`(`true/false/null`). 상수 `bake2.MIN_SEALS = 3`.

- [ ] **Step 1: 실패하는 검사 작성** — `check_grade.py`의 `selftest()` 끝에 추가

```python
    import bake2
    assert bake2.MIN_SEALS == 3
    r = bake2.make_one((1, 'deep', 0, 0))          # 리눅스에서는 먼저 csolve2.BIN 을 따로 빌드한 solver2 로
    assert r['cands'], '심화 후보가 없다'
    for c in r['cands']:
        assert c['maxSeals'] > c['minSeals'] >= 0, c['maxSeals']
        assert sum(1 for n in c['nodes'] if n[2] == 'seal') >= 3
        lv = bake2.level_of(c)
        assert rs2.ok(lv, c['fullSet']['cuts'], c['fullSet']['links'], c['fullSet']['shells'], [tuple(x) for x in c['fullSet']['launches']])
    d = bake2.make_one((1, 'deep', 0, 'daily-x'))  # 오늘의 봉인 갈래: 등급 조건 없음
    assert all(c['maxSeals'] == 0 for c in d['cands'])
    m = bake2.make_one((2, 'learn', 0, 0))
    assert all(c['maxSeals'] == 0 and sum(1 for n in c['nodes'] if n[2] == 'seal') >= 3 for c in m['cands'])
```

이 검사는 자리당 굽기 시간만큼 걸린다. 돌릴 때 `bake2.TIER['deep']['time'] = 20; bake2.TIER['learn']['time'] = 10`으로 줄여도 된다.

- [ ] **Step 2: 실패 확인**

Run: `python3 check_grade.py`
Expected: `AttributeError: module 'bake2' has no attribute 'MIN_SEALS'`

- [ ] **Step 3: `bake2.py` 수정**

1. `MIN_SEALS = 3`. `make_one`에서 `decorate` 직후 봉인 룬(`type == SEAL`)이 `MIN_SEALS` 미만이면 버린다(`stats['fewSeals']`). 모든 구간·오늘의 봉인에 적용.
2. 등급 조건: `tier == 'deep'`이고 `salt`가 `'daily'`로 시작하지 않을 때만. `strip_rings`까지 끝난 판(= `to_json`에 들어가는 판)에 `grade_of`를 돌려 `maxSeals == minSeals`면 버린다(`stats['flat']`). 통과하면 레코드에 `maxSeals/minSeals/fullSet/trick`을 넣는다. 그 밖의 판은 `maxSeals = 0, minSeals = 0, fullSet = None, trick = None`.
3. 심화 후보 순서: 목표 점수와의 거리 `d`, 가장 가까운 후보의 거리 `d0`에 대해 `key = (d > d0 + 0.6, trick is True, d)`. 다른 구간은 지금처럼 `d`만.
4. `README.md`의 `bake2.py` 항목에 위 세 조건과 `check_grade.py` 사용법을 적는다.

- [ ] **Step 4: 통과 확인**

Run: `python3 check_grade.py`
Expected: `check_grade: ok`

- [ ] **Step 5: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add tools/levelgen2/bake2.py tools/levelgen2/check_grade.py tools/levelgen2/README.md && git commit -m "levelgen2: at least three seals per board; deep slots keep only boards whose seal count varies"
```

---

### Task 3: 전체 다시 굽기와 관문 (Mac에서)

Dart는 이 관문을 통과한 뒤에 손댄다. 수치가 안 나오면 여기서 멈추고 사용자에게 보고한다.

**Files:**
- Modify(생성물): `tools/levelgen2/out/v2relic{1..7}.json`, `out/v2daily.json`

**Interfaces:**
- Produces: 등급 필드가 들어간 JSON(Task 5가 읽는다)

- [ ] **Step 1: 캠페인 굽기**

Run: `cd ~/src/rune-sealer/tools/levelgen2 && gcc -O2 -o solver2 solver2.c -lm && python3 bake2.py 1 2 3 4 5 6 7 2>&1 | tee out/bake_grade.log`
Expected: 유물마다 `relic N: 2x ok, 0 fail` (유물당 2~6분)

- [ ] **Step 2: 관문 확인**

Run: `python3 check_grade.py report; echo $?` 그리고 `python3 curve2.py`
Expected: 일곱 유물 모두 등급 판 6/6, 봉인 룬이 모자란 판 0, 종료 코드 `0`. `curve2.py`는 `문제 없음`.

결과(12-18): 통과. 캠페인 177판(III 섞기 12 → 11), 등급 판 7×6, 요령이 통하는 등급 판 11/42. 익히기 끝 → 섞기 첫 판의 허용 하락폭은 1.5 → 1.6으로 올렸다(IV가 1.59. 봉인 룬이 모자라 빠진 판 자리에 특수 룬이 하나 적은 판이 들어왔다). `curve2.py`와 `test/v2/campaign_test.dart` 두 곳.

통과하지 못했을 때(사용자에게 수치를 보고하고 고른다): ① V·VI 심화가 6에 못 미치면 `TIER['deep']['time']`을 180 → 360으로 올려 그 유물만 다시 굽는다. ② 그래도 모자라면 그 유물의 등급 판 수를 줄이지 말고 멈춘다(유물별 개수가 같아야 한다는 것이 이 계획의 전제다).

- [ ] **Step 3: 오늘의 봉인 다시 굽기** (캠페인이 바뀌면 지문 비교 대상이 바뀐다)

Run: `python3 daily2.py 2>&1 | tee out/daily_grade.log && python3 check_grade.py report; echo $?`
Expected: 56일 168판, 봉인 룬이 모자란 판 0, 종료 코드 `0`

- [ ] **Step 4: 사용자에게 보고** — 유물별 심화 6판의 `최대/봉인 수`, 최대−최소 차이, 요령이 통하는 판 수, 곡선 결과. 확인을 받은 뒤 Task 4로 간다.

- [ ] **Step 5: 커밋** (사용자가 요청할 때. Dart 데이터는 Task 5에서 함께)

```bash
cd ~/src/rune-sealer && git add tools/levelgen2/out/v2relic*.json tools/levelgen2/out/v2daily.json && git commit -m "levelgen2: rebake campaign and daily with grade stages and the three-seal floor"
```

---

### Task 4: 깨진 봉인 룬 수와 완벽 판정 (Dart 코어)

**Files:**
- Modify: `lib/core/v2/world.dart`
- Create: `lib/core/v2/grade.dart`
- Test: `test/v2/grade_test.dart`

**Interfaces:**
- Produces:
  - `int get brokenSeals` (`World`) — `level.nodes[i].type == RuneType.seal && broken[i]`인 룬 수. `typeOf`가 아니라 원래 종류를 본다.
  - `bool isFullClear({required int gradeMax, required int brokenSeals, required bool sawExactHint})` — `gradeMax > 0 && !sawExactHint && brokenSeals >= gradeMax`.

- [ ] **Step 1: 실패하는 테스트 작성** — `test/v2/grade_test.dart`

```dart
// 등급: 깨진 봉인 룬 수와 완벽 판정.
//   flutter test test/v2/grade_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rune_seal/core/v2/grade.dart';
import 'package:rune_seal/core/v2/level.dart';
import 'package:rune_seal/core/v2/world.dart';

World run(Level l, [void Function(World w)? prep]) {
  final w = World(l);
  prep?.call(w);
  w.release();
  w.step(double.infinity);
  return w;
}

const base = Level(
  nodes: [RuneNode(0.5, 0.5, type: RuneType.core), RuneNode(0.22, 0.326), RuneNode(0.78, 0.326), RuneNode(0.5, 0.272), RuneNode(0.135, 0.609, type: RuneType.curse), RuneNode(0.865, 0.609, type: RuneType.source)],
  edges: [Edge(0, 3), Edge(1, 3), Edge(2, 3), Edge(1, 4), Edge(2, 5), Edge(0, 1), Edge(0, 2)],
  sources: [5], core: 0, need: 2, cuts: 1,
);

void main() {
  test('끊는 자리에 따라 깨지는 봉인 룬 수가 다르다', () {
    final a = run(base, (w) => w.cutEdge(1)), b = run(base, (w) => w.cutEdge(3));
    expect([a.solved, a.brokenSeals], [true, 2]);
    expect([b.solved, b.brokenSeals], [true, 3]);
  });

  test('굴절로 다시 봉인된 룬은 세지 않는다', () {
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.3, 0.5), RuneNode(0.6, 0.5, type: RuneType.deflect), RuneNode(0.3, 0.8, type: RuneType.core), RuneNode(0.45, 0.4)],
      edges: [Edge(0, 1), Edge(1, 2), Edge(1, 3), Edge(1, 4), Edge(2, 4)],
      sources: [0], core: 3, need: 1,
    );
    final w = run(l);
    expect([w.solved, w.broken[4], w.brokenSeals], [true, false, 1]);
  });

  test('정화로 봉인이 된 저주는 깨져도 세지 않는다', () {
    const l = Level(
      nodes: [RuneNode(0.1, 0.5, type: RuneType.source), RuneNode(0.3, 0.5), RuneNode(0.5, 0.5, type: RuneType.curse), RuneNode(0.7, 0.5, type: RuneType.core), RuneNode(0.5, 0.2, type: RuneType.purifier, path: [2])],
      edges: [Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(4, 2)],
      sources: [0], core: 3, need: 1,
    );
    final w = run(l, (w) => w.setDrop(4, 0));
    expect([w.solved, w.broken[2], w.brokenSeals], [true, true, 1]);
  });

  test('완벽 판정: 등급 판에서 최대치를 깨고 3단계 힌트를 보지 않았을 때만', () {
    expect(isFullClear(gradeMax: 3, brokenSeals: 3, sawExactHint: false), true);
    expect(isFullClear(gradeMax: 3, brokenSeals: 2, sawExactHint: false), false);
    expect(isFullClear(gradeMax: 3, brokenSeals: 3, sawExactHint: true), false);
    expect(isFullClear(gradeMax: 0, brokenSeals: 5, sawExactHint: false), false, reason: '등급 판이 아니다');
    expect(isFullClear(gradeMax: 3, brokenSeals: 4, sawExactHint: false), true, reason: '구운 값보다 많이 깨도 완벽');
  });
}
```

- [ ] **Step 2: 실패 확인**

Run: `flutter test test/v2/grade_test.dart`
Expected: 컴파일 실패 — `grade.dart`가 없고 `brokenSeals`가 정의되지 않음

- [ ] **Step 3: `World.brokenSeals`와 `lib/core/v2/grade.dart`의 `isFullClear` 구현** (Interfaces의 정의 그대로)

- [ ] **Step 4: 통과 확인**

Run: `flutter test test/v2/grade_test.dart`
Expected: 4개 통과

- [ ] **Step 5: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add lib/core/v2/world.dart lib/core/v2/grade.dart test/v2/grade_test.dart && git commit -m "core: count broken seals and decide a full clear"
```

---

### Task 5: 구운 데이터에 등급 싣기 (emit + 캠페인)

**Files:**
- Modify: `tools/levelgen2/emit_dart2.py`, `lib/levels/campaign.dart`
- Modify(생성물): `lib/levels/v2/campaign_data.dart`, `lib/levels/v2/daily_data.dart`
- Test: `test/v2/campaign_test.dart`

**Interfaces:**
- Consumes: JSON의 `maxSeals`, `fullSet` (Task 2·3), `World.brokenSeals` (Task 4)
- Produces:
  - `BakedStage.maxSeals` (`final int`, 생성자 `this.maxSeals = 0`) — 캠페인 심화 판에만 0보다 큰 값. 오늘의 봉인은 0.
  - 등급 판의 `Level.plan` = 최대치 풀이(`fullSet`). 그 밖의 판은 지금처럼 최소 해.
  - `int get gradeMax` (`StageRef`) — `daily ? 0 : (baked?.maxSeals ?? 0)`
  - `List<int> gradeStages(int chapterId)` (`campaign.dart`) — 그 유물 앞면에서 `gradeMax > 0`인 판의 캠페인 위치들.

- [ ] **Step 1: 실패하는 테스트 작성** — `test/v2/campaign_test.dart`에 추가 (`import 'package:rune_seal/levels/campaign.dart';`가 없으면 넣는다)

```dart
  test('구운 판은 봉인 룬이 3개 이상이다 (캠페인·오늘의 봉인)', () {
    for (final s in [...bakedStages, for (final d in dailyDays) ...d]) {
      expect(s.level.nodes.where((n) => n.isSeal).length, greaterThanOrEqualTo(3), reason: keyOf(s));
    }
  });

  test('등급 판은 유물마다 심화 6판이고, 구운 풀이를 재생하면 정확히 최대치만큼 깨진다', () {
    for (var c = 1; c <= 7; c++) {
      expect(gradeStages(c).length, 6, reason: 'c$c');
    }
    for (final s in bakedStages) {
      expect(s.maxSeals > 0, s.phase == Phase.deep, reason: keyOf(s));
      if (s.maxSeals == 0) continue;
      final w = play(s.level, s.level.plan!);
      expect([w.solved, w.brokenSeals], [true, s.maxSeals], reason: keyOf(s));
      expect(s.maxSeals, lessThanOrEqualTo(s.level.nodes.where((n) => n.isSeal).length), reason: keyOf(s));
    }
    for (final d in dailyDays) {
      for (final s in d) {
        expect(s.maxSeals, 0, reason: '오늘의 봉인에는 등급이 없다');
      }
    }
  });
```

(`play`·`keyOf`는 이 파일에 이미 있는 도우미다. `dailyDays`는 `lib/levels/v2/daily_data.dart`.)

- [ ] **Step 2: 실패 확인**

Run: `flutter test test/v2/campaign_test.dart`
Expected: 컴파일 실패 — `maxSeals`, `gradeStages`가 없음

- [ ] **Step 3: `emit_dart2.py` 수정** — `BakedStage` 머리말에 `maxSeals` 필드·주석("이 판에서 깰 수 있는 봉인 룬의 최대치. 0이면 등급이 없는 판")을 넣고, `baked()`가 `r.get('maxSeals', 0) > 0`이면 `maxSeals: N,` 줄을 내고 `plan`을 `fullSet`으로 만든다. `daily()` 쪽은 값이 0이라 줄이 나오지 않는다.

- [ ] **Step 4: 데이터 다시 내보내기**

Run: `cd tools/levelgen2 && python3 emit_dart2.py ../../lib/levels/v2`
Expected: `campaign_data.dart: 17x판, hand_levels.dart: …판` / `daily_data.dart: 56일 168판`

- [ ] **Step 5: `campaign.dart`에 `StageRef.gradeMax`, `gradeStages` 구현**

- [ ] **Step 6: 통과 확인**

Run: `flutter test test/v2/`
Expected: 전부 통과. "작은 판은 Dart 솔버로도 같은 최소 해"는 룬 9개 이하 판만 보므로(심화는 13개 이상) 등급 판의 `plan` 변경에 걸리지 않는다. 걸리면 그 테스트에서 `s.maxSeals > 0`인 판을 건너뛴다.

- [ ] **Step 7: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add tools/levelgen2/emit_dart2.py lib/levels/campaign.dart lib/levels/v2/campaign_data.dart lib/levels/v2/daily_data.dart test/v2/campaign_test.dart && git commit -m "levels: grade stages carry their seal maximum and the plan that reaches it"
```

---

### Task 6: 저장 — 완벽의 새 뜻, 옛 기록 버리기, 유물별 달성 수, 닫히는 시간 2분

**Files:**
- Modify: `lib/app/progress_store.dart`
- Test: `test/progress_store_test.dart`, `test/backup_sync_test.dart`

**Interfaces:**
- Consumes: `StageRef.gradeMax`, `gradeStages(chapterId)` (Task 5)
- Produces:
  - `markCleared(StageRef s, {required bool perfect})` — `s.gradeMax == 0`이면 `perfect`를 무시한다.
  - `int fullIn(int chapterId)` — 그 유물의 등급 판 중 완벽인 수. `int gradeTotal(int chapterId)` — 등급 판 수. `perfectIn`은 지운다(쓰는 곳 없음).
  - `static const cooldown = Duration(minutes: 2);` (3분에서 줄임). 시도 수(`attemptsMax`)와 이미 푼 판의 시도 제한은 바꾸지 않는다.
  - 저장 키 `v2.gradeVersion`(int). 3 미만이면 `v2.perfect`를 비우고 3으로 쓴다.
  - `exportBackup()['v'] == 2`. `mergeBackup`은 `data['v'] == 2`일 때만 `perfect`를 합치고, 등급 판의 키가 아닌 것은 건너뛴다.

- [ ] **Step 1: 실패하는 테스트 작성** — `test/progress_store_test.dart`

파일 위쪽에 `final d = campaign.firstWhere((s) => s.gradeMax > 0);`를 두고, 기존 "클리어·완벽은 v2 키에 저장되고…" 테스트를 아래로 바꾼다.

```dart
  test('완벽은 등급 판에만 기록되고, 한 번 얻으면 지워지지 않는다', () async {
    final s = await open({});
    s.markCleared(a, perfect: true);
    expect([s.isCleared(a), s.isPerfect(a)], [true, false], reason: '본편에는 완벽이 없다');
    s.markCleared(d, perfect: false);
    expect(s.isPerfect(d), false);
    s.markCleared(d, perfect: true);
    s.markCleared(d, perfect: false);
    expect(s.isPerfect(d), true);
    final p = await SharedPreferences.getInstance();
    expect(p.getStringList('v2.perfect'), [d.key]);
    expect([s.fullIn(d.chapter.id), s.gradeTotal(d.chapter.id)], [1, 6]);
  });

  test('예전 뜻의 완벽 기록은 버린다 (기기·서버)', () async {
    final s = await open({'v2.cleared': [a.key, d.key], 'v2.perfect': [a.key, d.key]});
    expect([s.isCleared(d), s.isPerfect(d), s.isPerfect(a)], [true, false, false]);
    final p = await SharedPreferences.getInstance();
    expect(p.getInt('v2.gradeVersion'), 3);
    expect(p.getStringList('v2.perfect') ?? const [], isEmpty);
    s.mergeBackup({'v': 1, 'cleared': [d.key], 'perfect': [d.key]});
    expect(s.isPerfect(d), false, reason: 'v1 백업의 완벽은 예전 뜻이다');
    s.mergeBackup({'v': 2, 'perfect': [d.key, a.key, 'nope']});
    expect([s.isPerfect(d), s.isPerfect(a)], [true, false]);
    expect(s.exportBackup()['v'], 2);
    final again = await open({'v2.gradeVersion': 3, 'v2.perfect': [d.key]});
    expect(again.isPerfect(d), true, reason: '새 기록은 다시 열어도 남는다');
  });

  test('이미 푼 판도 시도 제한은 같고, 닫히는 시간은 2분이다. 닫혀도 기록은 남는다', () async {
    final s = await open({});
    expect(ProgressStore.cooldown, const Duration(minutes: 2));
    s.markCleared(d, perfect: true);
    expect(s.attemptsLeft(d), 4);
    for (var i = 0; i < 3; i++) {
      expect(s.recordFail(d), false);
    }
    expect(s.recordFail(d), true, reason: '네 번째 실패에 닫힌다');
    expect([s.isLocked(d), s.isCleared(d), s.isPerfect(d)], [true, true, true]);
  });
```

`test/progress_store_test.dart`·`test/backup_sync_test.dart`에서 `perfect: true`로 완벽을 기대하는 나머지 자리(백업 왕복, `server.doc!['perfect']`)는 판을 `d`로 바꾼다.

- [ ] **Step 2: 실패 확인**

Run: `flutter test test/progress_store_test.dart test/backup_sync_test.dart`
Expected: 컴파일 실패 — `fullIn`, `gradeTotal`이 없음

- [ ] **Step 3: `progress_store.dart` 구현** (Interfaces의 정의 그대로). `_perfect`의 주석을 "완벽 해독: 등급 판(심화 해독)에서 깰 수 있는 봉인 룬을 최대로 깬 판"으로 바꾼다. 개발자 지우기(`v2.perfect`를 지우는 곳)는 `v2.gradeVersion`을 건드리지 않는다.

- [ ] **Step 4: 통과 확인**

Run: `flutter test test/progress_store_test.dart test/backup_sync_test.dart`
Expected: 전부 통과

- [ ] **Step 5: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add lib/app/progress_store.dart test/progress_store_test.dart test/backup_sync_test.dart && git commit -m "progress: perfect means the seal maximum on grade stages; drop old perfect records; two-minute cooldown"
```

---

### Task 7: 게임 화면 — 완벽 판정과 봉인 눈금

**Files:**
- Modify: `lib/game/game_controller.dart`, `lib/game/game_painter.dart`
- Test: `test/game_flow_test.dart`

**Interfaces:**
- Consumes: `isFullClear` (Task 4), `StageRef.gradeMax` (Task 5)
- Produces: `GameController.gradeMax`(`int`, `load`에서 `isDaily ? 0 : stage.gradeMax`), `GameController.sealsBroken`(`int get`, `world.brokenSeals`)

- [ ] **Step 1: 실패하는 테스트 작성** — `test/game_flow_test.dart`에, 그 파일의 기존 도우미로 등급 판 하나(`campaign.indexWhere((s) => s.gradeMax > 0)`)를 연 뒤:

```dart
  // 구운 풀이(최대치 풀이)를 그대로 두고 해방 → 연출이 끝날 때까지 진행
  expect(g.gradeMax, greaterThan(0));
  expect(g.sealsBroken, g.gradeMax);
  expect(g.winPerfect, true);
  expect(store.isPerfect(stage), true);
```

같은 판을 실패 한 번 뒤에 풀어도 `winPerfect == true`(실패는 완벽과 무관), 본편 판을 풀면 `winPerfect == false`인 테스트를 하나씩 더한다.

- [ ] **Step 2: 실패 확인**

Run: `flutter test test/game_flow_test.dart`
Expected: 컴파일 실패 — `gradeMax`, `sealsBroken`이 없음

- [ ] **Step 3: `game_controller.dart` 수정**

- `_win()`: `winPerfect = isFullClear(gradeMax: gradeMax, brokenSeals: world.brokenSeals, sawExactHint: !_noExactHint);` (`_failsHere`는 완벽 판정에서 뺀다. 다른 쓰임은 그대로.)
- `load()`: `gradeMax` 설정. 시도 수 계산은 그대로 둔다.
- `winPerfect` 필드 주석을 새 뜻으로.

- [ ] **Step 4: `game_painter.dart`의 `_hud`에 봉인 눈금 추가**

`g.gradeMax > 0`일 때만, 예산 줄들 아래(`y` 다음 줄, 간격 20)에 가운데 정렬로 `g.gradeMax`개의 작은 마름모(한 변 6, 간격 14)를 그린다. `i < g.sealsBroken`이면 금색으로 채우고, 아니면 금색 테두리만(불투명도 0.35). `g.sealsBroken >= g.gradeMax`가 되면 전체를 밝게(불투명도 1.0). 해방 전에는 전부 빈 테두리라 "이만큼 깰 수 있다"가 글 없이 보인다. 판을 푼 뒤의 고리(금빛 + 네 갈래 별 / 은빛)는 `g.winPerfect`를 그대로 쓰므로 고치지 않는다.

- [ ] **Step 5: 통과 확인**

Run: `flutter analyze && flutter test`
Expected: 문제 없음, 전부 통과

- [ ] **Step 6: 실기기·웹 확인(사용자)** — 등급 판에서 눈금이 연쇄에 맞춰 차는지, 굴절 판에서 다시 봉인될 때 눈금이 줄어드는지, 본편 판에는 눈금이 없는지.

- [ ] **Step 7: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add lib/game/game_controller.dart lib/game/game_painter.dart test/game_flow_test.dart && git commit -m "game: full clear on grade stages with a seal tally in the HUD"
```

---

### Task 8: 회로 화면과 유물 선택 화면 — 등급 판 표시와 유물별 달성 수

**Files:**
- Modify: `lib/screens/stage_select_screen.dart`, `lib/screens/relic_select_screen.dart`, `lib/screens/relic_painter.dart`
- Test: `test/screen_smoke_test.dart`

**Interfaces:**
- Consumes: `StageRef.gradeMax` (Task 5), `ProgressStore.fullIn`, `gradeTotal` (Task 6)
- Produces: `RelicPainter`의 새 인자 `final int full, fullTotal;` (기본 0, `fullTotal == 0`이면 그리지 않음)

- [ ] **Step 1: 실패하는 테스트 작성** — `test/screen_smoke_test.dart`

```dart
  test('유물 그림은 달성 수가 바뀌면 다시 그린다', () {
    RelicPainter p(int full) => RelicPainter(accent: const Color(0xFFE6C88C), open: true, opened: true, progress: 0.5, sides: 5, full: full, fullTotal: 6);
    expect(p(1).shouldRepaint(p(0)), true);
    expect(p(1).shouldRepaint(p(1)), false);
  });
```

그리고 기존 유물 선택·회로 화면 스모크 테스트에, 등급 판 하나를 완벽으로 기록한 저장소로 화면을 띄워도 예외가 없는지 한 번 더 돌리는 경우를 더한다. 회로 화면의 접근성 이름은 등급 판일 때 `'심화 해독 N번 판, 완료, 완벽'` 꼴이 그대로 나와야 한다.

- [ ] **Step 2: 실패 확인**

Run: `flutter test test/screen_smoke_test.dart`
Expected: 컴파일 실패 — `RelicPainter`에 `full`, `fullTotal`이 없음

- [ ] **Step 3: `relic_painter.dart`** — 바깥 진행 고리 아래쪽 가운데에 `fullTotal`개의 작은 마름모를 호를 따라 늘어놓고(간격 각 9°, 한 변은 고리 반지름의 0.045), 앞에서부터 `full`개를 `accent`로 채운다. 나머지는 테두리만(불투명도 0.3). `open`이 아니면 그리지 않는다. `dim`을 곱한다. `shouldRepaint`에 두 값 추가.

- [ ] **Step 4: `relic_select_screen.dart`** — 앞면 `RelicPainter`에 `full: store.fullIn(chapter.id), fullTotal: store.gradeTotal(chapter.id)`를 넘긴다. 뒷면 그림에는 넘기지 않는다.

- [ ] **Step 5: `stage_select_screen.dart`** — `_NodePainter`에 `graded`(`s.gradeMax > 0`)를 넘긴다. 등급 판은 완벽이 아니어도 별 자리에 테두리만 있는 네 갈래 별(불투명도 0.3)을 그려 "여기에 등급이 있다"를 보이고, 완벽이면 지금의 별을 그린다. 본편 판에는 별을 그리지 않는다(`isPerfect`가 늘 false다).

- [ ] **Step 6: 통과 확인**

Run: `flutter analyze && flutter test`
Expected: 문제 없음, 전부 통과

- [ ] **Step 7: 실기기·웹 확인(사용자)** — 유물 카드에서 6칸 중 채워진 칸이 유물마다 같은 자리·같은 크기로 보이는지, 잠긴 유물에는 안 보이는지.

- [ ] **Step 8: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add lib/screens/stage_select_screen.dart lib/screens/relic_select_screen.dart lib/screens/relic_painter.dart test/screen_smoke_test.dart && git commit -m "screens: mark grade stages on the circuit and show full clears per relic"
```

---

### Task 9: 문서

**Files:**
- Modify: `docs/HANDOFF.md`, `docs/rune_seal-v2-plan.md`, `docs/CHANGELOG.md`, `docs/DESIGN_LOG.md`, `docs/ROADMAP.md`, `README.md`

- [ ] **Step 1:** `HANDOFF.md`에 16절 "등급: 심화 해독의 완벽 = 봉인 룬 최대치"를 추가한다(완벽의 뜻, 등급 판 = 유물당 심화 6판, 굽기 조건 두 가지, `check_grade.py`, 저장 `gradeVersion` 3과 백업 `v: 2`, 닫히는 시간 2분, 확인한 것과 실기기 미확인 항목). 14-3 근처 "완벽 = 판에 들어와 첫 해방에 풂" 문장에 "16절에서 바뀜"을 붙인다.
- [ ] **Step 2:** `rune_seal-v2-plan.md` 13-2 "승리·실패"의 "남은 봉인 룬은 무관(등급 반영 안 함)"을 "승패와는 무관. 심화 해독에서는 깨진 봉인 룬 수가 등급이 된다(`rune_seal-grade-plan.md`)"로 고친다.
- [ ] **Step 3:** `CHANGELOG.md`에 날짜 항목, `DESIGN_LOG.md`에 이 문서 1절의 결정과 수치(왜 심화 6판인지, 왜 여유를 주지 않는지), `ROADMAP.md`와 `README.md`의 판 수·등급 설명을 맞춘다.
- [ ] **Step 4: 커밋** (사용자가 요청할 때)

```bash
cd ~/src/rune-sealer && git add docs README.md && git commit -m "docs: grade stages — full clear means the seal maximum on deep stages"
```

---

## 계획에 넣지 않은 것

- 뒷면(침식)과 오늘의 봉인의 등급. 뒷면은 V2 판이 아직 없다.
- 완벽 수를 해금·보상에 쓰는 것. 지금은 표시만 한다.
- II 섞기처럼 풀이가 하나뿐인 구간을 바꾸는 생성 방식. 설정을 바꿔도 달라지지 않았다(끊기 필수: 달라지는 판 0/17, 점선 늘리기: 2/445).
