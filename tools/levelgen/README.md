# tools/levelgen — 캠페인 판 굽기

캠페인의 도입(튜토리얼) 외 판은 앱에서 생성하지 않고 여기서 미리 구워 `lib/levels/campaign_data.dart` 로 넣는다.

```bash
cd tools/levelgen
gcc -O2 -o solver solver.c -lm      # -ffast-math 금지 (동시 도착 순서가 부동소수 비교에 달려 있다)
python3 bake.py                     # 전 유물 (2코어에서 5~6분). python3 bake.py 2 처럼 유물 하나만도 가능 → out/relic{n}.json
python3 show.py 1 2 3 4 5 6         # out/relic{n}.png 로 문양 미리 보기 (Pillow 필요)
python3 emit_dart.py ../../lib/levels/campaign_data.dart
cd ../.. && flutter test            # 구운 풀이를 Dart 엔진으로 재생 검증
```

- `patterns.py` 대칭군(mirror / dihedral n / cyclic n)으로 점·선을 궤도 단위로 만들어 문양을 짓는다. 고리·흐르는 선도 궤도 단위, 특수 룬만 대칭을 깬다. 좌표는 소수 3자리.
- `solver.c` Dart 솔버와 같은 규칙·같은 탐색 순서의 C 포트. 최소 해와 풀이 밀도(성공하는 조합의 비율)를 낸다. `rs.py` 의 Python 솔버와 46판 비교해 일치 확인.
- `bake.py` 유물별 규칙(RELIC)·구간별 틀(TIER). 조건(탭·이동 수 범위, 밀도 상한)을 만족하는 후보를 자리마다 최대 8개 모아 목표 점수에 가장 가까운 것을 고르고, 구간 안에서 점수순으로 정렬한다. 모든 판은 `rs.py` 의 World 로 풀이를 재생해 확인한다.
- `rs.py` 규칙 엔진·솔버의 Python 포트 (`lib/core` 와 1:1). 엔진 규칙을 바꾸면 `rs.py`, `solver.c`, Dart 셋을 같이 바꾼다.
- 난이도 점수 = 탭+끊기+보호막 + 0.8×(−log2 밀도) + 0.12×룬 수 + 0.5×특수 룬 수.
- 설계 메모: 저주 룬은 규칙상 "닿는 선을 전부 끊는다" 외의 해법이 없어 그 자체로는 생각할 거리가 없다. 그래서 유물 II 이후의 판도 항상 봉인 고리를 섞어 "어디를 누를지"가 퍼즐이 되게 했다.
