"""V2 대칭 문양 (V1 tools/levelgen/patterns.py 를 바탕으로).

다른 점: 중심점(= 핵 자리)을 먼저 심는다. 선 궤도 일부를 점선 자리로 돌린다(궤도 단위라 대칭이 유지되고, 원래 선이던 자리라 겹치지 않는다).
좌표는 소수 3자리.
"""
import math
from rs2 import Node, Edge

CX = CY = 0.5


def seg_cross(ax, ay, bx, by, cx, cy, dx, dy):
    d = (bx - ax) * (dy - cy) - (by - ay) * (dx - cx)
    if abs(d) < 1e-9: return None
    t = ((cx - ax) * (dy - cy) - (cy - ay) * (dx - cx)) / d
    u = ((cx - ax) * (by - ay) - (cy - ay) * (bx - ax)) / d
    return t if (0 < t < 1 and 0 < u < 1) else None


def dist_to_seg(qx, qy, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    l = dx * dx + dy * dy
    t = 0.0 if l == 0 else min(1.0, max(0.0, ((qx - ax) * dx + (qy - ay) * dy) / l))
    return math.hypot(qx - ax - dx * t, qy - ay - dy * t)


def _ops(group, n):
    def rot(k):
        a = 2 * math.pi * k / n
        c, s = math.cos(a), math.sin(a)
        return lambda x, y: (CX + (x - CX) * c - (y - CY) * s, CY + (x - CX) * s + (y - CY) * c)
    if group == 'mirror':
        return [lambda x, y: (x, y), lambda x, y: (2 * CX - x, y)]
    ops = []
    for k in range(n):
        r = rot(k)
        ops.append(r)
        if group == 'dihedral': ops.append(lambda x, y, r=r: r(2 * CX - x, y))
    return ops


def build(rng, group, n, count_lo, count_hi, dmin=0.2, dmax=0.37, maxdeg=4, rmax=0.4, skip=0.25):
    """반환 dict(pts, edges=[(a, b, 궤도)], norb, perms) 또는 None. pts[0] = 중심."""
    ops = _ops(group, n)
    pts = [(CX, CY)]
    tries = 0
    while len(pts) < count_lo and tries < 400:
        tries += 1
        r = rmax * math.sqrt(rng.random()) if rng.random() < 0.8 else rmax * (0.85 + 0.15 * rng.random())
        if r < dmin: continue
        th = rng.random() * 2 * math.pi
        x, y = CX + r * math.cos(th), CY + r * math.sin(th)
        if group != 'cyclic':  # 거울 축 근처면 축 위로 붙인다
            m = n if group == 'dihedral' else 1
            best = None
            for a in [math.pi / 2 + math.pi * k / m for k in range(2 * m)]:
                d = abs(math.sin(th - a)) * r
                if d < dmin * 0.55 and (best is None or d < best[0]): best = (d, a)
            if best:
                a = best[1]
                sgn = 1 if math.cos(th - a) >= 0 else -1
                x, y = CX + sgn * r * math.cos(a), CY + sgn * r * math.sin(a)
        img = []
        for f in ops:
            px, py = f(x, y)
            px, py = round(px, 3), round(py, 3)
            if not any(abs(px - qx) < 2e-3 and abs(py - qy) < 2e-3 for qx, qy in img): img.append((px, py))
        if len(pts) + len(img) > count_hi: continue
        if any(not (0.1 <= px <= 0.9 and 0.1 <= py <= 0.9) for px, py in img): continue
        if not all(math.hypot(px - qx, py - qy) >= dmin for i, (px, py) in enumerate(img) for qx, qy in img[i + 1:]): continue
        if not all(math.hypot(px - qx, py - qy) >= dmin for px, py in img for qx, qy in pts): continue
        pts += img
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
    norb = [-1] * N
    k = 0
    for i in range(N):
        if norb[i] < 0:
            for p in perms: norb[p[i]] = k
            k += 1
    seen = set()
    orbits = []
    for i in range(N):
        for j in range(i + 1, N):
            d = math.hypot(pts[i][0] - pts[j][0], pts[i][1] - pts[j][1])
            if d > dmax or (i, j) in seen: continue
            orb = []
            for p in perms:
                a, b = p[i], p[j]
                key = (min(a, b), max(a, b))
                if key not in seen:
                    seen.add(key)
                    orb.append((a, b))
            orbits.append((d, orb))
    orbits.sort(key=lambda o: (round(o[0], 4), o[1][0]))
    edges = []
    deg = [0] * N

    def crosses(a, b, c, d):
        if len({a, b, c, d}) < 4: return False
        return seg_cross(*pts[a], *pts[b], *pts[c], *pts[d]) is not None
    for oi, (d, orb) in enumerate(orbits):
        if all(deg[a] > 0 and deg[b] > 0 for a, b in orb) and rng.random() < skip: continue
        nd = list(deg)
        for a, b in orb:
            nd[a] += 1
            nd[b] += 1
        if any(v > maxdeg for v in nd): continue
        bad = False
        for idx, (a, b) in enumerate(orb):
            if any(crosses(a, b, e[0], e[1]) for e in edges) or any(crosses(a, b, c, dd) for c, dd in orb[idx + 1:]): bad = True; break
            if any(q != a and q != b and dist_to_seg(*pts[q], *pts[a], *pts[b]) < 0.075 for q in range(N)): bad = True; break
        if bad: continue
        for a, b in orb: edges.append((a, b, oi))
        deg = nd
    adj = [[] for _ in range(N)]
    for a, b, _ in edges:
        adj[a].append(b)
        adj[b].append(a)
    st, vis = [0], {0}
    while st:
        for j in adj[st.pop()]:
            if j not in vis:
                vis.add(j)
                st.append(j)
    if len(vis) != N: return None
    return dict(pts=pts, edges=edges, norb=norb, perms=perms, group=group, n=n)
