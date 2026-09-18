"""침식 뒷면 굽기: python3 erode.py [유물번호...] → out/erode{n}.json
앞면(out/relic{n}.json)의 문양에 붉은 선(대칭 궤도 단위)과 정화 룬(경로 포함)을 얹고 다시 푼다.
앞면 풀이가 그대로는 통하지 않고, 새 풀이가 정화 룬을 써야 하는 판만 채택한다.
"""
import json, math, random, re, sys, time
from multiprocessing import Pool
from rs import Node, Edge, Level, World, SEAL, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER
from csolve import csolve
from bake import score, replay_ok
from emit_dart import orbits

def to_level(r):
    return Level([Node(x, y, t, hp) for x, y, t, hp in r['nodes']], [Edge(a, b, bool(d)) for a, b, d in r['edges']])

def front_plan_ok(lv, r):
    """앞면 풀이를 침식된 판에 그대로 재생하면 풀리는가 (풀리면 침식이 의미 없다)."""
    return replay_ok(lv, dict(cutSet=r['cutSet'], shellSet=r['shellSet'], tapOrder=r['tapOrder'], launches=[]))

def erode_one(args):
    r, salt = args
    rng = random.Random(f"erode-{r['relic']}-{r['tier']}-{r['slot']}-{salt}")
    base = to_level(r)
    N = len(base.nodes); E = len(base.edges)
    norb, eorb = orbits(r)
    adj = [[] for _ in range(N)]
    for k, e in enumerate(base.edges): adj[e.a].append((e.b, k)); adj[e.b].append((e.a, k))
    cands = []
    t0 = time.time()
    tier = r['tier']
    max_taps = r['taps'] + (2 if tier == 'deep' else 1)
    for attempt in range(600):
        if time.time() - t0 > 120: break
        lv = to_level(r)
        # 1) 붉은 선: 선 궤도 1~2개 (특수 룬에 닿지 않는 선 위주)
        eorbs = sorted(set(eorb))
        rng.shuffle(eorbs)
        n_orb = 1 if tier == 'learn' or rng.random() < 0.5 else 2
        chosen = set()
        for g in eorbs:
            ks = [k for k in range(E) if eorb[k] == g]
            if any(not lv.nodes[lv.edges[k].a].is_seal or not lv.nodes[lv.edges[k].b].is_seal for k in ks): continue
            if len(ks) > 6: continue
            chosen.add(g)
            if len(chosen) >= n_orb: break
        if not chosen: continue
        cursed_edges = [k for k in range(E) if eorb[k] in chosen]
        for k in cursed_edges: lv.edges[k].cursed = True
        # 2) 정화 룬: 봉인 룬 하나를 바꾸고, 선을 따라 2~4칸 걷는 경로. 경로가 붉은 선 끝 룬을 지나야 한다
        red_nodes = {lv.edges[k].a for k in cursed_edges} | {lv.edges[k].b for k in cursed_edges}
        seal_ids = [i for i in range(N) if lv.nodes[i].is_seal and len(adj[i]) >= 1]
        rng.shuffle(seal_ids)
        placed = False
        for p in seal_ids[:6]:
            for _ in range(8):
                path, cur, visited = [], p, {p}
                L = rng.randint(2, 4)
                while len(path) < L:
                    nxt = [(b, k) for b, k in adj[cur] if b not in visited and not lv.nodes[b].is_inert]
                    if not nxt: break
                    b, _ = nxt[rng.randrange(len(nxt))]
                    path.append(b); visited.add(b); cur = b
                if len(path) >= 2 and any(v in red_nodes for v in path):
                    lv.nodes[p].type = PURIFIER; lv.nodes[p].path = path; lv.nodes[p].hp = 1
                    placed = True; break
            if placed: break
        if not placed: continue
        if sum(o.is_seal for o in lv.nodes) < 4: continue
        if front_plan_ok(lv, r): continue
        res = csolve(lv, max_taps, 3, 2 if r['shells'] else 0, timeout=25)
        if not res or not res['launches']: continue
        if res['taps'] > max_taps: continue
        sc, dens = score(lv, res)
        if dens > 0.25: continue
        if not replay_ok(lv, res): print('REPLAY MISMATCH', r['relic'], tier, r['slot'], flush=True); continue
        cands.append(dict(relic=r['relic'], tier=tier, slot=r['slot'], group=r['group'], source=r.get('slot'), score=sc, dens=dens, attempt=attempt,
                          nodes=[[o.x, o.y, o.type, o.hp, list(o.path)] for o in lv.nodes],
                          edges=[[e.a, e.b, int(e.directed), int(e.cursed)] for e in lv.edges],
                          taps=res['taps'], cuts=res['cuts'], shells=res['shells'], cutSet=res['cutSet'], tapOrder=res['tapOrder'],
                          shellSet=res['shellSet'], launches=res['launches']))
        if len(cands) >= 4: break
    if not cands: return dict(relic=r['relic'], tier=tier, slot=r['slot'], fail=True)
    target = r['score'] + 1.5
    return min(cands, key=lambda c: abs(c['score'] - target))

if __name__ == '__main__':
    relics = [int(a) for a in sys.argv[1:]] or [1, 2, 3, 4, 5, 6]
    for relic in relics:
        front = json.load(open(f'out/relic{relic}.json'))
        t0 = time.time()
        with Pool(2) as p: res = p.map(erode_one, [(r, 0) for r in front], chunksize=1)
        fails = [x for x in res if x.get('fail')]
        ok = [x for x in res if not x.get('fail')]
        out = []
        for t in ('learn', 'mix', 'deep'):
            out += sorted([x for x in ok if x['tier'] == t], key=lambda x: x['score'])
        json.dump(out, open(f'out/erode{relic}.json', 'w'))
        print(f'erode {relic}: {len(out)} ok, {len(fails)} fail, {time.time()-t0:.0f}s', flush=True)
        for x in out: print(f"  {x['tier']:5} N={len(x['nodes']):2} t={x['taps']} c={x['cuts']} s={x['shells']} L={x['launches']} dens={x['dens']:.3f} score={x['score']:.2f}", flush=True)
        for f in fails: print('  FAIL', f['tier'], f['slot'], flush=True)
