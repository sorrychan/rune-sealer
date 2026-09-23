"""cd tools/levelgen && python3 -m metrics <명령>   (정의는 metrics/README.md)

  taps    [판 파일 ...]   구운 풀이(최단)와 욕심 풀이(G1)의 탭 분류 표. 기본 = relic1~7, erode1~7
  compare [--need 1,2,deg] [--per 8] [--back 2] [--budget N] [--jobs N]
          표본 판을 지금 규칙(A)과 핵 규칙(C)으로 풀어 비교. 판별 결과 → metrics/out/compare.json
  report  [compare.json]  compare 결과를 유물별 표로 (A / B=II만 핵 / C=모두 핵)
  yield   [유물 ...]      깊이·외톨이 필터 수율 조사 (bake 와 같은 생성, 후보 전부 기록) → metrics/out/yield.json. --summary 로 표만
  deadend                 최소 해에서 탭 한 번을 틀렸을 때 남은 여유 안에서 막히는 비율 (유물·구간별)
"""
import collections, sys

from . import lib

DEFAULT_FILES = [f'relic{i}' for i in range(1, 8)] + [f'erode{i}' for i in range(1, 8)]


def pct(c, k, tot):
    return f'{c[k] / tot:4.0%}' if tot else '   -'


def cmd_taps(files):
    for name in files or DEFAULT_FILES:
        d = lib.load(name)
        plan_c, greedy_c = collections.Counter(), collections.Counter()
        plan_lone = greedy_lone = within = 0
        for r in d:
            prep, taps = lib.plan_of(r)
            lv = lib.to_level(r)
            o, w = lib.replay_classes(lv, prep, taps, 'all')
            assert w.solved, (name, r['tier'], r['slot'])
            plan_c.update(o)
            plan_lone += any(x in ('lone', 'lone_ring', 'cutoff') for x in o)
            g, ok, _ = lib.greedy_taps(lv, prep, 'all')
            greedy_c.update(g)
            greedy_lone += any(x in ('lone', 'lone_ring') for x in g)
            within += ok and len(g) <= r['taps']
        pt, gt = sum(plan_c.values()), sum(greedy_c.values())
        print(f"{name:8} [최단] 탭{pt:4} 연쇄 {pct(plan_c, 'chain', pt)} 나사 {pct(plan_c, 'screw', pt)} 잘려서 {pct(plan_c, 'cutoff', pt)} "
              f"고리남은외톨이 {pct(plan_c, 'lone_ring', pt)} 안맞은외톨이 {pct(plan_c, 'lone', pt)} 헛탭 {pct(plan_c, 'dud', pt)} 외톨이판 {plan_lone:2}/{len(d)}"
              f" | [G1] 탭{gt:4} 연쇄 {pct(greedy_c, 'chain', gt)} 나사 {pct(greedy_c, 'screw', gt)} "
              f"외톨이 {(greedy_c['lone'] + greedy_c['lone_ring']) / gt:4.0%} 헛탭 {pct(greedy_c, 'dud', gt)} 외톨이판 {greedy_lone:2}/{len(d)} 탭수안 {within:2}/{len(d)}")


if __name__ == '__main__':
    if len(sys.argv) < 2 or sys.argv[1] not in ('taps', 'compare', 'report', 'deadend', 'yield'):
        print(__doc__)
        sys.exit(1)
    if sys.argv[1] == 'taps':
        cmd_taps(sys.argv[2:])
    elif sys.argv[1] == 'compare':
        from .compare import cmd_compare
        cmd_compare(sys.argv[2:])
    elif sys.argv[1] == 'yield':
        from .yieldscan import cmd_yield
        cmd_yield(sys.argv[2:])
    elif sys.argv[1] == 'deadend':
        from .deadend import cmd_deadend
        cmd_deadend(sys.argv[2:])
    else:
        from .report import cmd_report
        cmd_report(sys.argv[2:])
