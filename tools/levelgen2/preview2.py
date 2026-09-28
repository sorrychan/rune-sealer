"""V2 판 미리보기: python3 preview2.py out/v2relic1.json [...] → 같은 이름의 .svg (macOS: qlmanage -t -s 1600 -o out out/x.svg 로 PNG)
손 판: python3 preview2.py hand → out/hand2.svg
금 = 봉인(겹 테두리 = 고리), 큰 금 겹원 = 기원, 흰 원 = 핵(need 숫자), 회색 점 = 통로, 붉은 = 저주, 청록 점선 = 점선 자리.
최소 해: 끊는 선에 ✕(청록), 잇는 자리는 청록 실선.
"""
import json, sys
from rs2 import SEAL, SOURCE, CORE, CONDUIT, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER

COL = {SEAL: '#d9ae5f', SOURCE: '#f2c86a', CORE: '#efe4cf', CONDUIT: '#8a8494', CURSE: '#d4485c', SHIELD: '#d4485c',
       DEFLECT: '#a987f0', WARDEN: '#cfd6e4', PURIFIER: '#7fe0c0'}


def draw(r, x0, y0, size, label):
    P = lambda i: (x0 + r['nodes'][i][0] * size, y0 + r['nodes'][i][1] * size)
    out = [f'<rect x="{x0}" y="{y0}" width="{size}" height="{size}" fill="#15111f" stroke="#333"/>']
    cutset, linkset = set(r.get('cutSet', [])), set(r.get('linkSet', []))
    for k, (a, b, d, c) in enumerate(r['edges']):
        (ax, ay), (bx, by) = P(a), P(b)
        col = '#c84050' if c else ('#7fd4e8' if d else '#786446')
        out.append(f'<line x1="{ax:.1f}" y1="{ay:.1f}" x2="{bx:.1f}" y2="{by:.1f}" stroke="{col}" stroke-width="2"/>')
        if d:
            mx, my = ax + (bx - ax) * .6, ay + (by - ay) * .6
            out.append(f'<circle cx="{mx:.1f}" cy="{my:.1f}" r="3" fill="{col}"/>')
        if k in cutset:
            mx, my = (ax + bx) / 2, (ay + by) / 2
            out.append(f'<text x="{mx:.1f}" y="{my + 5:.1f}" font-size="16" fill="#3fe0f0" text-anchor="middle">✕</text>')
    for j, (a, b) in enumerate(r['slots']):
        (ax, ay), (bx, by) = P(a), P(b)
        style = 'stroke="#3fe0f0" stroke-width="2.5"' if j in linkset else 'stroke="#3fb0c0" stroke-width="1.5" stroke-dasharray="4 4"'
        out.append(f'<line x1="{ax:.1f}" y1="{ay:.1f}" x2="{bx:.1f}" y2="{by:.1f}" {style}/>')
    R = size * 0.035
    for i, (x, y, t, hp, *rest) in enumerate(r['nodes']):
        cx, cy = P(i)
        if t == PURIFIER and rest and rest[0]:
            pts = [P(i)] + [P(j) for j in rest[0]]
            d = ' '.join(f'{a:.1f},{b:.1f}' for a, b in pts)
            out.append(f'<polyline points="{d}" fill="none" stroke="#7fe0c0" stroke-width="1.5" stroke-dasharray="2 3"/>')
        col = COL.get(t, '#fff')
        if t == CONDUIT:
            out.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{R * .45:.1f}" fill="{col}"/>')
            continue
        out.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{R:.1f}" fill="#1d1608" stroke="{col}" stroke-width="2"/>')
        if t == SHIELD:
            out.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{R * 1.4:.1f}" fill="none" stroke="#f08c96" stroke-width="1" stroke-dasharray="3 2"/>')
        if t == SOURCE:
            out.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{R * 1.45:.1f}" fill="none" stroke="{col}" stroke-width="2"/>')
        for k in range(1, hp):
            out.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{R * (1 + k * .35):.1f}" fill="none" stroke="{col}" stroke-width="1"/>')
        if t == CORE:
            out.append(f'<text x="{cx:.1f}" y="{cy + 4:.1f}" font-size="12" fill="{col}" text-anchor="middle">{r["need"]}</text>')
    out.append(f'<text x="{x0 + 4}" y="{y0 + 14}" font-size="11" fill="#efe4cf">{label}</text>')
    return out


def sheet(items, path, cols=5, size=260):
    rows = (len(items) + cols - 1) // cols
    body = []
    for k, (r, label) in enumerate(items): body += draw(r, (k % cols) * size, (k // cols) * size, size, label)
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{cols * size}" height="{rows * size}" font-family="Helvetica">' + ''.join(body) + '</svg>'
    open(path, 'w').write(svg)


def hand_items():
    from hand2 import HAND
    from rs2 import solve
    items = []
    for lv in HAND:
        s = solve(lv)
        r = dict(nodes=[[o.x, o.y, o.type, o.hp] for o in lv.nodes], edges=[[e.a, e.b, int(e.directed), int(e.cursed)] for e in lv.edges],
                 slots=lv.slots, need=lv.need, cutSet=s['cuts'], linkSet=s['links'])
        items.append((r, lv.name))
    return items


if __name__ == '__main__':
    for arg in sys.argv[1:]:
        if arg == 'hand':
            sheet(hand_items(), 'out/hand2.svg')
            continue
        rs = json.load(open(arg))
        items = [(r, f"{r['key']} {r['group']} need{r['need']} c{r['cuts']} l{r['links']} d={r['dens']:.3f} s={r['score']:.1f}") for r in rs]
        sheet(items, arg.replace('.json', '.svg'))
