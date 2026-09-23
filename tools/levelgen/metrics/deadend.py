"""틀린 탭 한 번 뒤의 막힘. python3 -m metrics deadend

최소 해를 따라가다 j번째 탭에서 한 번 다른 봉인 룬을 누르면(준비 동작은 풀이대로 이미 두었다고 본다),
남은 탭(최소 + 여유 − 이미 쓴 탭) 안에서 아직 풀 수 있는가를 센다.
- fail: 그 탭으로 바로 실패(저주·붉은 선에 힘이 닿음)
- ok:   남은 탭으로 풀 수 있다(탭 순서를 전부 해 봄)
- dead: 실패는 아니지만 남은 탭으로는 풀 수 없다 → 지금 게임은 탭을 다 쓸 때까지 계속된다
solver_dead = 솔버(rs.solve·Dart solveFrom 과 같은 '번호가 줄지 않는 탭 순서'만 보는 탐색)는 막혔다고 하지만 실제로는 ok 인 경우.
"""
import collections, sys
from multiprocessing import Pool

from . import lib

SLACK = {'learn': 1, 'mix': 2, 'deep': 2}
FILES = [f'relic{i}' for i in range(1, 7)] + ['erode7'] + [f'erode{i}' for i in range(1, 7)]
ROMAN = {1: 'I', 2: 'II', 3: 'III', 4: 'IV', 5: 'V', 6: 'VI', 7: 'VII'}


def key(w):
    return (tuple(w.hp), tuple(w.broken), tuple(w.sh), tuple(w.shell), tuple(w.purified))


def tap(w, i):
    c = lib.clone(w)
    c.now = 0.0
    c.tap(i)
    c.run()
    return c


def can_solve(w, r, memo, ordered=True, start=0):
    """w에서 r번 이하 탭으로 풀 수 있는가. ordered=False 면 솔버처럼 번호가 줄지 않는 순서만 본다."""
    if w.solved:
        return True
    if r <= 0:
        return False
    k = (key(w), r, start if not ordered else -1)
    if k in memo:
        return memo[k]
    ok = False
    for i in range(start if not ordered else 0, len(w.level.nodes)):
        if not w.is_seal_at(i) or w.broken[i]:
            continue
        c = tap(w, i)
        if c.failed:
            continue
        if can_solve(c, r - 1, memo, ordered, i):
            ok = True
            break
    memo[k] = ok
    return ok


def level_stats(args):
    name, idx = args
    r = lib.load(name)[idx]
    lv = lib.to_level(r)
    prep, plan = lib.plan_of(r)
    K = r['taps']
    out = collections.Counter()
    waste = []
    w = lib.prepared(lv, prep, 'all')
    memo_o, memo_s = {}, {}
    for j, t in enumerate(plan):
        for x in range(len(lv.nodes)):
            if x == t or not w.is_seal_at(x) or w.broken[x]:
                continue
            c = tap(w, x)
            if c.failed:
                out['fail'] += 1
                continue
            for slack in (0, SLACK[r['tier']]):
                rem = K + slack - (j + 1)
                ok = can_solve(c, rem, memo_o)
                tag = f's{slack}'
                out[f'{tag}_ok' if ok else f'{tag}_dead'] += 1
                if slack and not ok:
                    waste.append(rem)
                if slack and ok and not can_solve(c, rem, memo_s, ordered=False):
                    out['solver_dead'] += 1
        w = tap(w, t)
    return name, idx, r['relic'], r['tier'], out, waste


def cmd_deadend(argv):
    jobs = [(f, i) for f in FILES for i in range(len(lib.load(f)))]
    with Pool() as p:
        res = p.map(level_stats, jobs, chunksize=2)
    groups = collections.defaultdict(lambda: [collections.Counter(), 0, 0, 0, []])
    for name, idx, relic, tier, c, waste in res:
        face = '뒷면' if name.startswith('erode') and name != 'erode7' else '앞면'
        for g in ((f'{ROMAN[relic]} {face}', tier), (f'{face} 전체', tier), ('전체', '')):
            G = groups[g]
            G[0].update(c)
            G[1] += 1
            G[2] += c[f's{SLACK[tier]}_dead'] > 0
            G[3] += c['solver_dead'] > 0
            G[4] += waste
    print('| 유물 | 구간 | 판 | 틀린 탭 | 바로 실패 | 막힘 (여유 0) | 막힘 (여유 적용) | 막힘이 있는 판 | 막힌 뒤 남는 탭(평균) | 솔버 오판 |')
    print('|---|---|---|---|---|---|---|---|---|---|')
    order = [f'{ROMAN[i]} 앞면' for i in range(1, 8)] + [f'{ROMAN[i]} 뒷면' for i in range(1, 7)] + ['앞면 전체', '뒷면 전체', '전체']
    for label in order:
        for tier in ('learn', 'mix', 'deep', ''):
            if (label, tier) not in groups:
                continue
            c, n, lv_dead, lv_sd, waste = groups[(label, tier)]
            s = SLACK.get(tier)
            wrong = c['fail'] + c['s0_ok'] + c['s0_dead']
            slack_dead = sum(c[k] for k in c if k.endswith('_dead') and k not in ('s0_dead', 'solver_dead'))
            pct = lambda v: f'{v / wrong:.0%}' if wrong else '-'  # noqa: E731
            print(f"| {label} | {tier or '전체'}{f' (+{s})' if s else ''} | {n} | {wrong} | {pct(c['fail'])} | {pct(c['s0_dead'])} | {pct(slack_dead)} | "
                  f"{lv_dead}/{n} | {sum(waste) / len(waste):.1f} | {c['solver_dead']}건 ({lv_sd}판) |" if waste else
                  f"| {label} | {tier or '전체'}{f' (+{s})' if s else ''} | {n} | {wrong} | {pct(c['fail'])} | {pct(c['s0_dead'])} | {pct(slack_dead)} | "
                  f"{lv_dead}/{n} | - | {c['solver_dead']}건 ({lv_sd}판) |")
