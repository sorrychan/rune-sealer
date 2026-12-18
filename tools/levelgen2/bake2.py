"""V2 판 굽기: python3 bake2.py [유물번호...] → out/v2relic{n}.json (앞면: 익히기 8 + 섞기 12 + 심화 6)

문양(대칭군 궤도) → 핵 = 중심, 기원 = 대칭 밖 1개, 점선 자리 = 선 궤도 단위 → 규칙 입히기 → need마다 C 솔버로 최소 해·밀도.
조건: 무준비·최단경로로 안 풀림, need ≥ 2, 이동 수 범위, 밀도 상한, 개념 관련성(그 유물의 규칙을 무시하면 틀린다),
익히기 4판째부터는 위험 제거만으로(저주선만 끊기·저주에만 껍데기, 점선은 어떻게 잇든) 안 풀림(danger_only_ok — 저주는 힘을 안 내보내니
저주선 끊기는 공짜라, 이게 되는 판은 흐름을 따질 필요가 없다), 익히기 후반부터는 예산 안 여러 경로 해법도 금지.
장식 금지: 기원에서 힘이 닿을 수 없는 특수 룬이 있는 판은 버리고(decorate), 풀이 집합에 영향이 없는 고리는 1겹으로 벗긴다(strip_rings).
자리마다 후보를 모아 유물 안에서 겹치지 않게 고른다.
난이도 점수 = 준비 동작 수 + 0.8×(−log2 동작당 밀도) + 0.06×룬 수 + 0.08×선 수 + 0.3×고리 수 + 0.5×특수 룬 수.
(동작당 밀도 = 밀도^(1/동작 수). 동작이 늘면 조합 밀도는 저절로 곱으로 떨어지므로, 동작 수를 두 번 세지 않게 한 동작 기준으로 본다.)
본편(익히기 8 + 섞기 12)은 한 줄(20자리)로 보고 자리마다 룬 수·선 수·고리 수·동작 수·밀도 하한을 서서히 올린다(ramp).
판 순서는 자리 순서 그대로다(점수로 다시 정렬하지 않는다 — 큰 판이 밀도만 높다고 앞으로 오는 일을 막는다).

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
                 noprep_ok, shortest_ok, paths_ok, isolate_ok, isolate_budget_ok, danger_only_ok, ok, timing_margin, _preps, launch_options,
                 reachable, solution_set, NON_EMIT)
from patterns2 import build
from csolve2 import csolve
from rs2 import grade_of

MIN_SEALS = 3  # 모든 구운 판의 봉인 룬 최소 개수

COUNTS = dict(learn=8, mix=12, deep=6)
GROUPS_SMALL = [('mirror', 1), ('dihedral', 2), ('dihedral', 3), ('cyclic', 3), ('dihedral', 4), ('cyclic', 4)]
GROUPS_MID = [('mirror', 1), ('dihedral', 2), ('dihedral', 3), ('cyclic', 3), ('dihedral', 4), ('cyclic', 4), ('dihedral', 5), ('cyclic', 5)]
GROUPS_BIG = [('mirror', 1), ('dihedral', 3), ('dihedral', 4), ('cyclic', 4), ('dihedral', 5), ('cyclic', 5), ('dihedral', 6), ('cyclic', 6)]

# 구간 틀. dens = 밀도 상한. 크기·동작 수·목표 점수는 ramp()가 자리마다 준다.
TIER = {
    'learn': dict(dens=0.34, groups=GROUPS_SMALL, capCuts=3, capLinks=2, capShells=1, time=90),
    'mix': dict(dens=0.16, groups=GROUPS_MID, capCuts=4, capLinks=3, capShells=2, time=120),
    'deep': dict(dens=0.08, groups=GROUPS_BIG, capCuts=5, capLinks=3, capShells=2, time=180, dmin=.18, rmax=.41),
}
MAIN = COUNTS['learn'] + COUNTS['mix']
# 유물마다 동작 수를 더하는 값 (VI 은 껍데기 한 번이 늘 들어간다). 하한은 섞기 앞 4판에서는 더하지 않아 한 단계 낮은 판도 받는다.
MV_ADD = {6: 1}
# 본편 앞 12판에서 동작 수 하한을 낮추는 유물: VII 은 구슬 놓기가 예산 밖의 동작이라 한 수 적어도 결정은 같은 수다(익히기 앞은 구슬만으로도 됨)
MV_SUB = {7: 1}
# 유물마다 선 수 상한(룬 수 + extra)에 더하는 값: 점선 자리도 선으로 세고, 굴절은 이웃이 둘 이상이어야 하며, 껍데기는 갈림길이 있어야 뜻이 있다
EXTRA_ADD = {2: 1, 5: 2, 6: 3, 7: 1}


def ramp(relic, tier, slot):
    """자리마다의 상한: n=(룬 수 하한, 상한), extra=선 수 − 룬 수 상한, rings=고리 상한, moves=동작 수 범위, dens_lo=밀도 하한, target=목표 점수.
    본편 20자리를 한 줄로 본다: 룬 8→12, 선은 룬+1→룬+5, 고리 0→1→2, 동작 1(익히기) → 2(섞기 앞 10판) → 2~3(섞기 끝 2판).
    두 동작이 처음 나오는 자리(섞기 0~3)는 동작당 밀도 하한(0.18 ≈ 두 동작 밀도 0.03)을 둬 고를 여지가 있는 판만 받는다(상한도 0.17로 조금 넓다)."""
    add = MV_ADD.get(relic, 0)
    xadd = EXTRA_ADD.get(relic, 0)
    if tier == 'deep':
        f = slot / max(1, COUNTS['deep'] - 1)
        return dict(n=(13, 15 + round(f)), extra=6 + round(2 * f) + xadd, rings=3, moves=(3 + add, 5 + add), dens_lo=0, danger=True,
                    target=9.0 + 2.0 * f + OFFSET[relic] + add)
    k = slot if tier == 'learn' else COUNTS['learn'] + slot
    f = k / (MAIN - 1)
    nhi = 8 + round(4 * f)
    extra = 1 + round(4 * f)
    rings = 0 if k < 4 else (1 if k < 12 else 2)
    if k < 8: moves, dlo, target = (1, 1), 0, 3.4 + 1.0 * k / 7
    elif k < 18: moves, dlo, target = (2, 2), (0.18 if k < 12 else 0), 5.0 + 2.2 * (k - 8) / 9
    else: moves, dlo, target = (2, 3), 0, 7.4 + 0.4 * (k - 18)
    lo = moves[0] + (add if k >= 12 or k < 8 else 0)
    if k < 12: lo = max(0, lo - MV_SUB.get(relic, 0))
    if relic == 6 and k < 4: moves, lo = (1, 1), 1  # VI 익히기 앞 4판: 껍데기만으로 푸는 판 (config 가 끊기 예산을 0으로)
    if relic == 5: dlo = 0  # 굴절 판은 풀이가 원래 빡빡하다(동작당 밀도 0.17 안팎)
    out = dict(n=(nhi - 2, nhi), extra=extra + xadd, rings=rings, moves=(lo, moves[1] + add), dens_lo=dlo, danger=k >= 3,
               target=target + OFFSET[relic] + add)
    # 두 동작이 처음 나오는 자리(섞기 0~3)는 II·IV 에서 밀도 상한을 1/6까지 받는다("점선 넷 가운데 둘 잇기").
    # 0.16이면 위험 제거 금지 뒤 IV 의 이 자리에 남는 판이 없다. 뒤 자리까지 풀면 그 판이 후보 40개를 먼저 채워 길목 끊기 판을 밀어낸다.
    # III 은 그 판이 "잇기 둘"(끊기 0)로만 채워져 익히기 끝(6.4)에서 섞기 첫 판(4.7)으로 1.65 떨어졌다(10-07) → 잇기가 축인 II·IV 에만 둔다.
    if 8 <= k < 12 and relic in (2, 4): out['dens'] = 0.17
    return out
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
         mix=C(deflects=(1, 2), curses=(0, 1), shields=(0, 1), hp2=.2, dir=.15, slots=(0, 1), rel=['deflect']),  # 저주 0도 허용: 굴절 판은 저주보다 재봉인이 축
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
    cfg.update(ramp(relic, tier, slot))
    rc = dict(RELIC[relic][tier])
    late = rc.pop('late', {})
    cfg.update(rc)
    if phase_of(tier, slot) == 'late': cfg.update(late)
    if relic == 6 and tier == 'learn' and slot < 4: cfg['capCuts'] = 0  # 껍데기만으로 푸는 판 (RELIC 의 capCuts 를 덮는다)
    if cfg['danger'] and tier == 'learn' and relic in (1, 3, 4, 6):
        # 위험 제거 금지 익히기(1동작): 저주가 둘이거나 선이 여럿 닿아야 "길목 하나를 끊어 저주를 굶기는" 수가 생긴다 → 저주 1~2개, 선 여유 +2.
        # V(굴절)·VII(정화)은 저주가 판의 축이 아니라 뺀다.
        cfg['curses'] = (max(1, cfg.get('curses', (0, 0))[0]), max(2, cfg.get('curses', (0, 0))[1]))
        cfg['extra'] += 2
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
            if t in (CURSE, SHIELD):
                # 위험 제거 금지 판: 선이 많이 닿는 안쪽 절반(저주선을 다 끊을 수 없게). 그 밖: 적게 닿는 쪽 절반.
                c.sort(key=lambda i: -deg[i] if cfg.get('danger') else deg[i])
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
    # 고리·통로: 점 궤도 단위 (봉인 룬만). 고리는 판 전체 상한(cfg['rings']) 안에서만.
    val, rings = {}, 0
    for i, o in enumerate(nodes):
        if o.type != SEAL: continue
        kk = norb[i]
        if kk not in val:
            v = rng.random()
            h, cd = cfg.get('hp2', 0), cfg.get('conduit', 0)
            val[kk] = 'ring' if v < h else ('conduit' if v < h + cd else '')
            if val[kk] == 'ring':
                size = sum(1 for j, oo in enumerate(nodes) if norb[j] == kk and oo.type == SEAL)
                if rings + size > cfg.get('rings', 99): val[kk] = ''
                else: rings += size
        if val[kk] == 'ring': o.hp = 2
        elif val[kk] == 'conduit' and not any(i in nodes[p].path for p in range(N)): o.type = CONDUIT
    # 흐르는 선: 선 궤도 단위, 방향은 궤도 안에서 일관되게 (raw 의 (a,b)는 기준 선의 상)
    flip, edges = {}, []
    for idx, (a, b, o) in enumerate(edges_raw):
        on = False
        # 수호·정화 룬은 힘을 받지 않으므로 거기로 향하는 화살표는 뜻이 없다: 그 선은 방향 없이 둔다
        if cfg.get('dir', 0) > 0 and idx not in cursed and not (nodes[a].is_inert or nodes[b].is_inert):
            if o not in flip: flip[o] = (rng.random() < cfg['dir'], rng.random() < 0.5)
            on, rev = flip[o]
            if on and rev: a, b = b, a
        edges.append(Edge(a, b, directed=on, cursed=idx in cursed))
    if cfg.get('rel') and 'dir' in cfg['rel'] and not any(e.directed for e in edges): return None
    lv = Level(nodes, edges, [(a, b) for a, b, _ in slots_raw], [src], 0, 2)
    # 기원에서 힘이 닿을 수 없는 자리는 장식일 뿐이다. 특수 룬은 물론 봉인·통로도 "여기도 길이 있다"는 거짓 신호라(핵 옆이면 더욱) 판을 버린다.
    # (예전에는 통로·고리만 보통 봉인 룬으로 돌렸다 — 일일 검증 10-06: 캠페인 36판·데일리 41판에 닿을 수 없는 봉인·통로가 남았다.)
    reach = reachable(lv)
    if any(i not in reach and not o.is_inert and o.type != CORE for i, o in enumerate(nodes)): return None
    # 죽은 점선 자리: 양 끝 모두 힘을 내보낼 수 없으면(닿지 않거나 저주·방패·핵) 이어도 아무 일이 없다 — 자리를 지운다.
    # 한쪽만 내보내는 자리(이으면 저주로 이어지는 미끼)는 남긴다. 죽은 자리는 힘을 나르지 않으니 reach 는 그대로다.
    emit = lambda i: i in reach and nodes[i].type not in NON_EMIT and nodes[i].type != DEFLECT
    live = [j for j, (a, b, _) in enumerate(slots_raw) if emit(a) or emit(b)]
    if len(live) < len(slots_raw):
        slots_raw = [slots_raw[j] for j in live]
        lv.slots = [(a, b) for a, b, _ in slots_raw]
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


# 자리마다 문양을 만들어 보는 횟수 상한. 장식 금지·위험 제거 금지로 버려지는 문양이 많아(III·IV 섞기는 1만 번대에서야 통과 판이 나온다)
# 넉넉히 두고, 실제로는 자리별 시간 제한(TIER 의 time)과 후보 40개에서 멈춘다.
ATTEMPTS = 100000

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


def strip_rings(lv, r, caps):
    """풀이에 영향이 없는 고리를 1겹으로 돌린다: 하나씩 벗겨 보고 예산 크기 조합의 풀이 집합이 그대로면 벗긴 채로 둔다.
    (잎에 달린 고리, 어차피 한 번만 맞는 고리 — 읽을 거리처럼 보이지만 아무것도 바꾸지 않는다.) 벗긴 뒤 최소 해가 달라지면 되돌린다.
    반환: 벗긴 룬 번호 목록."""
    rings = [i for i, o in enumerate(lv.nodes) if o.type == SEAL and o.hp > 1]
    if not rings: return []
    size = (len(r['cuts']), len(r['links']), len(r['shells']))
    base = solution_set(lv, *size)
    done = []
    for i in rings:
        hp = lv.nodes[i].hp
        lv.nodes[i].hp = 1
        if solution_set(lv, *size) == base: done.append(i)
        else: lv.nodes[i].hp = hp
    if done:
        r2 = csolve(lv, *caps, budget=3_000_000, timeout=30)
        if not r2 or any(r2[k] != r[k] for k in ('cuts', 'links', 'shells', 'launches', 'good', 'total')):
            for i in done: lv.nodes[i].hp = 2
            return []
    return done


def strip_shields(lv, r):
    """저주로 바꿔도 예산 크기 조합의 풀이 집합이 그대로인 방패 저주는 어떤 풀이에서도 흡수를 하지 않는 장식이다: 저주로 돌린다.
    (방패→저주는 판을 어렵게만 하므로 풀이 집합이 같으면 최소 해도 같다.) 반환: 바꾼 룬 번호 목록."""
    sh = [i for i, o in enumerate(lv.nodes) if o.type == SHIELD]
    if not sh: return []
    size = (len(r['cuts']), len(r['links']), len(r['shells']))
    base = solution_set(lv, *size)
    done = []
    for i in sh:
        lv.nodes[i].type = CURSE
        if solution_set(lv, *size) == base: done.append(i)
        else: lv.nodes[i].type = SHIELD
    return done


def specials(lv):
    return sum(1 for o in lv.nodes if o.type in (CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER))


def rings_of(lv):
    return sum(1 for o in lv.nodes if o.type == SEAL and o.hp > 1)


def score(lv, moves, dens):
    per_move = -math.log2(dens) / max(1, moves)
    return moves + 0.8 * per_move + 0.06 * len(lv.nodes) + 0.08 * len(lv.edges) + 0.3 * rings_of(lv) + 0.5 * specials(lv)


def region(r):
    """순서를 정하는 묶음: 익히기 / 섞기 앞 10판 / 섞기 끝 2판 / 심화. 묶음 안에서만 점수로 정렬한다(묶음 안은 크기가 비슷하다)."""
    if r['tier'] == 'learn': return 0
    if r['tier'] == 'mix': return 1 if r['slot'] < 10 else 2
    return 3


def order_tier(levels):
    """한 구간의 판 순서: 묶음(region) 안에서 점수 오름차순. 다만 점수가 거의 같은데(0.6 이내) 큰 판이 작은 판 앞에 끼면
    (선 수가 4 넘게 줄면) 둘을 바꾼다 — 점수 0.02 차이로 선 18개짜리가 13개짜리 앞에 오는 일을 막는다. 심화는 점수순 그대로."""
    out = sorted(levels, key=lambda r: (region(r), r['score']))
    lines = lambda r: len(r['edges']) + len(r['slots'])
    for _ in range(len(out)):
        moved = False
        for i in range(len(out) - 1):
            a, b = out[i], out[i + 1]
            if a['tier'] != 'deep' and region(a) == region(b) and lines(a) - lines(b) > 4 and b['score'] - a['score'] < 0.6:
                out[i], out[i + 1] = b, a
                moved = True
        if not moved: break
    return out


def metrics(lv):
    return dict(noprep=noprep_ok(lv), shortest=shortest_ok(lv), paths=paths_ok(lv), pathsBudget=paths_ok(lv, True),
                isolate=isolate_ok(lv), isolateBudget=isolate_budget_ok(lv), dangerOnly=danger_only_ok(lv))


def to_json(lv, r, relic, tier, slot, group, sc, dens, attempt, m, g=None):
    return dict(relic=relic, tier=tier, slot=slot, group=group, score=sc, dens=dens, attempt=attempt,
                nodes=[[o.x, o.y, o.type, o.hp, o.path] for o in lv.nodes], edges=[[e.a, e.b, int(e.directed), int(e.cursed)] for e in lv.edges],
                slots=[list(s) for s in lv.slots], sources=lv.sources, core=lv.core, need=lv.need,
                cuts=len(r['cuts']), links=len(r['links']), shells=len(r['shells']),
                cutSet=r['cuts'], linkSet=r['links'], shellSet=r['shells'], launches=r['launches'],
                good=r['good'], total=r['total'], norb=lv.norb, eorb=lv.eorb, sorb=lv.sorb, metrics=m,
                capCuts=lv.capCuts, capLinks=lv.capLinks, capShells=lv.capShells,
                maxSeals=g['maxSeals'] if g else 0, minSeals=g['minSeals'] if g else 0,
                fullSet=dict(cuts=g['full']['cuts'], links=g['full']['links'], shells=g['full']['shells'], launches=g['full']['launches']) if g else None,
                trick=g['trick'] if g else None)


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
    lo, hi = cfg['n']
    target = cfg['target']
    late = phase_of(tier, slot) == 'late'
    graded = tier == 'deep' and not str(salt).startswith('daily')  # 등급 판: 캠페인 심화만
    t0 = time.time()
    cands = []
    stats = dict(patterns=0, solved=0, noprep=0, shortest=0, paths=0, pathsBudget=0, isolate=0, isolateBudget=0, dangerOnly=0, irrelevant=0, passed=0, fewSeals=0, flat=0)
    for attempt in range(ATTEMPTS):
        if time.time() - t0 > (cfg['time'] if cands else cfg['time'] * 3): break
        g, n = cfg['groups'][(slot + attempt) % len(cfg['groups'])]
        pat = build(rng, g, n, lo, hi, dmin=cfg.get('dmin', .2), rmax=cfg.get('rmax', .4))
        if not pat or len(pat['edges']) < len(pat['pts']): continue
        lv = decorate(rng, pat, cfg)
        if not lv: continue
        if sum(1 for o in lv.nodes if o.type == SEAL) < MIN_SEALS:
            stats['fewSeals'] += 1
            continue
        if len(lv.edges) + len(lv.slots) > len(lv.nodes) + cfg['extra']:  # 선(점선 포함)이 너무 많으면 읽기 부담이 크다
            stats['edges'] = stats.get('edges', 0) + 1
            continue
        lv.capCuts = cfg['capCuts']
        lv.capLinks = cfg['capLinks'] if lv.slots else 0
        lv.capShells = cfg['capShells'] if any(o.type == WARDEN for o in lv.nodes) else 0
        caps = (lv.capCuts, lv.capLinks, lv.capShells)
        core_deg = sum(1 for e in lv.edges if e.touches(0) and not (e.directed and e.a == 0)) + sum(1 for a, b in lv.slots if 0 in (a, b))
        stats['patterns'] += 1
        best = None
        slots0, sorb0, shields0 = lv.slots, lv.sorb, [i for i, o in enumerate(lv.nodes) if o.type == SHIELD]
        for need in range(2, core_deg + 1):
            lv.slots, lv.sorb, lv.capLinks = slots0, sorb0, caps[1]  # 앞 need 에서 지운 점선·바꾼 방패를 되돌린다
            for i in shields0: lv.nodes[i].type = SHIELD
            lv.need = need
            r = csolve(lv, *caps, budget=3_000_000, timeout=30)
            if not r: continue
            stats['solved'] += 1
            lv.cuts, lv.links, lv.shells = len(r['cuts']), len(r['links']), len(r['shells'])
            # 잇기 예산이 0이면 점선 자리는 이을 수 없는 장식이다: 지운다 (예산 안 조합에 잇기가 없으므로 풀이·밀도는 그대로)
            if not r['links'] and lv.slots:
                lv.slots, lv.sorb, lv.capLinks = [], [], 0
                stats['slotsDropped'] = stats.get('slotsDropped', 0) + 1
                # 점선으로만 닿던 룬이 있었다면 이제 닿지 않는 장식이다: 버린다
                if len(reachable(lv)) < sum(1 for o in lv.nodes if not o.is_inert): continue
            # 한 번도 흡수하지 않는 방패 저주는 저주로 돌린다. 방패가 그 유물의 개념이면(IV) 하나는 남아야 한다.
            sh = strip_shields(lv, r)
            if sh:
                stats['shieldsStripped'] = stats.get('shieldsStripped', 0) + len(sh)
                if cfg.get('shields', (0, 0))[0] > 0 and not any(o.type == SHIELD for o in lv.nodes): continue
            m = metrics(lv)
            for key in ('noprep', 'shortest', 'paths', 'pathsBudget', 'isolate', 'isolateBudget', 'dangerOnly'): stats[key] += m[key]
            moves = lv.cuts + lv.links + lv.shells
            if m['noprep'] or m['shortest']: continue
            # 익히기 후반부터: 예산 안의 단순 전략(저주 격리·여러 경로)으로 풀리면 버린다 (V1 II의 문제)
            if (late or tier != 'learn') and (m['isolateBudget'] or m['pathsBudget']): continue
            if cfg['danger'] and m['dangerOnly']: continue  # 위험 제거만으로 풀리는 판
            if not (cfg['moves'][0] <= moves <= cfg['moves'][1]):
                stats['moves'] = stats.get('moves', 0) + 1
                continue
            if lv.cuts < cfg.get('minCuts', 0) or lv.links < cfg.get('minLinks', 0) or lv.shells < cfg.get('minShells', 0): continue
            if len(r['launches']) < cfg.get('minLaunch', 0): continue
            dens = r['good'] / r['total']
            if dens > cfg['dens']:
                stats['densHi'] = stats.get('densHi', 0) + 1
                continue
            if dens ** (1 / max(1, moves)) < cfg['dens_lo']:  # 동작당 밀도 하한
                stats['densLo'] = stats.get('densLo', 0) + 1
                continue
            if not all(relevant(lv, r, kind, caps) for kind in cfg.get('rel', [])):
                stats['irrelevant'] += 1
                continue
            if not timing_fair(lv, r):
                stats['timing'] = stats.get('timing', 0) + 1
                continue
            if not replay_ok(lv, r): print('REPLAY MISMATCH', relic, tier, slot, flush=True); continue
            # 풀이에 영향 없는 고리는 벗긴다. 풀이 집합은 그대로지만 더 작은 준비 조합의 결과는 달라질 수 있어 단순 전략을 다시 본다.
            stripped = strip_rings(lv, r, caps)
            if stripped:
                m2 = metrics(lv)
                if m2['noprep'] or m2['shortest'] or ((late or tier != 'learn') and (m2['isolateBudget'] or m2['pathsBudget'])) or (cfg['danger'] and m2['dangerOnly']):
                    for i in stripped: lv.nodes[i].hp = 2
                    stripped = []
                else:
                    m = m2
                    stats['ringsStripped'] = stats.get('ringsStripped', 0) + len(stripped)
            gr = None
            if graded:
                gr = grade_of(lv)  # to_json 에 들어가는 판(고리를 벗긴 뒤) 그대로
                if not gr or gr['maxSeals'] <= gr['minSeals']:
                    stats['flat'] += 1
                    for i in stripped: lv.nodes[i].hp = 2
                    continue
            sc = score(lv, moves, dens)
            stats['passed'] += 1
            c = to_json(lv, r, relic, tier, slot, f'{g}{n}', sc, dens, attempt, m, gr)
            for i in stripped: lv.nodes[i].hp = 2  # 다음 need 는 원래 판에서 다시 본다
            if best is None or abs(sc - target) < abs(best['score'] - target): best = c
        if best: cands.append(best)
        if len(cands) >= 40: break
    if graded and cands:
        d0 = min(abs(c['score'] - target) for c in cands)
        cands.sort(key=lambda c: (abs(c['score'] - target) > d0 + 0.6, c['trick'] is True, abs(c['score'] - target)))
    else:
        cands.sort(key=lambda c: abs(c['score'] - target))
    return dict(relic=relic, tier=tier, slot=slot, target=target, cands=cands, stats=stats)


def signature(c):
    """같은 문양이 돌려서 다시 나온 것을 거르는 대략의 구성 지문."""
    deg = [0] * len(c['nodes'])
    for a, b, *_ in c['edges'] + c['slots']:
        deg[a] += 1
        deg[b] += 1
    types = sorted((t, hp) for _, _, t, hp, _ in c['nodes'])
    special_deg = tuple(sorted(deg[i] for i, (_, _, t, _, _) in enumerate(c['nodes']) if t not in ('seal', 'core')))  # 기원·특수 룬의 선 수
    return (c['group'], len(c['nodes']), c['need'], c['cuts'], c['links'], c['shells'], tuple(sorted(deg)), tuple(types), len(c['slots']), special_deg)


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
    # 빈 자리(후보가 전부 앞 판과 지문이 겹침): 난수 갈래를 바꿔 그 자리만 다시 굽고 후보를 뒤에 보탠다 (앞 자리의 선택은 그대로)
    by = {(r['tier'], r['slot']): r for r in allres}
    for salt in ('fill1', 'fill2', 'fill3', 'fill4', 'fill5', 'fill6'):
        if not fails: break
        print(f'relic {relic}: 빈 자리 {[(f["tier"], f["slot"]) for f in fails]} → 갈래 {salt}로 다시', flush=True)
        with Pool(10) as p: more = p.map(make_one, [(relic, f['tier'], f['slot'], salt) for f in fails], chunksize=1)
        for f, m in zip(fails, more): by[(f['tier'], f['slot'])]['cands'] += m['cands']
        res, fails = pick_distinct(allres)
    out = []
    for t in COUNTS:
        tier = order_tier([r for r in res if r['tier'] == t])
        for i, r in enumerate(tier): r['key'] = f'v2-c{relic}-{t}-{i}'
        out += tier
    json.dump(out, open(f'out/v2relic{relic}.json', 'w'))
    print(f'relic {relic}: {len(out)} ok, {len(fails)} fail, {time.time() - t0:.0f}s', flush=True)
    for r in out:
        m = r['metrics']
        print(f"  {r['tier']:5} {r['group']:10} N={len(r['nodes']):2} E={len(r['edges']):2} need={r['need']} c={r['cuts']} l={r['links']} s={r['shells']} "
              f"L={len(r['launches'])} dens={r['dens']:.3f} score={r['score']:.2f} iso={int(m['isolateBudget'])} path={int(m['pathsBudget'])} danger={int(m['dangerOnly'])}", flush=True)
    for f in fails: print('  FAIL', f['tier'], f['slot'], f['stats'], flush=True)
    for t in COUNTS:
        st = {}
        for r in allres:
            if r['tier'] == t:
                for k, v in r['stats'].items(): st[k] = st.get(k, 0) + v
        n = max(1, st['solved'])
        print(f"  후보 풀({t}): 문양 {st['patterns']}, 풀린 (문양,need) {st['solved']} — 무준비 {st['noprep'] / n:.0%} "
              f"예산 안 격리 {st['isolateBudget'] / n:.0%} 위험 제거만 {st['dangerOnly'] / n:.0%} 예산 안 여러 경로 {st['pathsBudget'] / n:.0%} 개념 무관 {st['irrelevant'] / n:.0%} 통과 {st['passed'] / n:.0%}", flush=True)


if __name__ == '__main__':
    os.makedirs('out', exist_ok=True)
    for relic in [int(a) for a in sys.argv[1:]] or list(RELIC):
        bake(relic)
