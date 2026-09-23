"""rune_seal core의 Python 포트 (검증·튜닝용). lib/core/*.dart 와 1:1."""
import math
M = 0xFFFFFFFF
SEAL, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER = 'seal', 'curse', 'shield', 'deflect', 'warden', 'purifier'
# 실험용 승리 조건 모드(HANDOFF 12-2). 기본 'all' = 봉인 룬을 모두 깬다(지금 규칙).
# 'core' = 핵(CORE)이 hp만큼 힘을 받으면 이긴다. 핵은 누를 수 없고 보호막을 씌울 수 없으며 힘을 퍼뜨리지 않는다.
# 굴절된 보라색 힘은 봉인 룬에만 가므로 핵에 닿지 않는다. Dart·C 엔진에는 아직 없다.
CORE = 'core'
INERT = (WARDEN, PURIFIER)

def hash_string(s):
    h = 2166136261
    for ch in s.encode('utf-16-le')[::1] if False else [ord(c) for c in s]:
        h ^= ch
        h = (h * 16777619) & M
    return h

class Rng:
    def __init__(self, seed): self.a = seed & M
    @staticmethod
    def imul(a, b): return ((a & M) * (b & M)) & M
    def next(self):
        self.a = (self.a + 0x6D2B79F5) & M
        t = self.a
        t = self.imul(t ^ (t >> 15), 1 | t)
        t = ((t + self.imul(t ^ (t >> 7), 61 | t)) ^ t) & M
        return ((t ^ (t >> 14)) & M) / 4294967296
    def next_int(self, n): return math.floor(self.next() * n)

class Node:
    __slots__ = ('x', 'y', 'type', 'hp', 'shield', 'path')
    def __init__(s, x, y, type=SEAL, hp=1, shield=1, path=()): s.x, s.y, s.type, s.hp, s.shield, s.path = x, y, type, hp, shield, list(path)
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
    def __init__(s, nodes, edges, taps=0, cuts=0, shells=0): s.nodes, s.edges, s.taps, s.cuts, s.shells = nodes, edges, taps, cuts, shells

def seg_cross(ax, ay, bx, by, cx, cy, dx, dy):
    d = (bx - ax) * (dy - cy) - (by - ay) * (dx - cx)
    if abs(d) < 1e-9: return None
    t = ((cx - ax) * (dy - cy) - (cy - ay) * (dx - cx)) / d
    u = ((cx - ax) * (by - ay) - (cy - ay) * (bx - ax)) / d
    return t if (0 < t < 1 and 0 < u < 1) else None

def dist_to_seg(qx, qy, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    l = dx * dx + dy * dy
    t = 0.0 if l == 0 else ((qx - ax) * dx + (qy - ay) * dy) / l
    t = min(1.0, max(0.0, t))
    px, py = ax + dx * t, ay + dy * t
    return math.sqrt((qx - px) ** 2 + (qy - py) ** 2)

class World:
    def __init__(s, level, goal='all'):
        n = level.nodes
        s.level = level
        s.goal = goal
        s.hp = [o.hp for o in n]
        s.broken = [False] * len(n)
        s.sh = [o.shield if o.type == SHIELD else 1 if o.type == DEFLECT else 0 for o in n]
        s.cut = [False] * len(level.edges)
        s.len = [math.sqrt((n[e.a].x - n[e.b].x) * (n[e.a].x - n[e.b].x) + (n[e.a].y - n[e.b].y) * (n[e.a].y - n[e.b].y)) for e in level.edges]
        s.inc = [[] for _ in n]
        for k, e in enumerate(level.edges):
            s.inc[e.a].append(k); s.inc[e.b].append(k)
        s.shell = [0] * len(n)
        s.cursed = [e.cursed for e in level.edges]
        s.purified = [False] * len(n)
        s.walk_target = [-1] * len(n); s.explode_at = [-1] * len(n); s.spent = [False] * len(n)
        s.queue = []; s.seq = 0; s.now = 0.0; s.failed = False

    def type_of(s, i): return SEAL if s.purified[i] else s.level.nodes[i].type
    def is_seal_at(s, i): return s.type_of(i) == SEAL
    def is_curse_like_at(s, i): return s.type_of(i) in (CURSE, SHIELD)
    def edge_between(s, a, b):
        for k in s.inc[a]:
            if s.level.edges[k].touches(b): return k
        return -1

    def add_shell(s, i):
        n = s.level.nodes[i]
        if n.is_inert or n.type == CORE or (s.is_seal_at(i) and s.broken[i]) or s.shell[i] >= 3: return False
        s.shell[i] += 1; return True

    def cut_edge(s, k):
        if s.cursed[k]: return False
        s.cut[k] = True
        s.queue = [ev for ev in s.queue if not (ev[3] == k and ev[5] < 0)]
        return True

    def launch(s, p, explode=-1):
        n = s.level.nodes[p]
        if n.type != PURIFIER or s.spent[p] or s.walk_target[p] >= 0 or not n.path: return False
        s.explode_at[p] = len(n.path) - 1 if explode < 0 or explode >= len(n.path) else explode
        s.walk_step(p, p, 0); return True

    def explode_next(s, p):
        if s.walk_target[p] < 0 or s.spent[p]: return False
        s.explode_at[p] = s.walk_target[p]; return True

    def walk_step(s, p, frm, idx):
        to = s.level.nodes[p].path[idx]
        k = s.edge_between(frm, to)
        s.walk_target[p] = idx
        if k < 0: s.explode(p, frm); return
        s.queue.append((s.now + s.len[k], s.seq, to, k, False, p)); s.seq += 1

    def arrive_walk(s, ev):
        p = ev[5]; idx = s.walk_target[p]; path = s.level.nodes[p].path
        if idx >= s.explode_at[p] or idx >= len(path) - 1: s.explode(p, ev[2])
        else: s.walk_step(p, ev[2], idx + 1)

    def explode(s, p, at):
        s.spent[p] = True; s.walk_target[p] = -1
        for k in s.inc[at]:
            if s.cursed[k]: s.cursed[k] = False
            o = s.level.edges[k].other(at)
            if s.is_curse_like_at(o): s.purified[o] = True; s.hp[o] = 1; s.sh[o] = 0
        if s.is_curse_like_at(at): s.purified[at] = True; s.hp[at] = 1; s.sh[at] = 0

    def emit_from(s, i, curse, except_edge):
        for k in s.inc[i]:
            if s.cut[k] or k == except_edge: continue
            e = s.level.edges[k]
            if e.directed and e.a != i: continue
            to = e.other(i); tt = s.type_of(to)
            if not curse and tt == SEAL and s.broken[to]: continue
            if curse and tt != SEAL: continue
            if s.level.nodes[to].is_inert: continue
            s.queue.append((s.now + s.len[k], s.seq, to, k, curse, -1)); s.seq += 1

    def hit(s, i, curse, via):
        if s.level.nodes[i].is_inert: return
        t = s.type_of(i)
        if not curse and s.shell[i] > 0:
            s.shell[i] -= 1; return
        if t == SEAL:
            if curse:
                if s.broken[i]: s.broken[i] = False; s.hp[i] = 1
                else: s.hp[i] = min(4, s.hp[i] + 1)
                return
            if s.broken[i]: return
            s.hp[i] -= 1
            if s.hp[i] <= 0:
                s.broken[i] = True; s.emit_from(i, False, -1)
        elif t == CURSE:
            if not curse: s.fail()
        elif t == SHIELD:
            if curse: return
            if s.sh[i] > 0: s.sh[i] -= 1
            else: s.fail()
        elif t == DEFLECT:
            if curse or s.sh[i] <= 0: return
            s.sh[i] -= 1; s.emit_from(i, True, via)
        elif t == CORE:
            if not curse and s.hp[i] > 0: s.hp[i] -= 1

    def fail(s): s.failed = True; s.queue.clear()

    def tap(s, i):
        if s.is_curse_like_at(i): s.fail(); return True
        if s.type_of(i) in (DEFLECT, CORE) or s.level.nodes[i].is_inert or s.broken[i]: return False
        s.hit(i, False, -1); return True

    def run(s):
        guard = 0
        while not s.failed:
            guard += 1
            if guard > 5000: s.fail(); break
            if not s.queue: break
            m = min(range(len(s.queue)), key=lambda j: (s.queue[j][0], s.queue[j][1]))
            ev = s.queue.pop(m)
            s.now = ev[0]
            if ev[5] >= 0: s.arrive_walk(ev)
            elif s.cursed[ev[3]]: s.fail()
            else: s.hit(ev[2], ev[4], ev[3])

    @property
    def solved(s):
        if s.failed or s.queue: return False
        if s.goal == 'core': return all(s.hp[i] <= 0 for i, o in enumerate(s.level.nodes) if o.type == CORE)
        return all(s.broken[i] for i in range(len(s.level.nodes)) if s.is_seal_at(i))

class Budget(Exception): pass

def tap_targets(level):
    n = level.nodes
    has_pur = any(o.type == PURIFIER for o in n)
    return [i for i, o in enumerate(n) if o.is_seal or (has_pur and o.curse_like)]

def cut_candidates(level, goal='all'):
    """끊어 볼 선. 'all'에서는 특수 룬에 닿는 선만(봉인끼리 선은 끊어도 손해), 'core'에서는 힘이 지날 수 있는 모든 선."""
    n = level.nodes
    cands = []
    for k, e in enumerate(level.edges):
        if e.cursed: continue
        na, nb = n[e.a], n[e.b]
        if goal == 'core':
            if na.is_inert or nb.is_inert: continue
            cands.append(k); continue
        if (na.is_seal or na.is_inert) and (nb.is_seal or nb.is_inert): continue
        if e.directed and na.curse_like and nb.is_seal: continue
        cands.append(k)
    return cands

def prep_list(level, max_cuts, max_shells=0, goal='all'):
    """준비 동작(끊기 부분집합 × 보호막 중복조합 × 정화 출발) 목록. solve·solver.c 와 같은 순서."""
    n = level.nodes
    cands = cut_candidates(level, goal)
    subsets = []
    def rs(start, cur):
        subsets.append(list(cur))
        if len(cur) >= max_cuts: return
        for i in range(start, len(cands)):
            cur.append(cands[i]); rs(i + 1, cur); cur.pop()
    rs(0, [])
    targets = [i for i, o in enumerate(n) if not o.is_inert and o.type != CORE]
    shell_sets = []
    def rsh(start, cur):
        shell_sets.append(list(cur))
        if len(cur) >= max_shells: return
        for i in range(start, len(targets)):
            cur.append(targets[i]); rsh(i, cur); cur.pop()
    rsh(0, [])
    purifiers = [i for i, o in enumerate(n) if o.type == PURIFIER and o.path]
    launch_sets = []
    def rl(pi, cur):
        if pi == len(purifiers): launch_sets.append(list(cur)); return
        rl(pi + 1, cur)
        p = purifiers[pi]
        for j in range(len(n[p].path)):
            cur += [p, j]; rl(pi + 1, cur); del cur[-2:]
    rl(0, [])
    preps = [(cs, ss, ls) for cs in subsets for ss in shell_sets for ls in launch_sets]
    preps.sort(key=lambda p: (len(p[0]) + len(p[1]) + len(p[2]) // 2, len(p[1]), len(p[2]), p[0], p[1], p[2]))
    return preps

def run_plan(level, prep, taps, goal='all'):
    """준비 동작 뒤 탭을 차례로 두고 풀렸는가."""
    cs, ss, ls = prep
    w = World(level, goal)
    for k in cs: w.cut[k] = True
    for i in ss:
        if not w.add_shell(i): return False
    for j in range(0, len(ls), 2):
        w.now = 0.0
        if not w.launch(ls[j], ls[j + 1]): return False
        w.run()
        if w.failed: return False
    for t in taps:
        w.now = 0.0
        if not w.tap(t): return False
        w.run()
        if w.failed: return False
    return w.solved

def solve(level, max_taps, max_cuts, budget=200000, max_shells=0, goal='all', stats=None):
    """stats(dict)를 주면 시험 횟수(used)와 예산 초과 여부(budget_hit)를 적는다."""
    seals = tap_targets(level)
    preps = prep_list(level, max_cuts, max_shells, goal)
    used = [0]
    def test(prep, taps):
        used[0] += 1
        return run_plan(level, prep, taps, goal)
    for k in range(1, max_taps + 1):
        for cs in preps:
            cur = []; found = [None]
            def rec(start):
                if found[0] is not None or used[0] > budget: return
                if len(cur) == k:
                    if test(cs, cur): found[0] = list(cur)
                    return
                i = start
                while i < len(seals) and found[0] is None:
                    cur.append(seals[i]); rec(i); cur.pop(); i += 1
            rec(0)
            if stats is not None: stats['used'] = used[0]; stats['budget_hit'] = used[0] > budget
            if found[0] is not None: return (k, len(cs[0]), cs[0], found[0], cs[1], cs[2])
            if used[0] > budget: return None
    return None

def build_graph(r, count):
    nodes = []; guard = 0
    while len(nodes) < count and guard < 600:
        guard += 1
        x = 0.12 + r.next() * 0.76; y = 0.12 + r.next() * 0.76
        if all(math.sqrt((o.x - x) ** 2 + (o.y - y) ** 2) > 0.22 for o in nodes): nodes.append(Node(x, y))
    if len(nodes) < count: return None
    pairs = []
    for i in range(count):
        for j in range(i + 1, count):
            pairs.append((i, j, math.sqrt((nodes[i].x - nodes[j].x) ** 2 + (nodes[i].y - nodes[j].y) ** 2)))
    pairs.sort(key=lambda p: p[2])
    edges = []; deg = [0] * count
    for ia, ib, dd in pairs:
        if dd > 0.48 or deg[ia] >= 3 or deg[ib] >= 3: continue
        if deg[ia] > 0 and deg[ib] > 0 and r.next() < 0.3: continue
        na, nb = nodes[ia], nodes[ib]
        if any((not (e.touches(ia) or e.touches(ib))) and seg_cross(na.x, na.y, nb.x, nb.y, nodes[e.a].x, nodes[e.a].y, nodes[e.b].x, nodes[e.b].y) is not None for e in edges): continue
        if any(k != ia and k != ib and dist_to_seg(nodes[k].x, nodes[k].y, na.x, na.y, nb.x, nb.y) < 0.08 for k in range(count)): continue
        edges.append(Edge(ia, ib)); deg[ia] += 1; deg[ib] += 1
    adj = [[] for _ in range(count)]
    for e in edges: adj[e.a].append(e.b); adj[e.b].append(e.a)
    seen = {0}; st = [0]
    while st:
        for j in adj[st.pop()]:
            if j not in seen: seen.add(j); st.append(j)
    if len(seen) != count: return None
    return nodes, edges, deg

def generate_from_spec(seed, sp):
    r = Rng(hash_string(seed))
    for attempt in range(160):
        count = sp['minNodes'] + r.next_int(sp['maxNodes'] - sp['minNodes'] + 1)
        g = build_graph(r, count)
        if g is None: continue
        nodes, edges, deg = g
        ok = True
        for slot in sp.get('specials', []):
            typ = slot[r.next_int(len(slot))]
            cand = [i for i in range(count) if nodes[i].is_seal and deg[i] >= (2 if typ == DEFLECT else 1)
                    and not any(e.touches(i) and not nodes[e.other(i)].is_seal for e in edges)]
            if not cand: ok = False; break
            i = cand[r.next_int(len(cand))]
            nodes[i].type = typ; nodes[i].shield = 1
        if not ok: continue
        if sum(o.is_seal for o in nodes) < sp.get('minSeals', 4): continue
        d = sp.get('dir', 0)
        if d > 0:
            ne = []
            for e in edges:
                na, nb = nodes[e.a], nodes[e.b]
                sa, sb = not na.is_seal, not nb.is_seal
                toward = lambda toB, e=e: Edge(e.a, e.b, True) if toB else Edge(e.b, e.a, True)
                if (sa or sb) and (na.type == DEFLECT or nb.type == DEFLECT):
                    ne.append(toward(sb) if r.next() < 0.25 else e)
                elif sa or sb:
                    if r.next() < 0.3: ne.append(toward(sb) if r.next() < 0.7 else toward(sa))
                    else: ne.append(e)
                else:
                    ne.append(toward(r.next() < 0.5) if r.next() < d else e)
            edges = ne
            if not any(e.directed for e in edges): continue
        hp2, hp3 = sp.get('hp2', 0), sp.get('hp3', 0)
        if hp2 > 0 or hp3 > 0:
            for o in nodes:
                if not o.is_seal: continue
                v = r.next()
                o.hp = 3 if v < hp3 else (2 if v < hp3 + hp2 else 1)
        lv = Level(nodes, edges)
        shell_cap = sp.get('shellCap', 0)
        res = solve(lv, 4, sp.get('cutCap', 3), 6000 if shell_cap == 0 else 30000, shell_cap)
        if res is None: continue
        moves = res[0] + res[1] + len(res[4])
        if moves < sp['minMoves'] or moves > sp['maxMoves'] or res[1] < sp.get('minCuts', 0): continue
        if len(res[4]) < sp.get('minShells', 0): continue
        lv.taps, lv.cuts, lv.shells = res[0], res[1], len(res[4])
        if sum(o.hp - 1 for o in nodes if o.is_seal) < sp.get('minRings', 0): continue
        sc = difficulty(lv)
        if sc < sp.get('minScore', 0) or sc > sp.get('maxScore', 99): continue
        lv.attempt = attempt
        return lv
    return None

def difficulty(lv):
    n = lv.nodes
    return (lv.taps + lv.cuts + lv.shells + 0.5 * max(0, len(n) - 5) + sum(not o.is_seal and o.type != WARDEN for o in n)
            + 0.5 * sum(o.hp - 1 for o in n if o.is_seal) + 0.25 * min(4, sum(e.directed for e in lv.edges)))
