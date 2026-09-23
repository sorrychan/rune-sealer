"""판 지표: 구운 판 데이터 + 규칙 모드 → 판별 지표. 정의는 README.md.

규칙 모드(goal)는 rs.World 와 같다: 'all' = 봉인을 모두 깬다(지금 규칙), 'core' = 핵에 힘 전달(HANDOFF 12-2 실험).
"""
import copy, itertools, json, math, os, sys

LG = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, LG)
from rs import World, Level, Node, Edge, SEAL, CORE, WARDEN, tap_targets, cut_candidates, prep_list, run_plan, solve  # noqa: E402

OUT = os.path.join(LG, 'out')
TIERS = ('learn', 'mix', 'deep')


def load(name):
    return json.load(open(os.path.join(OUT, f'{name}.json')))


def to_level(r):
    ns = [Node(n[0], n[1], n[2], n[3], path=(n[4] if len(n) > 4 else ())) for n in r['nodes']]
    es = [Edge(e[0], e[1], bool(e[2]), bool(e[3]) if len(e) > 3 else False) for e in r['edges']]
    return Level(ns, es)


def plan_of(r):
    """구운 풀이 → (준비 동작, 탭 순서). 준비 동작 = (끊기, 보호막, 정화 출발)."""
    return (list(r['cutSet']), list(r['shellSet']), list(r.get('launches', []))), list(r['tapOrder'])


# ── 핵 놓기 (실험용) ──
def with_core(r, need):
    """구운 판에 핵을 하나 놓는다. 중심(0.5, 0.5)은 모든 대칭군의 고정점이다.
    중심에 봉인 룬이 있으면 그 룬을 핵으로 바꾸고('convert'), 없으면 중심에 핵을 새로 놓아
    가장 안쪽 궤도(중심에서 가장 가까운 거리의 룬들, 특수 룬 포함·비활성 룬 제외)와 선으로 잇는다('add').
    need: 1, 2 또는 'deg'(핵으로 힘이 들어올 수 있는 선 수). 반환 (Level, 방식, 핵 번호, 들어오는 선 수) 또는 (None, 이유, ...)."""
    lv = to_level(r)
    nodes = lv.nodes
    center = [i for i, o in enumerate(nodes) if abs(o.x - 0.5) < 0.01 and abs(o.y - 0.5) < 0.01]
    if center:
        ci = center[0]
        if nodes[ci].type != SEAL:
            return None, 'center-special', ci, 0
        nodes[ci].type = CORE
        how = 'convert'
    else:
        d = [math.hypot(o.x - 0.5, o.y - 0.5) for o in nodes]
        cand = [i for i, o in enumerate(nodes) if not o.is_inert]
        m = min(d[i] for i in cand)
        ring = [i for i in cand if d[i] < m + 0.005]
        nodes.append(Node(0.5, 0.5, CORE, 1))
        ci = len(nodes) - 1
        for i in ring:
            lv.edges.append(Edge(i, ci))
        how = 'add'
    lines = 0
    for e in lv.edges:
        if not e.touches(ci):
            continue
        o = nodes[e.other(ci)]
        if o.is_inert or o.curse_like or e.cursed:
            continue
        if e.directed and e.b != ci:
            continue
        lines += 1
    nodes[ci].hp = lines if need == 'deg' else need
    return lv, how, ci, lines


# ── 세계 ──
def clone(w):
    c = copy.copy(w)
    for a in ('hp', 'broken', 'sh', 'cut', 'shell', 'cursed', 'purified', 'walk_target', 'explode_at', 'spent'):
        setattr(c, a, list(getattr(w, a)))
    c.queue = list(w.queue)
    return c


def prepared(lv, prep, goal):
    """준비 동작을 둔 세계. 실패하면 None."""
    cs, ss, ls = prep
    w = World(lv, goal)
    for k in cs:
        w.cut[k] = True
    for i in ss:
        if not w.add_shell(i):
            return None
    for j in range(0, len(ls), 2):
        w.now = 0.0
        if not w.launch(ls[j], ls[j + 1]):
            return None
        w.run()
        if w.failed:
            return None
    return w


def core_left(w):
    return sum(max(0, w.hp[i]) for i, o in enumerate(w.level.nodes) if o.type == CORE)


def progress(w):
    """욕심 풀이가 키우려는 값. 'all' = 깨진 룬 수, 'core' = (핵이 받은 힘, 깨진 룬 수)."""
    if w.goal == 'core':
        return (-core_left(w), sum(w.broken))
    return sum(w.broken)


# ── 탭 분류 ──
def linked(w, i):
    """i가 지금 힘을 주고받을 수 있는 이웃이 있는가: 끊기지 않은 선 너머의 안 깨진 봉인 룬(또는 덜 찬 핵).
    선 방향은 보지 않는다(지난 표와 같은 정의)."""
    for k in w.inc[i]:
        if w.cut[k]:
            continue
        o = w.level.edges[k].other(i)
        if w.is_seal_at(o) and not w.broken[o]:
            return True
        if w.level.nodes[o].type == CORE and w.hp[o] > 0:
            return True
    return False


def lone_sets(lv, prep, goal):
    """(bare, screw0): 준비 전·후에 이미 이웃이 없는 봉인 룬."""
    w0 = World(lv, goal)
    bare = {i for i in range(len(lv.nodes)) if w0.is_seal_at(i) and not linked(w0, i)}
    w = prepared(lv, prep, goal)
    screw0 = {i for i in range(len(lv.nodes)) if w.is_seal_at(i) and not linked(w, i)}
    return bare, screw0


def tap_classified(w, lv, t, bare, screw0):
    """w에 탭 t를 두고(제자리 변경) 분류를 돌려준다.
    chain  누른 룬 말고 다른 룬도 깨졌다
    direct (core) 다른 룬은 안 깨졌지만 핵이 힘을 받았다
    screw  처음부터 이웃이 없던 룬 (나사)
    cutoff 준비 동작(끊기)으로 이웃을 잃은 룬
    lone_ring / lone  처음엔 이웃이 있었는데 누를 때는 혼자 남은 룬 (고리가 깎인 채 / 한 번도 안 맞은 채)
    dud    이웃은 있지만 아무 데도 번지지 않은 탭 (고리 깎기 등)"""
    before = sum(w.broken)
    core0 = core_left(w)
    was_linked = linked(w, t)
    chipped = w.hp[t] < lv.nodes[t].hp
    w.now = 0.0
    w.tap(t)
    w.run()
    others = sum(w.broken) - before - (1 if w.broken[t] else 0)
    if others > 0:
        return 'chain'
    if core_left(w) < core0:
        return 'direct'
    if t in bare:
        return 'screw'
    if t in screw0:
        return 'cutoff'
    if not was_linked:
        return 'lone_ring' if chipped else 'lone'
    return 'dud'


def replay_classes(lv, prep, taps, goal):
    bare, screw0 = lone_sets(lv, prep, goal)
    w = prepared(lv, prep, goal)
    out = [tap_classified(w, lv, t, bare, screw0) for t in taps]
    return out, w


# ── 욕심 풀이 ──
def greedy_taps(lv, prep, goal, limit=40):
    """G1: 준비 동작은 고정, 탭은 매번 progress 를 가장 키우는 것(실패하는 탭은 피함, 동률이면 번호순)."""
    bare, screw0 = lone_sets(lv, prep, goal)
    w = prepared(lv, prep, goal)
    out = []
    seals = range(len(lv.nodes))
    while not w.solved and len(out) < limit:
        best, bs = -1, None
        for i in seals:
            if not w.is_seal_at(i) or w.broken[i]:
                continue
            c = clone(w)
            c.now = 0.0
            c.tap(i)
            c.run()
            if c.failed:
                continue
            s = progress(c)
            if bs is None or s > bs:
                best, bs = i, s
        if best < 0:
            return out, False, w
        out.append(tap_classified(w, lv, best, bare, screw0))
    return out, w.solved, w


def greedy_cuts(lv, prep, goal, cut_budget, max_per_step=2, limit=40):
    """G2: 보호막·정화는 고정, 끊기는 비운 채 시작. 매 걸음 '탭 하나 + 그 전에 끊을 선 0~2개'를 모두 해 보고
    progress 가 가장 큰 것을 고른다(실패는 피함, 동률이면 끊기가 적은 쪽 → 번호순). 끊기는 cut_budget 까지."""
    _, ss, ls = prep
    w = prepared(lv, ([], ss, ls), goal)
    if w is None:
        return 0, False
    cands = cut_candidates(lv, goal)
    used = 0
    taps = 0
    while not w.solved and taps < limit:
        best = None
        free = [k for k in cands if not w.cut[k]]
        for n in range(0, min(max_per_step, cut_budget - used) + 1):
            for combo in itertools.combinations(free, n):
                for i in range(len(lv.nodes)):
                    if not w.is_seal_at(i) or w.broken[i]:
                        continue
                    c = clone(w)
                    for k in combo:
                        c.cut[k] = True
                    c.now = 0.0
                    c.tap(i)
                    c.run()
                    if c.failed:
                        continue
                    s = progress(c)
                    if best is None or s > best[0]:
                        best = (s, c, n)
        if best is None:
            return taps, False
        w = best[1]
        used += best[2]
        taps += 1
    return taps, w.solved


# ── 풀이 밀도 (solver.c 와 같은 정의) ──
def density(lv, prep, K, max_cuts, max_shells, goal):
    """ok/tot = 찾은 준비 동작에서 K번 탭 중복조합 가운데 풀리는 것의 비율,
    pok/ptot = 같은 크기(끊기 수·보호막 수)의 준비 동작(앞에서 400개까지) 가운데 K번 탭으로 풀리는 것의 비율.
    밀도 = max(1e-4, ok/tot × pok/ptot)."""
    seals = tap_targets(lv)
    combos = list(itertools.combinations_with_replacement(seals, K))
    ok = sum(1 for c in combos if run_plan(lv, prep, list(c), goal))
    nc, ns = len(prep[0]), len(prep[1])
    pok = ptot = 0
    for p in prep_list(lv, min(max_cuts, 4), min(max_shells, 4), goal):
        if ptot >= 400:
            break
        if len(p[0]) != nc or len(p[1]) != ns:
            continue
        ptot += 1
        pok += any(run_plan(lv, p, list(c), goal) for c in combos)
    dens = max(1e-4, (ok / max(1, len(combos))) * (pok / max(1, ptot)))
    return dict(dens=dens, ok=ok, tot=len(combos), pok=pok, ptot=ptot)


def score(lv, K, cuts, shells, dens):
    """bake.score 와 같은 공식. 핵은 룬 수·특수 룬 수에서 뺀다(조건끼리 비교하려고)."""
    nodes = [o for o in lv.nodes if o.type != CORE]
    specials = sum(1 for o in nodes if not o.is_seal and o.type != WARDEN)
    return K + cuts + shells + 0.8 * -math.log2(dens) + 0.12 * len(nodes) + 0.5 * specials
