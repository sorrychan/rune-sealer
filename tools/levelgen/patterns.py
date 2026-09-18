"""대칭·기하 문양 레벨 생성 (굽기 전용, Dart 포트 없음).

대칭군을 고르고 → 기본 영역에 점을 뿌려 군 작용으로 복제 → 선도 궤도 단위로 추가 → 고리·흐르는 선도 궤도 단위로 부여.
특수 룬만 대칭을 깨고 놓아 퍼즐이 되게 한다. 좌표는 소수 3자리로 반올림해 Dart 리터럴과 같은 double이 되게 한다.
"""
import math, random
from rs import Node, Edge, Level, SEAL, CURSE, SHIELD, DEFLECT, WARDEN, seg_cross, dist_to_seg

CX = CY = 0.5

def _ops(group, n):
    """군 원소 목록: 각 원소는 (x,y)->(x,y) 함수."""
    ops = []
    def rot(k, n):
        a = 2 * math.pi * k / n; c, s = math.cos(a), math.sin(a)
        return lambda x, y: (CX + (x - CX) * c - (y - CY) * s, CY + (x - CX) * s + (y - CY) * c)
    def mir(f): return lambda x, y: f(2 * CX - x, y)
    if group == 'mirror':
        return [lambda x, y: (x, y), lambda x, y: (2 * CX - x, y)]
    for k in range(n):
        r = rot(k, n); ops.append(r)
        if group == 'dihedral': ops.append(mir(r))
    return ops

def build_pattern(rng, group, n, count_lo, count_hi, dmin=0.2, dmax=0.37, maxdeg=4, rmax=0.4, skip=0.25):
    ops = _ops(group, n)
    pts = []
    tries = 0
    while len(pts) < count_lo and tries < 400:
        tries += 1
        r = rmax * math.sqrt(rng.random()) if rng.random() < 0.8 else rmax * (0.85 + 0.15 * rng.random())
        th = rng.random() * 2 * math.pi
        if r < 0.1: r = 0.0
        x, y = CX + r * math.cos(th), CY + r * math.sin(th)
        # 거울 축 근처면 축 위로 붙인다 (궤도 크기를 줄여 축 위 룬을 만든다)
        if group != 'cyclic' and r > 0:
            best = None
            axes = [math.pi / 2 + math.pi * k / (n if group == 'dihedral' else 1) for k in range(2 * (n if group == 'dihedral' else 1))]
            for a in axes:
                d = abs(math.sin(th - a)) * r
                if d < dmin * 0.55 and (best is None or d < best[0]): best = (d, a)
            if best:
                a = best[1]; sgn = 1 if math.cos(th - a) >= 0 else -1
                x, y = CX + sgn * r * math.cos(a), CY + sgn * r * math.sin(a)
        img = []
        for f in ops:
            px, py = f(x, y)
            px, py = round(px, 3), round(py, 3)
            if not any(abs(px - qx) < 2e-3 and abs(py - qy) < 2e-3 for qx, qy in img): img.append((px, py))
        if len(pts) + len(img) > count_hi: continue
        if any(not (0.1 <= px <= 0.9 and 0.1 <= py <= 0.9) for px, py in img): continue
        ok = all(math.hypot(px - qx, py - qy) >= dmin for i, (px, py) in enumerate(img) for qx, qy in img[i + 1:])
        ok = ok and all(math.hypot(px - qx, py - qy) >= dmin for px, py in img for qx, qy in pts)
        if ok: pts += img
    if not (count_lo <= len(pts) <= count_hi): return None
    N = len(pts)
    def find(px, py):
        for i, (qx, qy) in enumerate(pts):
            if abs(px - qx) < 3e-3 and abs(py - qy) < 3e-3: return i
        return -1
    perms = []
    for f in ops:
        p = [find(*f(*pts[i])) for i in range(N)]
        if -1 in p: return None
        perms.append(p)
    # 점 궤도
    norb = [-1] * N; k = 0
    for i in range(N):
        if norb[i] < 0:
            for p in perms: norb[p[i]] = k
            k += 1
    # 선 궤도 (길이순)
    seen = set(); orbits = []
    for i in range(N):
        for j in range(i + 1, N):
            d = math.hypot(pts[i][0] - pts[j][0], pts[i][1] - pts[j][1])
            if d > dmax or (i, j) in seen: continue
            orb = []
            for p in perms:
                a, b = p[i], p[j]; key = (min(a, b), max(a, b))
                if key not in seen: seen.add(key); orb.append((a, b))  # (a,b): 기준 선 i->j 의 상
            orbits.append((d, orb))
    orbits.sort(key=lambda o: (round(o[0], 4), o[1][0]))
    edges = []; deg = [0] * N
    def crosses(a, b, c, d):
        if len({a, b, c, d}) < 4: return False
        return seg_cross(*pts[a], *pts[b], *pts[c], *pts[d]) is not None
    for d, orb in orbits:
        if all(deg[a] > 0 and deg[b] > 0 for a, b in orb) and rng.random() < skip: continue
        nd = list(deg); bad = False
        for a, b in orb:
            nd[a] += 1; nd[b] += 1
        if any(v > maxdeg for v in nd): continue
        for idx, (a, b) in enumerate(orb):
            if any(crosses(a, b, e[0], e[1]) for e in edges) or any(crosses(a, b, c, dd) for c, dd in orb[idx + 1:]): bad = True; break
            if any(k != a and k != b and dist_to_seg(*pts[k], *pts[a], *pts[b]) < 0.075 for k in range(N)): bad = True; break
        if bad: continue
        for a, b in orb: edges.append((a, b, len(orbits)))
        deg = nd
        orbits_id = None
    # 연결성
    adj = [[] for _ in range(N)]
    for a, b, _ in edges: adj[a].append(b); adj[b].append(a)
    st = [0]; vis = {0}
    while st:
        for j in adj[st.pop()]:
            if j not in vis: vis.add(j); st.append(j)
    if len(vis) != N: return None
    # 선 궤도 id 다시 매기기: 같은 orb 에서 나온 선끼리 묶는다
    eorb = []; cur = -1; last = None
    groups = []
    for d, orb in orbits:
        s = {(min(a, b), max(a, b)) for a, b in orb}
        groups.append((s, orb))
    out_edges = []
    for a, b, _ in edges:
        for gi, (s, orb) in enumerate(groups):
            if (min(a, b), max(a, b)) in s:
                out_edges.append((a, b, gi)); break
    return dict(pts=pts, edges=out_edges, norb=norb, deg=deg, group=group, n=n)

def decorate(rng, pat, specials=(), hp2=0.0, hp3=0.0, dir_p=0.0, min_seals=4):
    """문양에 규칙을 입혀 Level 을 만든다. specials: 타입 슬롯 목록(슬롯 = 후보 리스트)."""
    pts, N = pat['pts'], len(pat['pts'])
    nodes = [Node(x, y) for x, y in pts]
    deg = pat['deg']
    raw = pat['edges']
    for slot in specials:
        typ = slot[rng.randrange(len(slot))]
        cand = [i for i in range(N) if nodes[i].is_seal and deg[i] >= (2 if typ == DEFLECT else 1)
                and (typ != WARDEN or deg[i] <= 2)
                and not any((a == i and not nodes[b].is_seal) or (b == i and not nodes[a].is_seal) for a, b, _ in raw)]
        if not cand: return None
        if typ in (CURSE, SHIELD):  # 선이 적게 닿는 자리를 고른다 (끊을 선이 너무 많아지지 않게)
            cand.sort(key=lambda i: deg[i]); cand = cand[:max(1, (len(cand) + 1) // 2)]
        i = cand[rng.randrange(len(cand))]
        nodes[i].type = typ; nodes[i].shield = 1
    if sum(o.is_seal for o in nodes) < min_seals: return None
    # 고리: 점 궤도 단위
    if hp2 > 0 or hp3 > 0:
        val = {}
        for i, o in enumerate(nodes):
            k = pat['norb'][i]
            if k not in val:
                v = rng.random(); val[k] = 3 if v < hp3 else (2 if v < hp3 + hp2 else 1)
            if o.is_seal: o.hp = val[k]
    # 흐르는 선: 선 궤도 단위, 군 작용으로 방향을 옮긴다 (raw 의 (a,b)는 기준 선의 상이라 방향이 일관된다)
    flip = {}
    edges = []
    for a, b, gi in raw:
        if dir_p > 0:
            if gi not in flip: flip[gi] = (rng.random() < dir_p, rng.random() < 0.5)
            on, rev = flip[gi]
            if on:
                edges.append(Edge(b, a, True) if rev else Edge(a, b, True)); continue
        edges.append(Edge(a, b))
    if dir_p > 0 and not any(e.directed for e in edges): return None
    # 저주에서 나가기만 하는 선, 저주로 들어가는 막다른 방향선 등은 그대로 둔다 (솔버가 판정)
    return Level(nodes, edges)
