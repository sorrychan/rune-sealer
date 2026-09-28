"""C 솔버(solver2)와 Python 솔버(rs2)의 결과 비교 — 규칙을 바꾼 뒤 반드시 돌릴 것.
python3 cmp2.py [무작위 판 수] [baked.json…]
손 판 + 무작위 판(모든 룬 종류) + 구운 판에서 최소 해와 풀이 밀도가 같은지 본다.
"""
import json, random, sys
from itertools import combinations
from rs2 import Node, Edge, Level, SEAL, SOURCE, CORE, CONDUIT, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER, solve, density
from csolve2 import csolve
from hand2 import HAND


def random_level(rng):
    N = rng.randint(6, 10)
    nodes = [Node(round(rng.uniform(.1, .9), 3), round(rng.uniform(.1, .9), 3), SEAL, 2 if rng.random() < .2 else 1) for _ in range(N)]
    nodes[0].type, nodes[1].type = SOURCE, CORE
    nodes[0].hp = nodes[1].hp = 1
    for o in nodes[2:]:
        v = rng.random()
        if v < .12: o.type, o.hp = CONDUIT, 1
        elif v < .24: o.type, o.hp = CURSE, 1
        elif v < .29: o.type, o.hp = SHIELD, 1
        elif v < .34: o.type, o.hp = DEFLECT, 1
    edges, slots = [], []
    for a, b in combinations(range(N), 2):
        v = rng.random()
        if v < .32:
            if rng.random() < .5: a, b = b, a
            edges.append(Edge(a, b, directed=rng.random() < .2, cursed=rng.random() < .06))
        elif v < .4: slots.append((a, b))
    slots = slots[:4]
    shells = 0
    if rng.random() < .25:
        w = rng.randrange(2, N)
        nodes[w].type, nodes[w].hp = WARDEN, 1
        shells = 1
    if rng.random() < .25:
        p = rng.randrange(2, N)
        nodes[p].type, nodes[p].hp = PURIFIER, 1
        nbr = [e.other(p) for e in edges if e.touches(p)]
        if nbr:
            path = [rng.choice(nbr)]
            nb2 = [e.other(path[0]) for e in edges if e.touches(path[0]) and e.other(path[0]) != p]
            if nb2: path.append(rng.choice(nb2))
            nodes[p].path = path
    need = rng.randint(1, 3)
    return Level(nodes, edges, slots, [0], 1, need), shells


def same(lv, max_cuts, max_links, max_shells):
    rp = solve(lv, max_cuts, max_links, max_shells)
    rc = csolve(lv, max_cuts, max_links, max_shells)
    if rp is None or rc is None:
        return (rp is None) == (rc is None), rp is not None
    key = lambda r: (r['cuts'], r['links'], r['shells'], r['launches'])
    if key(rp) != key(rc): return False, True
    g, t = density(lv, len(rp['cuts']), len(rp['links']), len(rp['shells']))
    return (g, t) == (rc['good'], rc['total']), True


if __name__ == '__main__':
    n_rand = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    bad = solved = cnt = 0
    for lv in HAND:
        s, has = same(lv, 4, 2, 0)
        cnt += 1; solved += has; bad += not s
        if not s: print('DIFF hand', lv.name)
    rng = random.Random(7)
    for i in range(n_rand):
        lv, shells = random_level(rng)
        s, has = same(lv, 3, 2, shells)
        cnt += 1; solved += has; bad += not s
        if not s: print('DIFF random', i)
    for path in sys.argv[2:]:
        from bake2 import level_of
        for r in json.load(open(path)):
            lv = level_of(r)
            s, has = same(lv, r['capCuts'], r['capLinks'], r['capShells'])
            cnt += 1; solved += has; bad += not s
            if not s: print('DIFF baked', path, r['key'])
    print(f'{cnt}판 비교 (해가 있는 판 {solved}), 불일치 {bad}')
