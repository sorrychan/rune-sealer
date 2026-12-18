"""V2 규칙 엔진·솔버 시제품 (v2-plan 13-2). "끌어서 준비하고, 길게 눌러 해방한다".

V1(`tools/levelgen/rs.py`)과 다른 점:
- 탭이 없다. 준비 동작(끊기·잇기·껍데기·정화 자리)을 모두 둔 뒤 기원 룬을 한 번 해방한다.
- 승리 = 연쇄가 멎었을 때 핵이 need 이상 받았고 실패가 없음. 남은 봉인 룬은 무관.
- 통로(conduit): 한 번의 연쇄에서 한 번만 전달하고 온 선으로는 되돌려 보내지 않는다. 소모되지 않는다(보이는 모양).
- 잇기: 판의 점선 자리(slots) 중 골라 보통 선으로 만든다.
그 밖의 규칙(고리·저주·흐르는 선·방패 저주·굴절·수호 룬 껍데기·붉은 선·정화 룬)은 V1과 같다.
시간 모델도 V1과 같다: 힘은 선 길이만큼 걸려 도착하고, 동시 도착은 보낸 순서.
"""
import math
from itertools import combinations, combinations_with_replacement, product

SEAL, SOURCE, CORE, CONDUIT = 'seal', 'source', 'core', 'conduit'
CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER = 'curse', 'shield', 'deflect', 'warden', 'purifier'
INERT = (WARDEN, PURIFIER)
# 금색 힘을 내보내지 않는 룬 (이 룬에서 나가는 흐르는 선은 힘을 나를 수 없다)
NON_EMIT = (CURSE, SHIELD, CORE, WARDEN, PURIFIER)


class Node:
    __slots__ = ('x', 'y', 'type', 'hp', 'shield', 'path')

    def __init__(s, x, y, type=SEAL, hp=1, shield=1, path=()):
        s.x, s.y, s.type, s.hp, s.shield, s.path = x, y, type, hp, shield, list(path)

    @property
    def is_inert(s): return s.type in INERT

    @property
    def is_seal(s): return s.type == SEAL

    @property
    def curse_like(s): return s.type in (CURSE, SHIELD)


class Edge:
    __slots__ = ('a', 'b', 'directed', 'cursed')

    def __init__(s, a, b, directed=False, cursed=False): s.a, s.b, s.directed, s.cursed = a, b, directed, cursed

    def touches(s, i): return s.a == i or s.b == i

    def other(s, i): return s.b if s.a == i else s.a


class Level:
    """edges: 처음부터 있는 선. slots: 이을 수 있는 자리 (a, b) — 이으면 보통 선(방향 없음).
    sources: 기원 룬 인덱스 목록(지금은 길이 1). core: 핵 인덱스, need: 필요한 힘.
    cuts/links/shells: 예산 (= 최소 해)."""

    def __init__(s, nodes, edges, slots=(), sources=(), core=-1, need=1, cuts=0, links=0, shells=0, name=''):
        s.nodes, s.edges, s.slots = nodes, edges, [tuple(x) for x in slots]
        s.sources, s.core, s.need = list(sources), core, need
        s.cuts, s.links, s.shells, s.name = cuts, links, shells, name

    @property
    def all_edges(s):
        """엔진이 쓰는 선 목록: 처음 선 뒤에 점선 자리를 이어 붙인다. 자리 j의 선 인덱스 = len(edges) + j."""
        return s.edges + [Edge(a, b) for a, b in s.slots]


class World:
    def __init__(s, level):
        n = level.nodes
        s.level = level
        s.E = level.all_edges
        s.base_e = len(level.edges)
        s.hp = [o.hp for o in n]
        s.broken = [False] * len(n)
        s.relayed = [False] * len(n)
        s.sh = [o.shield if o.type == SHIELD else 1 if o.type == DEFLECT else 0 for o in n]
        s.got = 0
        s.cut = [False] * len(s.E)
        s.off = [k >= s.base_e for k in range(len(s.E))]  # 아직 잇지 않은 점선 자리
        # hypot 대신 sqrt(dx²+dy²): Dart·C와 마지막 비트까지 같아야 동시 도착 순서가 같다
        s.len = [math.sqrt((n[e.a].x - n[e.b].x) * (n[e.a].x - n[e.b].x) + (n[e.a].y - n[e.b].y) * (n[e.a].y - n[e.b].y)) for e in s.E]
        s.inc = [[] for _ in n]
        for k, e in enumerate(s.E):
            s.inc[e.a].append(k)
            s.inc[e.b].append(k)
        s.shell = [0] * len(n)
        s.cursed = [e.cursed for e in s.E]
        s.purified = [False] * len(n)
        s.spent = [False] * len(n)
        s.released = False
        s.queue = []
        s.seq = 0
        s.now = 0.0
        s.failed = False
        s.fail_at = None  # (룬 또는 선, 인덱스): 실패 연출(되감기)용

    # ── 상태 ──
    def type_of(s, i): return SEAL if s.purified[i] else s.level.nodes[i].type

    def is_seal_at(s, i): return s.type_of(i) == SEAL

    def is_curse_like_at(s, i): return s.type_of(i) in (CURSE, SHIELD)

    def real_edge_between(s, a, b):
        for k in s.inc[a]:
            if k < s.base_e and s.E[k].touches(b): return k
        return -1

    # ── 준비 동작 ──
    def cut_edge(s, k):
        """선을 끊는다. 붉은 선·잇지 않은 자리는 끊을 수 없다."""
        if s.released or s.cursed[k] or s.off[k]: return False
        s.cut[k] = True
        return True

    def link(s, j):
        """점선 자리 j를 잇는다."""
        k = s.base_e + j
        if s.released or not s.off[k]: return False
        s.off[k] = False
        return True

    def add_shell(s, i):
        o = s.level.nodes[i]
        if s.released or o.is_inert or o.type in (CORE, SOURCE) or (s.is_seal_at(i) and s.broken[i]) or s.shell[i] >= 3: return False
        s.shell[i] += 1
        return True

    def purify_at(s, p, j):
        """정화 룬 p의 구슬을 경로 j번째 룬에 놓아 터뜨린다 (V1에서 걸어가 j번째에서 터진 것과 같은 결과).
        경로에 선이 없는 칸을 만나면 그 앞 룬에서 터진다(V1 walk_step과 같음)."""
        o = s.level.nodes[p]
        if s.released or o.type != PURIFIER or s.spent[p] or not o.path: return False
        j = min(max(0, j), len(o.path) - 1)
        frm = p
        for idx in range(j + 1):
            to = o.path[idx]
            if s.real_edge_between(frm, to) < 0: break
            frm = to
        s._explode(p, frm)
        return True

    def _explode(s, p, at):
        s.spent[p] = True
        for k in s.inc[at]:
            if k >= s.base_e: continue
            if s.cursed[k]: s.cursed[k] = False
            o = s.E[k].other(at)
            if s.is_curse_like_at(o): s.purified[o] = True; s.hp[o] = 1; s.sh[o] = 0
        if s.is_curse_like_at(at): s.purified[at] = True; s.hp[at] = 1; s.sh[at] = 0

    # ── 해방과 연쇄 ──
    def release(s):
        if s.released: return False
        s.released = True
        s.now = 0.0
        for i in s.level.sources:
            s.broken[i] = True
            s._emit(i, False, -1)
        return True

    def _emit(s, i, violet, except_edge):
        nodes = s.level.nodes
        for k in s.inc[i]:
            if s.cut[k] or s.off[k] or k == except_edge: continue
            e = s.E[k]
            if e.directed and e.a != i: continue
            to = e.other(i)
            tt = s.type_of(to)
            if tt == SOURCE or nodes[to].is_inert: continue
            if violet and tt != SEAL: continue  # 굴절(보라) 힘은 봉인 룬에만 작용
            if not violet and tt == SEAL and s.broken[to]: continue
            if not violet and tt == CONDUIT and s.relayed[to]: continue
            s.queue.append((s.now + s.len[k], s.seq, to, k, violet))
            s.seq += 1

    def _hit(s, i, violet, via):
        t = s.type_of(i)
        if not violet and s.shell[i] > 0:
            s.shell[i] -= 1
            return
        if t == SEAL:
            if violet:
                if s.broken[i]: s.broken[i] = False; s.hp[i] = 1
                else: s.hp[i] = min(4, s.hp[i] + 1)
                return
            if s.broken[i]: return
            s.hp[i] -= 1
            if s.hp[i] <= 0:
                s.broken[i] = True
                s._emit(i, False, -1)
        elif t == CONDUIT:
            if violet or s.relayed[i]: return
            s.relayed[i] = True
            s._emit(i, False, via)
        elif t == CURSE:
            if not violet: s._fail(('node', i))
        elif t == SHIELD:
            if violet: return
            if s.sh[i] > 0: s.sh[i] -= 1
            else: s._fail(('node', i))
        elif t == DEFLECT:
            if violet or s.sh[i] <= 0: return
            s.sh[i] -= 1
            s._emit(i, True, via)
        elif t == CORE:
            if not violet: s.got += 1

    def _fail(s, where):
        s.failed = True
        s.fail_at = where
        s.queue.clear()

    def run(s):
        guard = 0
        while not s.failed and s.queue:
            guard += 1
            if guard > 5000: s._fail(('guard', -1)); break
            m = min(range(len(s.queue)), key=lambda j: (s.queue[j][0], s.queue[j][1]))
            t, _, to, k, violet = s.queue.pop(m)
            s.now = t
            if s.cursed[k]: s._fail(('edge', k))
            else: s._hit(to, violet, k)

    @property
    def solved(s):
        return s.released and not s.failed and not s.queue and s.got >= s.level.need


# ── 준비 동작 후보 ──
def cut_candidates(level):
    """끊어 볼 선: 붉은 선이 아니고, 힘을 나를 수 있는 선 전부 (V1과 달리 특수 룬 인접만이 아님)."""
    n = level.nodes
    out = []
    for k, e in enumerate(level.edges):
        if e.cursed: continue
        if n[e.a].is_inert or n[e.b].is_inert: continue
        if e.directed and n[e.a].type in NON_EMIT: continue
        if not e.directed and n[e.a].type in NON_EMIT and n[e.b].type in NON_EMIT: continue
        out.append(k)
    return out


def shell_targets(level):
    return [i for i, o in enumerate(level.nodes) if not o.is_inert and o.type not in (CORE, SOURCE)]


def launch_options(level):
    """정화 룬마다 (안 보냄 | 경로 j번째에서 터짐). 각 원소는 [(p, j), …]."""
    pur = [i for i, o in enumerate(level.nodes) if o.type == PURIFIER and o.path]
    choices = [[None] + [(p, j) for j in range(len(level.nodes[p].path))] for p in pur]
    return [[c for c in combo if c is not None] for combo in product(*choices)]


def play(level, cuts=(), links=(), shells=(), launches=()):
    """준비 동작을 두고 해방해 끝까지 재생한 World. 둘 수 없는 동작이 있으면 None."""
    w = World(level)
    for p, j in launches:
        if not w.purify_at(p, j): return None
    for k in cuts:
        if not w.cut_edge(k): return None
    for j in links:
        if not w.link(j): return None
    for i in shells:
        if not w.add_shell(i): return None
    w.release()
    w.run()
    return w


def ok(level, cuts=(), links=(), shells=(), launches=()):
    w = play(level, cuts, links, shells, launches)
    return w is not None and w.solved


def _preps(level, c, l, s):
    cc = cut_candidates(level)
    for cs in combinations(cc, c):
        for ls in combinations(range(len(level.slots)), l):
            for ss in combinations_with_replacement(shell_targets(level), s):
                yield cs, ls, ss


def solve(level, max_cuts=4, max_links=2, max_shells=0, budget=2_000_000):
    """최소 해: (끊기+잇기+껍데기) 총합 최소 → 껍데기 적은 쪽 → 잇기 적은 쪽 → 정화 적은 쪽 → 사전순.
    반환 dict(cuts, links, shells, launches, total, used) 또는 None."""
    lopts = sorted(launch_options(level), key=lambda x: (len(x), x))
    used = 0
    max_links = min(max_links, len(level.slots))
    for tot in range(0, max_cuts + max_links + max_shells + 1):
        for s in range(0, min(tot, max_shells) + 1):
            for l in range(0, min(tot - s, max_links) + 1):
                c = tot - s - l
                if c > max_cuts: continue
                for lo in lopts:
                    for cs, ls, ss in _preps(level, c, l, s):
                        used += 1
                        if used > budget: return None
                        if ok(level, cs, ls, ss, lo):
                            return dict(cuts=list(cs), links=list(ls), shells=list(ss), launches=[list(x) for x in lo], total=tot, used=used)
    return None


def density(level, c, l, s):
    """풀이 밀도 v2: 예산 크기(끊기 c, 잇기 l, 껍데기 s — 최소 해의 크기) 준비 조합 × 정화 선택 중 풀리는 비율.
    최소 해보다 작은 조합은 모두 실패이므로 '예산 안의 모든 조합' 대신 정확히 이 크기만 센다."""
    good = tot = 0
    for lo in launch_options(level):
        for cs, ls, ss in _preps(level, c, l, s):
            tot += 1
            good += ok(level, cs, ls, ss, lo)
    return good, tot


# ── 단순 전략 (관문 지표) ──
def noprep_ok(level):
    """아무 준비 없이 해방해서 풀리는가."""
    return ok(level)


def _bfs_path(level):
    """기원 → 핵 최단 경로(선 수 기준). 처음 선과 점선 자리를 모두 쓸 수 있고, 저주·방패 저주·붉은 선·비활성 룬은 지나지 않는다.
    반환: 경로 위 (선 인덱스 목록) 또는 None."""
    n = level.nodes
    E = level.all_edges
    base = len(level.edges)
    src = level.sources[0]
    prev = {src: None}
    q = [src]
    while q:
        nq = []
        for i in q:
            if i != src and n[i].type != SEAL and n[i].type != CONDUIT: continue
            for k, e in enumerate(E):
                if not e.touches(i) or e.cursed: continue
                if e.directed and e.a != i: continue
                to = e.other(i)
                if to in prev or n[to].is_inert or n[to].type in (CURSE, SHIELD, DEFLECT, SOURCE): continue
                prev[to] = (i, k)
                if to == level.core:
                    path = []
                    cur = to
                    while prev[cur] is not None:
                        a, kk = prev[cur]
                        path.append(kk)
                        cur = a
                    return path
                nq.append(to)
        q = nq
    return None


def shortest_ok(level):
    """최단경로 해법: 기원~핵 최단 경로만 남기고(경로 위 점선은 잇고) 나머지 선은 전부 끊는다 (예산 무시)."""
    path = _bfs_path(level)
    if path is None: return False
    base = len(level.edges)
    keep = set(path)
    cuts = [k for k in cut_candidates(level) if k not in keep]
    links = [k - base for k in path if k >= base]
    return ok(level, cuts, links)


def isolate_ok(level):
    """저주 격리 해법: 저주·방패 저주에 닿는 선을 전부 끊는다 (예산 무시, 잇기 없음). V1 II의 '정답 = 저주에 닿는 선 전부' 검사."""
    n = level.nodes
    cuts = [k for k in cut_candidates(level) if n[level.edges[k].a].curse_like or n[level.edges[k].b].curse_like]
    return ok(level, cuts)


def danger_only_ok(level):
    """위험 제거만으로 풀리는가: 판의 예산 안에서 저주·방패 저주에 닿은 선만 끊고(껍데기는 저주에만 씌우고) 구슬 없이 풀리면 True.
    저주는 힘을 내보내지 않으므로 저주선 끊기는 늘 공짜다 — 이게 되는 판은 힘의 흐름을 따질 필요가 없다.
    잇기는 예산 안의 모든 점선 조합을 같이 본다: "점선을 잇고 저주에 닿는 선만 끊기"도 같은 풀이다(잇기를 빼고 보면
    굽기가 그런 판으로 몰린다). 잇기만으로 풀리는 판은 여기서 거르지 않는다(위험 제거 동작이 하나는 있어야 True)."""
    import itertools
    n = level.nodes
    dl = [k for k in cut_candidates(level) if n[level.edges[k].a].curse_like or n[level.edges[k].b].curse_like]
    cs = [i for i, o in enumerate(n) if o.curse_like]
    for nl in range(0, min(level.links, len(level.slots)) + 1):
        for ls in itertools.combinations(range(len(level.slots)), nl):
            for nc in range(0, min(level.cuts, len(dl)) + 1):
                for c in itertools.combinations(dl, nc):
                    for ns in range(0, min(level.shells, len(cs)) + 1):
                        if nc + ns == 0: continue
                        for s in itertools.combinations_with_replacement(cs, ns):
                            if ok(level, list(c), list(ls), list(s)): return True
    return False


def reachable(level):
    """기원에서 금색 힘이 닿을 수 있는 룬의 집합: 점선을 전부 이었다고 보고, 힘을 내보내지 않는 룬(저주·방패 저주·핵·굴절)에서 멈춘다.
    여기에 없는 특수 룬은 어떤 준비를 해도 힘이 닿지 않는 장식이다(핵 뒤·저주 뒤에 매달린 가지, 흐르는 선에 막힌 자리)."""
    n = level.nodes
    E = level.all_edges
    src = level.sources[0]
    seen = {src}
    q = [src]
    while q:
        i = q.pop()
        if i != src and (n[i].type in NON_EMIT or n[i].type == DEFLECT): continue
        for e in E:
            if not e.touches(i) or (e.directed and e.a != i): continue
            to = e.other(i)
            if to in seen or n[to].is_inert: continue
            seen.add(to)
            q.append(to)
    return seen


def solution_set(level, c, l, s):
    """예산 크기(끊기 c·잇기 l·껍데기 s) 준비 조합 × 정화 선택 가운데 풀리는 것들의 번호 집합 (density 와 같은 순서)."""
    out = set()
    i = 0
    for lo in launch_options(level):
        for cs, ls, ss in _preps(level, c, l, s):
            if ok(level, cs, ls, ss, lo): out.add(i)
            i += 1
    return out


def isolate_budget_ok(level):
    """저주 격리를 예산 안에서 할 수 있고 그것으로 풀리는가 (링크 없이)."""
    n = level.nodes
    cuts = [k for k in cut_candidates(level) if n[level.edges[k].a].curse_like or n[level.edges[k].b].curse_like]
    return len(cuts) <= level.cuts and ok(level, cuts)


def _bfs_to_core(level, banned_last):
    """기원 → 핵 최단 경로(선 인덱스 목록, all_edges 기준). 핵에 들어가는 마지막 룬이 banned_last 에 있으면 쓰지 않는다."""
    n = level.nodes
    E = level.all_edges
    src = level.sources[0]
    prev = {src: None}
    q = [src]
    while q:
        nq = []
        for i in q:
            if i != src and n[i].type not in (SEAL, CONDUIT): continue
            for k, e in enumerate(E):
                if not e.touches(i) or e.cursed: continue
                if e.directed and e.a != i: continue
                to = e.other(i)
                if to == level.core and i in banned_last: continue
                if to in prev or n[to].is_inert or n[to].type in (CURSE, SHIELD, DEFLECT, SOURCE): continue
                prev[to] = (i, k)
                if to == level.core:
                    path, cur = [], to
                    while prev[cur] is not None:
                        a, kk = prev[cur]
                        path.append(kk)
                        cur = a
                    return path, i
                nq.append(to)
        q = nq
    return None, -1


def paths_ok(level, within_budget=False):
    """여러 경로 해법: 핵의 서로 다른 이웃으로 들어가는 최단 경로를 need개 골라 그 선들만 남기고(경로 위 점선은 잇고)
    나머지는 전부 끊는다 (예산 무시). 최단경로 해법을 need ≥ 2 에 맞게 늘린 것."""
    keep, banned = set(), set()
    for _ in range(level.need):
        path, last = _bfs_to_core(level, banned)
        if path is None: return False
        keep |= set(path)
        banned.add(last)
    base = len(level.edges)
    cuts = [k for k in cut_candidates(level) if k not in keep]
    links = sorted(k - base for k in keep if k >= base)
    if within_budget and (len(cuts) > level.cuts or len(links) > level.links): return False
    return ok(level, cuts, links)


def timing_robust(level, cuts=(), links=(), shells=(), launches=(), trials=64, eps=0.05, seed=0):
    """선 길이를 ±eps 비율로 흔들어도 결과(성공 여부)가 같은가. 굴절(보라 힘)은 도착 순서에 따라 결과가 바뀌므로,
    플레이어가 눈으로 구분할 수 없는 근소한 차이에 풀이가 기대지 않게 거른다."""
    import random
    rng = random.Random(seed)
    base = play(level, cuts, links, shells, launches)
    if base is None: return False
    want = base.solved
    for _ in range(trials):
        w = World(level)
        w.len = [v * (1 + rng.uniform(-eps, eps)) for v in w.len]
        for p, j in launches: w.purify_at(p, j)
        for k in cuts: w.cut_edge(k)
        for j in links: w.link(j)
        for i in shells: w.add_shell(i)
        w.release()
        w.run()
        if w.solved != want: return False
    return True


def timing_margin(level, cuts=(), links=(), shells=(), launches=()):
    """도착 순서가 결과를 바꿀 수 있는 이벤트 쌍의 최소 시간 차 (없으면 inf). 결정적 검사라 timing_robust 보다 믿을 만하다.
    순서가 결과를 바꾸는 쌍: 굴절 룬에 닿는 첫 두 금색 힘(먼저 온 선으로는 튕기지 않는다), 같은 봉인 룬에 닿는 보라 힘과 금색 힘,
    보라 힘이 봉인 룬에 닿는 순간과 이웃이 그 룬 쪽으로 힘을 보낼지 정하는 순간(깨져 있으면 보내지 않는다), 통로에 닿는 첫 두 금색 힘.
    그 밖의 규칙(고리·껍데기·방패·저주·핵)은 도착 순서와 무관하게 같은 결과다."""
    w = World(level)
    for p, j in launches:
        if not w.purify_at(p, j): return math.inf
    for k in cuts: w.cut_edge(k)
    for j in links: w.link(j)
    for i in shells: w.add_shell(i)
    w.release()
    log = []  # (t, node, violet, 그 순간의 종류)
    sent = {}  # 봉인 룬 → 이웃이 그 룬 쪽으로 금색 힘을 보낼지 정한 시각들 (이미 깨져 있으면 보내지 않는다)
    orig_hit, orig_emit = w._hit, w._emit
    def hit(i, violet, via):
        log.append((w.now, i, violet, w.type_of(i)))
        orig_hit(i, violet, via)
    def emit(i, violet, except_edge):
        if not violet:
            for k in w.inc[i]:
                if w.cut[k] or w.off[k] or k == except_edge: continue
                e = w.E[k]
                if e.directed and e.a != i: continue
                to = e.other(i)
                if w.type_of(to) == SEAL: sent.setdefault(to, []).append(w.now)
        orig_emit(i, violet, except_edge)
    w._hit, w._emit = hit, emit
    w.run()
    by = {}
    for t, i, v, ty in log: by.setdefault(i, []).append((t, v, ty))
    m = math.inf
    for i, evs in by.items():
        gold = [t for t, v, ty in evs if not v]
        violet = [t for t, v, ty in evs if v]
        ty0 = evs[0][2]
        if ty0 in (DEFLECT, CONDUIT) and len(gold) >= 2: m = min(m, gold[1] - gold[0])
        if violet and gold: m = min(m, min(abs(a - b) for a in violet for b in gold))
        # 보라 힘이 깨진 룬을 다시 봉인하는 순간 vs 이웃이 그 룬 쪽으로 보낼지 정하는 순간
        if violet and i in sent: m = min(m, min(abs(a - b) for a in violet for b in sent[i]))
    return m


# ── 등급: 풀이별 깨지는 봉인 룬 수 ──
def seal_solutions(level):
    """예산 크기(level.cuts/links/shells) 준비 조합 × 정화 선택 가운데 풀리는 것마다
    dict(count, cuts, links, shells, launches). count = 원래 종류가 봉인이고 연쇄가 멎었을 때 깨져 있는 룬 수
    (정화로 봉인이 된 저주는 세지 않고, 굴절로 다시 봉인된 룬은 깨진 것이 아니다). 순서는 solution_set 과 같다."""
    out = []
    for lo in launch_options(level):
        for cs, ls, ss in _preps(level, level.cuts, level.links, level.shells):
            w = play(level, cs, ls, ss, lo)
            if w is None or not w.solved: continue
            cnt = sum(1 for i, o in enumerate(level.nodes) if o.type == SEAL and w.broken[i])
            out.append(dict(count=cnt, cuts=list(cs), links=list(ls), shells=list(ss), launches=[list(x) for x in lo]))
    return out


def trick_ok(level, sols):
    """"저주에 가장 가까이 끊기" 요령이 최대치를 주는가. 끊기가 없는 판(level.cuts == 0)은 None.
    위험 = 원래 저주·방패 룬 + 붉은 선의 양 끝. 거리 = 처음 선 그래프의 걸음 수(점선 자리 제외),
    끊은 선은 두 끝 중 가까운 쪽. 풀이마다 끊은 선의 거리 합을 구해 합이 가장 작은 풀이들이 모두 최대치면 True.
    위험이 하나도 없는 판은 모든 풀이의 합이 같아 전부 최소가 되므로, 전부 최대치여야 True."""
    if level.cuts <= 0 or not sols: return None
    n = len(level.nodes)
    adj = [[] for _ in range(n)]
    for e in level.edges:
        adj[e.a].append(e.b)
        adj[e.b].append(e.a)
    INF = 10 ** 6
    dist = [INF] * n
    q = []
    for i, o in enumerate(level.nodes):
        if o.type in (CURSE, SHIELD): dist[i] = 0; q.append(i)
    for e in level.edges:
        if e.cursed:
            for i in (e.a, e.b):
                if dist[i] != 0: dist[i] = 0; q.append(i)
    while q:
        nq = []
        for i in q:
            for j in adj[i]:
                if dist[j] > dist[i] + 1:
                    dist[j] = dist[i] + 1
                    nq.append(j)
        q = nq
    def cost(s):
        return sum(min(dist[level.edges[k].a], dist[level.edges[k].b]) for k in s['cuts'])
    mx = max(s['count'] for s in sols)
    lo = min(cost(s) for s in sols)
    return all(s['count'] == mx for s in sols if cost(s) == lo)


def grade_of(level):
    """dict(maxSeals, minSeals, full, trick). full = 최대치 풀이 중 seal_solutions 순서로 첫 번째. 풀이가 없으면 None."""
    sols = seal_solutions(level)
    if not sols: return None
    mx = max(s['count'] for s in sols)
    mn = min(s['count'] for s in sols)
    full = next(s for s in sols if s['count'] == mx)
    return dict(maxSeals=mx, minSeals=mn, full=dict(cuts=full['cuts'], links=full['links'], shells=full['shells'], launches=full['launches']),
                trick=trick_ok(level, sols))
