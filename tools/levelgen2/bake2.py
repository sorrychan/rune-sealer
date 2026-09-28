"""V2 판 굽기: python3 bake2.py [유물번호...] → out/v2relic{n}.json (앞면: 익히기 8 + 섞기 12 + 심화 6)

문양(대칭군 궤도) → 핵 = 중심, 기원 = 대칭 밖 1개, 점선 자리 = 선 궤도 단위 → 규칙 입히기 → need마다 C 솔버로 최소 해·밀도.
조건: 무준비·최단경로로 안 풀림, need ≥ 2, 이동 수 범위, 밀도 상한, 개념 관련성(그 유물의 규칙을 무시하면 틀린다),
익히기 후반부터는 예산 안의 단순 전략(저주 격리·여러 경로)으로 안 풀림. 자리마다 후보를 모아 유물 안에서 겹치지 않게 고른다.
난이도 점수 = 준비 동작 수 + 0.8×(−log2 밀도) + 0.12×룬 수 + 0.5×특수 룬 수.

유물 개념 순서 (v2-plan 13-3 개정):
  I   아우렌의 태양판  해방·핵·저주·끊기 → 고리 관문
  II  모르카의 가면    잇기 (통로는 여기서부터 모양으로만 섞인다)
  III 네리스의 성배    흐르는 선
  IV  브론트의 방패    방패 저주
  V   아스텔의 천구    굴절
  VI  세라의 고치      수호 룬·껍데기
  VII 루미아의 등불    정화 룬·붉은 선
"""
import json, math, os, random, sys, time
from multiprocessing import Pool
from rs2 import (Node, Edge, Level, SEAL, SOURCE, CORE, CONDUIT, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER,
                 noprep_ok, shortest_ok, paths_ok, isolate_ok, isolate_budget_ok, ok, timing_margin, _preps, launch_options)
from patterns2 import build
from csolve2 import csolve

COUNTS = dict(learn=8, mix=12, deep=6)
GROUPS_SMALL = [('mirror', 1), ('dihedral', 2), ('dihedral', 3), ('cyclic', 3), ('dihedral', 4), ('cyclic', 4)]
GROUPS_MID = [('mirror', 1), ('dihedral', 2), ('dihedral', 3), ('cyclic', 3), ('dihedral', 4), ('cyclic', 4), ('dihedral', 5), ('cyclic', 5)]
GROUPS_BIG = [('mirror', 1), ('dihedral', 3), ('dihedral', 4), ('cyclic', 4), ('dihedral', 5), ('cyclic', 5), ('dihedral', 6), ('cyclic', 6)]

# 구간 틀. target = 구간 첫 자리 → 끝 자리의 목표 점수(유물 오프셋 전).
TIER = {
    'learn': dict(n=(7, 10), moves=(1, 3), dens=0.34, target=(2.8, 5.2), groups=GROUPS_SMALL, capCuts=3, capLinks=2, capShells=1, time=60),
    'mix': dict(n=(9, 13), moves=(2, 5), dens=0.16, target=(5.2, 8.2), groups=GROUPS_MID, capCuts=4, capLinks=3, capShells=2, time=90),
    'deep': dict(n=(13, 17), moves=(3, 6), dens=0.08, target=(8.5, 11.0), groups=GROUPS_BIG, capCuts=5, capLinks=3, capShells=2, time=180, dmin=.18, rmax=.41),
}
# 유물마다 뒤로 갈수록 조금씩 어렵게 (새 유물의 익히기 첫 판은 앞 유물 섞기 끝보다 쉽다)
OFFSET = {1: -0.8, 2: -0.4, 3: 0.0, 4: 0.2, 5: 0.4, 6: 0.5, 7: 0.7}

# 유물·구간별 규칙. late = 익히기 마지막 2판·섞기 뒤 절반에 덧씌우는 값.
# curses/shields/deflects/wardens: 개수 범위. slots: 점선 자리로 돌릴 선 궤도 수. hp2: 고리 확률(점 궤도). conduit: 통로 확률(점 궤도, 모양만).
# dir: 흐르는 선 확률(선 궤도). purifier: 정화 룬 수, red: 붉은 선 궤도 수. rel: 반드시 관련 있어야 하는 개념. min*: 최소 해에 꼭 들어갈 동작.
C = dict
RELIC = {
    1: C(learn=C(curses=(1, 1), minCuts=1, late=C(curses=(1, 2))),
         mix=C(curses=(1, 2), hp2=.35, minCuts=1, late=C(rel=['ring'])),
         deep=C(curses=(2, 3), hp2=.35, minCuts=2, rel=['ring'])),
    2: C(learn=C(slots=(1, 1), minLinks=1, curses=(0, 1), conduit=.25, late=C(curses=(1, 1))),
         mix=C(slots=(1, 2), minLinks=1, curses=(1, 2), hp2=.3, conduit=.25, late=C(rel=['ring'])),
         deep=C(slots=(1, 2), minLinks=1, curses=(2, 3), hp2=.3, conduit=.25)),
    3: C(learn=C(dir=.55, curses=(1, 1), rel=['dir']),
         mix=C(dir=.45, curses=(1, 2), hp2=.25, slots=(0, 1), conduit=.2, rel=['dir']),
         deep=C(dir=.45, curses=(2, 3), hp2=.3, slots=(0, 1), conduit=.2, rel=['dir'])),
    4: C(learn=C(shields=(1, 1), curses=(0, 1), rel=['shield']),
         mix=C(shields=(1, 2), curses=(0, 1), hp2=.25, dir=.2, slots=(0, 1), conduit=.2, rel=['shield']),
         deep=C(shields=(1, 2), curses=(1, 2), hp2=.3, dir=.25, slots=(0, 1), conduit=.2, rel=['shield'])),
    5: C(learn=C(deflects=(1, 1), curses=(0, 1), rel=['deflect']),
         mix=C(deflects=(1, 2), curses=(1, 1), shields=(0, 1), hp2=.2, dir=.15, slots=(0, 1), rel=['deflect']),
         deep=C(deflects=(1, 2), curses=(1, 2), shields=(0, 1), hp2=.25, dir=.2, slots=(0, 1), rel=['deflect'])),
    6: C(learn=C(wardens=(1, 1), curses=(1, 1), minShells=1, capCuts=1),
         mix=C(wardens=(1, 1), curses=(1, 2), shields=(0, 1), hp2=.25, dir=.15, slots=(0, 1), minShells=1, capCuts=2),
         deep=C(wardens=(1, 1), curses=(1, 2), shields=(1, 1), hp2=.3, dir=.2, slots=(0, 1), minShells=1, capCuts=3)),
    7: C(learn=C(purifier=1, red=(1, 1), minLaunch=1, capCuts=2),
         mix=C(purifier=1, red=(1, 2), curses=(0, 1), hp2=.25, slots=(0, 1), conduit=.2, minLaunch=1),
         deep=C(purifier=1, red=(1, 2), curses=(1, 2), hp2=.3, dir=.15, slots=(0, 1), conduit=.2, minLaunch=1)),
}

TYPE_OF = dict(curses=CURSE, shields=SHIELD, deflects=DEFLECT, wardens=WARDEN)


def phase_of(tier, slot):
    """구간 안의 위치: early / late (익히기 마지막 2판, 섞기 뒤 절반, 심화 전부)."""
    if tier == 'learn': return 'late' if slot >= COUNTS['learn'] - 2 else 'early'
    if tier == 'mix': return 'late' if slot >= COUNTS['mix'] // 2 else 'early'
    return 'late'


def config(relic, tier, slot):
    cfg = dict(TIER[tier])
    rc = dict(RELIC[relic][tier])
    late = rc.pop('late', {})
    cfg.update(rc)
    if phase_of(tier, slot) == 'late': cfg.update(late)
    return cfg


def decorate(rng, pat, cfg):
    pts, raw, norb = pat['pts'], pat['edges'], pat['norb']
    N = len(pts)
    nodes = [Node(x, y) for x, y in pts]
    nodes[0].type = CORE
    orbit_ids = sorted({o for a, b, o in raw})
    touches_core = {o for a, b, o in raw if a == 0 or b == 0}
    # 점선 자리: 중심에 닿지 않는 선 궤도 (핵으로 곧장 잇는 자리는 너무 쉽다)
    k = rng.randint(*cfg.get('slots', (0, 0)))
    cand = [o for o in orbit_ids if o not in touches_core]
    rng.shuffle(cand)
    slot_orbs = set(cand[:k])
    if len(slot_orbs) < k: return None
    edges_raw = [(a, b, o) for a, b, o in raw if o not in slot_orbs]
    slots_raw = [(a, b, o) for a, b, o in raw if o in slot_orbs]
    deg = [0] * N
    adj = [set() for _ in range(N)]
    for a, b, _ in edges_raw:
        deg[a] += 1
        deg[b] += 1
        adj[a].add(b)
        adj[b].add(a)
    # 기원: 중심에서 떨어진 룬, 핵과 바로 이어지지 않은 곳. 대칭을 깨는 하나.
    far = [i for i in range(1, N) if 0 not in adj[i] and deg[i] >= 1 and math.hypot(pts[i][0] - .5, pts[i][1] - .5) > .2]
    if not far: return None
    src = rng.choice(far)
    nodes[src].type = SOURCE
    # 특수 룬: 봉인 자리, 이웃이 모두 봉인(핵·기원·다른 특수 룬과 붙지 않게). V1 decorate 와 같은 규칙.
    for key in ('curses', 'shields', 'deflects', 'wardens'):
        lo, hi = cfg.get(key, (0, 0))
        for _ in range(rng.randint(lo, hi)):
            t = TYPE_OF[key]
            c = [i for i in range(1, N) if nodes[i].type == SEAL and deg[i] >= (2 if t == DEFLECT else 1)
                 and (t != WARDEN or deg[i] <= 2) and all(nodes[j].type == SEAL for j in adj[i])]
            if not c: return None
            if t in (CURSE, SHIELD):  # 선이 적게 닿는 쪽 절반에서
                c.sort(key=lambda i: deg[i])
                c = c[:max(1, (len(c) + 1) // 2)]
            nodes[rng.choice(c)].type = t
    # 붉은 선 + 정화 룬: 붉은 선 궤도를 고르고, 정화 룬의 길(2~4칸)이 붉은 선 끝을 지나게 한다
    cursed = set()
    if cfg.get('purifier'):
        rlo, rhi = cfg.get('red', (1, 1))
        rc = [o for o in orbit_ids if o not in slot_orbs and o not in touches_core
              and not any(o == oo and SOURCE in (nodes[a].type, nodes[b].type) for a, b, oo in edges_raw)]
        rng.shuffle(rc)
        red = set(rc[:rng.randint(rlo, rhi)])
        if not red: return None
        cursed = {idx for idx, (a, b, o) in enumerate(edges_raw) if o in red}
        ends = {x for idx in cursed for x in edges_raw[idx][:2]}
        pc = [i for i in range(1, N) if nodes[i].type == SEAL and deg[i] >= 1 and i not in ends and all(nodes[j].type != SOURCE for j in adj[i])]
        rng.shuffle(pc)
        placed = False
        for p in pc[:8]:
            for _ in range(20):
                path, cur = [], p
                for _ in range(rng.randint(2, 4)):
                    nx = [j for j in adj[cur] if j != p and j not in path and nodes[j].type in (SEAL, CURSE, SHIELD)]
                    if not nx: break
                    cur = rng.choice(nx)
                    path.append(cur)
                if len(path) >= 2 and ends & set(path):
                    nodes[p].type, nodes[p].path = PURIFIER, path
                    placed = True
                    break
            if placed: break
        if not placed: return None
    # 고리·통로: 점 궤도 단위 (봉인 룬만)
    val = {}
    for i, o in enumerate(nodes):
        if o.type != SEAL: continue
        kk = norb[i]
        if kk not in val:
            v = rng.random()
            h, cd = cfg.get('hp2', 0), cfg.get('conduit', 0)
            val[kk] = 'ring' if v < h else ('conduit' if v < h + cd else '')
        if val[kk] == 'ring': o.hp = 2
        elif val[kk] == 'conduit' and not any(i in nodes[p].path for p in range(N)): o.type = CONDUIT
    # 흐르는 선: 선 궤도 단위, 방향은 궤도 안에서 일관되게 (raw 의 (a,b)는 기준 선의 상)
    flip, edges = {}, []
    for idx, (a, b, o) in enumerate(edges_raw):
        on = False
        if cfg.get('dir', 0) > 0 and idx not in cursed:
            if o not in flip: flip[o] = (rng.random() < cfg['dir'], rng.random() < 0.5)
            on, rev = flip[o]
            if on and rev: a, b = b, a
        edges.append(Edge(a, b, directed=on, cursed=idx in cursed))
    if cfg.get('rel') and 'dir' in cfg['rel'] and not any(e.directed for e in edges): return None
    lv = Level(nodes, edges, [(a, b) for a, b, _ in slots_raw], [src], 0, 2)
    lv.eorb = [o for _, _, o in edges_raw]
    lv.sorb = [o for _, _, o in slots_raw]
    lv.norb = norb
    return lv


# ── 개념 관련성: 그 개념을 무시한 판(변형)과 결과가 달라야 한다 ──
def _copy(lv):
    nodes = [Node(o.x, o.y, o.type, o.hp, o.shield, o.path) for o in lv.nodes]
    edges = [Edge(e.a, e.b, e.directed, e.cursed) for e in lv.edges]
    return Level(nodes, edges, lv.slots, lv.sources, lv.core, lv.need)


def variant(lv, kind):
    v = _copy(lv)
    if kind == 'ring':
        for o in v.nodes:
            if o.type == SEAL: o.hp = 1
    elif kind == 'dir':
        for e in v.edges: e.directed = False
    elif kind == 'shield':  # 방패를 그냥 저주로 본 플레이어
        for o in v.nodes:
            if o.type == SHIELD: o.type = CURSE
    elif kind == 'deflect':  # 굴절 룬을 없는 것처럼 본 플레이어
        for o in v.nodes:
            if o.type == DEFLECT: o.type = WARDEN
    return v


def relevant(lv, r, kind, caps):
    """그 개념을 무시하고 푼 해가 실제 판에서 틀리거나, 실제 해가 그 개념 없이는 틀리면 관련 있다."""
    v = variant(lv, kind)
    sol = (r['cuts'], r['links'], r['shells'], [tuple(x) for x in r['launches']])
    if not ok(v, *sol): return True
    rv = csolve(v, *caps, budget=3_000_000, timeout=20)
    if rv is None: return True
    return not ok(lv, rv['cuts'], rv['links'], rv['shells'], [tuple(x) for x in rv['launches']])


TIMING_GAP = 0.08  # 순서가 결과를 바꾸는 두 도착 사이의 최소 시간 차 (가장 짧은 선의 절반 가까이, 화면에서 약 73ms)


def timing_fair(lv, r):
    """굴절(보라 힘)이 있는 판: 풀이·무준비 해방·예산 크기의 모든 준비 조합에서, 도착 순서가 결과를 바꾸는 이벤트 쌍이
    TIMING_GAP 이상 떨어져 있어야 한다. 눈으로 구분할 수 없는 근소한 시간 차에 승패가 갈리는 판을 거른다."""
    if not any(o.type == DEFLECT for o in lv.nodes): return True
    sol = (r['cuts'], r['links'], r['shells'], [tuple(x) for x in r['launches']])
    if timing_margin(lv, *sol) < TIMING_GAP or timing_margin(lv) < TIMING_GAP: return False
    for lo in launch_options(lv):
        for cs, ls, ss in _preps(lv, len(r['cuts']), len(r['links']), len(r['shells'])):
            if timing_margin(lv, cs, ls, ss, lo) < TIMING_GAP: return False
    return True


def specials(lv):
    return sum(1 for o in lv.nodes if o.type in (CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER))


def score(lv, moves, dens):
    return moves + 0.8 * -math.log2(dens) + 0.12 * len(lv.nodes) + 0.5 * specials(lv)


def metrics(lv):
    return dict(noprep=noprep_ok(lv), shortest=shortest_ok(lv), paths=paths_ok(lv), pathsBudget=paths_ok(lv, True),
                isolate=isolate_ok(lv), isolateBudget=isolate_budget_ok(lv))


def to_json(lv, r, relic, tier, slot, group, sc, dens, attempt, m):
    return dict(relic=relic, tier=tier, slot=slot, group=group, score=sc, dens=dens, attempt=attempt,
                nodes=[[o.x, o.y, o.type, o.hp, o.path] for o in lv.nodes], edges=[[e.a, e.b, int(e.directed), int(e.cursed)] for e in lv.edges],
                slots=[list(s) for s in lv.slots], sources=lv.sources, core=lv.core, need=lv.need,
                cuts=len(r['cuts']), links=len(r['links']), shells=len(r['shells']),
                cutSet=r['cuts'], linkSet=r['links'], shellSet=r['shells'], launches=r['launches'],
                good=r['good'], total=r['total'], norb=lv.norb, eorb=lv.eorb, sorb=lv.sorb, metrics=m,
                capCuts=lv.capCuts, capLinks=lv.capLinks, capShells=lv.capShells)


def level_of(r):
    nodes = [Node(x, y, t, hp, 1, path) for x, y, t, hp, path in r['nodes']]
    edges = [Edge(a, b, bool(d), bool(c)) for a, b, d, c in r['edges']]
    return Level(nodes, edges, r['slots'], r['sources'], r['core'], r['need'], r['cuts'], r['links'], r['shells'], name=r.get('key', ''))


def replay_ok(lv, r):
    return ok(lv, r['cuts'], r['links'], r['shells'], [tuple(x) for x in r['launches']])


def make_one(args):
    relic, tier, slot, salt = args
    cfg = config(relic, tier, slot)
    rng = random.Random(f'v2-r{relic}-{tier}-{slot}-{salt}')
    frac = slot / max(1, COUNTS[tier] - 1)
    n_lo, n_hi = cfg['n']
    span = n_hi - n_lo
    lo, hi = n_lo + round(span * 0.4 * frac), n_hi - round(span * 0.4 * (1 - frac))
    target = cfg['target'][0] + (cfg['target'][1] - cfg['target'][0]) * frac + OFFSET[relic]
    late = phase_of(tier, slot) == 'late'
    t0 = time.time()
    cands = []
    stats = dict(patterns=0, solved=0, noprep=0, shortest=0, paths=0, pathsBudget=0, isolate=0, isolateBudget=0, irrelevant=0, passed=0)
    for attempt in range(20000):
        if time.time() - t0 > (cfg['time'] if cands else cfg['time'] * 3): break
        g, n = cfg['groups'][(slot + attempt) % len(cfg['groups'])]
        pat = build(rng, g, n, lo, hi, dmin=cfg.get('dmin', .2), rmax=cfg.get('rmax', .4))
        if not pat or len(pat['edges']) < len(pat['pts']): continue
        lv = decorate(rng, pat, cfg)
        if not lv: continue
        lv.capCuts = cfg['capCuts']
        lv.capLinks = cfg['capLinks'] if lv.slots else 0
        lv.capShells = cfg['capShells'] if any(o.type == WARDEN for o in lv.nodes) else 0
        caps = (lv.capCuts, lv.capLinks, lv.capShells)
        core_deg = sum(1 for e in lv.edges if e.touches(0) and not (e.directed and e.a == 0)) + sum(1 for a, b in lv.slots if 0 in (a, b))
        stats['patterns'] += 1
        best = None
        for need in range(2, core_deg + 1):
            lv.need = need
            r = csolve(lv, *caps, budget=3_000_000, timeout=30)
            if not r: continue
            stats['solved'] += 1
            lv.cuts, lv.links, lv.shells = len(r['cuts']), len(r['links']), len(r['shells'])
            m = metrics(lv)
            for key in ('noprep', 'shortest', 'paths', 'pathsBudget', 'isolate', 'isolateBudget'): stats[key] += m[key]
            moves = lv.cuts + lv.links + lv.shells
            if m['noprep'] or m['shortest']: continue
            # 익히기 후반부터: 예산 안의 단순 전략(저주 격리·여러 경로)으로 풀리면 버린다 (V1 II의 문제)
            if (late or tier != 'learn') and (m['isolateBudget'] or m['pathsBudget']): continue
            if not (cfg['moves'][0] <= moves <= cfg['moves'][1]): continue
            if lv.cuts < cfg.get('minCuts', 0) or lv.links < cfg.get('minLinks', 0) or lv.shells < cfg.get('minShells', 0): continue
            if len(r['launches']) < cfg.get('minLaunch', 0): continue
            dens = r['good'] / r['total']
            if dens > cfg['dens']: continue
            if not all(relevant(lv, r, kind, caps) for kind in cfg.get('rel', [])):
                stats['irrelevant'] += 1
                continue
            if not timing_fair(lv, r):
                stats['timing'] = stats.get('timing', 0) + 1
                continue
            if not replay_ok(lv, r): print('REPLAY MISMATCH', relic, tier, slot, flush=True); continue
            sc = score(lv, moves, dens)
            stats['passed'] += 1
            c = to_json(lv, r, relic, tier, slot, f'{g}{n}', sc, dens, attempt, m)
            if best is None or abs(sc - target) < abs(best['score'] - target): best = c
        if best: cands.append(best)
        if len(cands) >= 24: break
    cands.sort(key=lambda c: abs(c['score'] - target))
    return dict(relic=relic, tier=tier, slot=slot, target=target, cands=cands, stats=stats)


def signature(c):
    """같은 문양이 돌려서 다시 나온 것을 거르는 대략의 구성 지문."""
    deg = [0] * len(c['nodes'])
    for a, b, *_ in c['edges'] + c['slots']:
        deg[a] += 1
        deg[b] += 1
    types = sorted((t, hp) for _, _, t, hp, _ in c['nodes'])
    return (c['group'], len(c['nodes']), c['need'], c['cuts'], c['links'], c['shells'], tuple(sorted(deg)), tuple(types), len(c['slots']))


def pick_distinct(results):
    """자리 순서대로, 앞에서 고른 판과 지문이 겹치지 않는 가장 가까운 후보를 고른다."""
    order = {'learn': 0, 'mix': 1, 'deep': 2}
    used, out, fails = set(), [], []
    for r in sorted(results, key=lambda r: (order[r['tier']], r['slot'])):
        pick = next((c for c in r['cands'] if signature(c) not in used), None)
        if pick is None:
            fails.append(r)
            continue
        used.add(signature(pick))
        out.append(pick)
    return out, fails


def bake(relic):
    jobs = [(relic, t, i, 0) for t, n in COUNTS.items() for i in range(n)]
    t0 = time.time()
    with Pool(10) as p: allres = p.map(make_one, jobs, chunksize=1)
    res, fails = pick_distinct(allres)
    out = []
    for t in COUNTS:
        tier = sorted([r for r in res if r['tier'] == t], key=lambda r: r['score'])
        for i, r in enumerate(tier): r['key'] = f'v2-c{relic}-{t}-{i}'
        out += tier
    json.dump(out, open(f'out/v2relic{relic}.json', 'w'))
    print(f'relic {relic}: {len(out)} ok, {len(fails)} fail, {time.time() - t0:.0f}s', flush=True)
    for r in out:
        m = r['metrics']
        print(f"  {r['tier']:5} {r['group']:10} N={len(r['nodes']):2} need={r['need']} c={r['cuts']} l={r['links']} s={r['shells']} "
              f"L={len(r['launches'])} dens={r['dens']:.3f} score={r['score']:.2f} iso={int(m['isolateBudget'])} path={int(m['pathsBudget'])}", flush=True)
    for f in fails: print('  FAIL', f['tier'], f['slot'], f['stats'], flush=True)
    for t in COUNTS:
        st = {}
        for r in allres:
            if r['tier'] == t:
                for k, v in r['stats'].items(): st[k] = st.get(k, 0) + v
        n = max(1, st['solved'])
        print(f"  후보 풀({t}): 문양 {st['patterns']}, 풀린 (문양,need) {st['solved']} — 무준비 {st['noprep'] / n:.0%} "
              f"예산 안 격리 {st['isolateBudget'] / n:.0%} 예산 안 여러 경로 {st['pathsBudget'] / n:.0%} 개념 무관 {st['irrelevant'] / n:.0%} 통과 {st['passed'] / n:.0%}", flush=True)


if __name__ == '__main__':
    os.makedirs('out', exist_ok=True)
    for relic in [int(a) for a in sys.argv[1:]] or list(RELIC):
        bake(relic)
