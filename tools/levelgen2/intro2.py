"""도입 판 탐색 (유물 III~VII): python3 intro2.py → out/intro.json

작은 문양(룬 5~8개)에서 그 유물의 개념이 꼭 필요하고(bake2.relevant·min* 조건), 준비 동작이 1개 이하이며,
풀이 밀도가 높은(가르치기 쉬운) 판을 모아 가장 단순한 것부터 고른다. 굴절은 시간 공정성(bake2.timing_fair)도 통과해야 한다.
I·II와 III의 첫 판은 hand2.py 의 손 판을 쓴다.
"""
import json, random, sys
from bake2 import decorate, relevant, timing_fair, to_json, metrics, replay_ok
from patterns2 import build
from csolve2 import csolve
from rs2 import WARDEN

GROUPS = [('mirror', 1), ('dihedral', 2), ('cyclic', 3), ('dihedral', 3)]
# lesson → (유물, 굽기 설정, 뽑을 판 수)
INTRO = {
    'dir': (3, dict(dir=.6, curses=(1, 1), rel=['dir'], moves=(1, 1)), 1),
    'absorb': (4, dict(shields=(1, 1), rel=['shield'], moves=(1, 1)), 2),
    'deflect': (5, dict(deflects=(1, 1), curses=(0, 1), rel=['deflect'], moves=(1, 1)), 1),
    'shell': (6, dict(wardens=(1, 1), curses=(1, 1), minShells=1, moves=(1, 1), capCuts=0), 2),
    'purify': (7, dict(purifier=1, red=(1, 1), minLaunch=1, moves=(0, 1), capCuts=1), 2),
}


def search(lesson, tries=6000):
    relic, cfg, count = INTRO[lesson]
    rng = random.Random(f'intro-{lesson}')
    cands = []
    for attempt in range(tries):
        g, n = GROUPS[attempt % len(GROUPS)]
        pat = build(rng, g, n, 5, 8)
        if not pat or len(pat['edges']) < len(pat['pts']): continue
        lv = decorate(rng, pat, cfg)
        if not lv: continue
        lv.capCuts = cfg.get('capCuts', 2)
        lv.capLinks = 0
        lv.capShells = 1 if any(o.type == WARDEN for o in lv.nodes) else 0
        caps = (lv.capCuts, lv.capLinks, lv.capShells)
        core_deg = sum(1 for e in lv.edges if e.touches(0) and not (e.directed and e.a == 0))
        for need in range(2, core_deg + 1):
            lv.need = need
            r = csolve(lv, *caps, budget=500_000, timeout=10)
            if not r: continue
            lv.cuts, lv.links, lv.shells = len(r['cuts']), len(r['links']), len(r['shells'])
            moves = lv.cuts + lv.links + lv.shells
            m = metrics(lv)
            if m['noprep'] or not (cfg['moves'][0] <= moves <= cfg['moves'][1]): continue
            if lv.shells < cfg.get('minShells', 0) or len(r['launches']) < cfg.get('minLaunch', 0): continue
            if not all(relevant(lv, r, k, caps) for k in cfg.get('rel', [])): continue
            if not timing_fair(lv, r): continue
            if not replay_ok(lv, r): continue
            dens = r['good'] / r['total']
            c = to_json(lv, r, relic, 'intro', 0, f'{g}{n}', 0.0, dens, attempt, m)
            # 단순한 판 먼저: 룬·선이 적고, 밀도가 높은(가르치기 쉬운) 판
            c['simple'] = len(lv.nodes) + len(lv.edges) - 4 * dens
            c['lesson'] = lesson
            cands.append(c)
        if len(cands) >= 40: break
    cands.sort(key=lambda c: c['simple'])
    out, seen = [], set()
    for c in cands:
        sig = (len(c['nodes']), len(c['edges']), c['need'])
        if sig in seen: continue
        seen.add(sig)
        out.append(c)
        if len(out) >= count: break
    return out


if __name__ == '__main__':
    res = []
    for lesson in (sys.argv[1:] or INTRO):
        got = search(lesson)
        print(lesson, [(len(c['nodes']), len(c['edges']), c['need'], c['cuts'], c['shells'], len(c['launches']), round(c['dens'], 2)) for c in got])
        res += got
    json.dump(res, open('out/intro.json', 'w'))
