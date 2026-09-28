"""1단계 관문 보고: python3 check1.py [-v]

손 판마다 최소 해(예산), 풀이 밀도 v2, 무준비 해방 / 최단경로 / 저주 격리 해법이 통하는지, 선 교차를 본다.
-v 를 주면 최소 해를 재생한 연쇄 기록도 찍는다.
"""
import math, random, sys
from itertools import combinations
from rs2 import (World, Node, Edge, Level, SEAL, CONDUIT, CORE, SOURCE, CURSE, solve, density, play, ok,
                 noprep_ok, shortest_ok, isolate_ok, isolate_budget_ok, cut_candidates)
from hand2 import HAND


def seg_cross(p, q, r, s):
    d = (q[0] - p[0]) * (s[1] - r[1]) - (q[1] - p[1]) * (s[0] - r[0])
    if abs(d) < 1e-9: return False
    t = ((r[0] - p[0]) * (s[1] - r[1]) - (r[1] - p[1]) * (s[0] - r[0])) / d
    u = ((r[0] - p[0]) * (q[1] - p[1]) - (r[1] - p[1]) * (q[0] - p[0])) / d
    return 0 < t < 1 and 0 < u < 1


def crossings(lv):
    pts = [(o.x, o.y) for o in lv.nodes]
    segs = [(e.a, e.b, f'{lv.names[e.a]}-{lv.names[e.b]}') for e in lv.edges] + [(a, b, f'{lv.names[a]}:{lv.names[b]}') for a, b in lv.slots]
    out = []
    for (a, b, n1), (c, d, n2) in combinations(segs, 2):
        if len({a, b, c, d}) == 4 and seg_cross(pts[a], pts[b], pts[c], pts[d]): out.append(f'{n1}×{n2}')
    return out


def trace(lv, r):
    """최소 해를 재생하며 도착 순서를 기록한다."""
    w = World(lv)
    for p, j in r['launches']: w.purify_at(p, j)
    for k in r['cuts']: w.cut_edge(k)
    for j in r['links']: w.link(j)
    for i in r['shells']: w.add_shell(i)
    w.release()
    log = []
    orig = w._hit
    def hit(i, violet, via):
        e = w.E[via]
        log.append(f'{lv.names[e.other(i)]}→{lv.names[i]}@{w.now:.2f}')
        orig(i, violet, via)
    w._hit = hit
    w.run()
    return ' '.join(log) + f'  | 핵 {w.got}/{lv.need} {"성공" if w.solved else "실패"}'


def ename(lv, k):
    E = lv.all_edges
    e = E[k]
    return f'{lv.names[e.a]}{">" if e.directed else "-"}{lv.names[e.b]}'


def report(verbose=False):
    print(f'{"판":8} {"룬":>2} {"선":>2} {"자리":>2} need  최소 해(끊기/잇기)            밀도          무준비 최단 격리 격리(예산)')
    rows = []
    for lv in HAND:
        r = solve(lv)
        if r is None:
            print(f'{lv.name:8} 해 없음'); continue
        lv.cuts, lv.links, lv.shells = len(r['cuts']), len(r['links']), len(r['shells'])
        g, t = density(lv, lv.cuts, lv.links, lv.shells)
        d = g / t
        sol = ', '.join([f'✂{ename(lv, k)}' for k in r['cuts']] + [f'⋯{lv.names[lv.slots[j][0]]}:{lv.names[lv.slots[j][1]]}' for j in r['links']]) or '(해방만)'
        flags = [noprep_ok(lv), shortest_ok(lv), isolate_ok(lv), isolate_budget_ok(lv)]
        mark = lambda b: ' O ' if b else ' . '
        print(f'{lv.name:8} {len(lv.nodes):2} {len(lv.edges):2} {len(lv.slots):2}  {lv.need}   c{lv.cuts} l{lv.links} {sol:22} {g:3}/{t:<4} {d:5.3f}  '
              + '  '.join(mark(f) for f in flags) + ('   (도입)' if lv.intro else ''))
        cr = crossings(lv)
        if cr: print('         선 교차:', ', '.join(cr))
        if verbose: print('         ', trace(lv, r))
        rows.append((lv, d, flags))
    return rows


def monotone_check(trials=3000, seed=1):
    """저주·방패·굴절·붉은 선이 없으면 끊기는 핵에 닿는 힘을 늘릴 수 없다(단조성)를 무작위 판으로 확인한다.
    반환: (검사한 판 수, 끊어서 핵이 더 받은 판 수)."""
    rng = random.Random(seed)
    bad = n_checked = 0
    for _ in range(trials):
        N = rng.randint(5, 9)
        nodes = [Node(rng.random(), rng.random(), SEAL, 2 if rng.random() < .25 else 1) for _ in range(N)]
        nodes[0].type = SOURCE
        nodes[1].type = CORE
        for o in nodes[2:]:
            if rng.random() < .3: o.type = CONDUIT; o.hp = 1
        edges = []
        for a, b in combinations(range(N), 2):
            if rng.random() < .35:
                if rng.random() < .5: a, b = b, a
                edges.append(Edge(a, b, directed=rng.random() < .3))
        lv = Level(nodes, edges, (), [0], 1, need=99)
        base = play(lv).got
        cc = cut_candidates(lv)
        n_checked += 1
        for c in (1, 2):
            if any(play(lv, cs).got > base for cs in combinations(cc, c)): bad += 1; break
    return n_checked, bad


if __name__ == '__main__':
    rows = report('-v' in sys.argv)
    gate = [r for r in rows if not r[0].intro]
    print()
    print(f'관문 대상(도입 제외) {len(gate)}판: 무준비로 풀리는 판 {sum(r[2][0] for r in gate)}, 최단경로로 풀리는 판 {sum(r[2][1] for r in gate)}')
    print(f'밀도 < 0.34: {sum(r[1] < .34 for r in gate)}판, < 0.16: {sum(r[1] < .16 for r in gate)}판')
    n, bad = monotone_check()
    print(f'단조성(저주 없는 무작위 판 {n}개): 끊어서 핵이 더 받은 판 {bad}개')
