"""캠페인 생성 판을 굽는다: python3 bake.py [유물번호...] → out/relic{n}.json
그 뒤 python3 emit_dart.py 로 lib/levels/campaign_data.dart 를 만든다.

유물마다 본편(익히기 8 + 섞기 12)과 심화 해독 6판. 조건을 만족하는 후보를 모은 뒤 난이도 점수순으로 늘어놓는다.
난이도 점수 = 이동 수(탭+끊기+보호막) + 풀이 밀도의 −log2 + 룬 수·특수 룬 가중.
"""
import json, math, os, random, sys, time
from multiprocessing import Pool
from rs import CURSE, SHIELD, DEFLECT, WARDEN, World
from patterns import build_pattern, decorate
from csolve import csolve

C, SH, DF, WD, CS = [CURSE], [SHIELD], [DEFLECT], [WARDEN], [CURSE, SHIELD]
N_LEARN, N_MIX, N_DEEP = 8, 12, 6

GROUPS_SMALL = [('mirror', 1), ('mirror', 1), ('dihedral', 2), ('dihedral', 3), ('cyclic', 3), ('dihedral', 4), ('cyclic', 4)]
GROUPS_MID = [('mirror', 1), ('dihedral', 2), ('dihedral', 3), ('cyclic', 3), ('dihedral', 4), ('cyclic', 4), ('dihedral', 5), ('cyclic', 5)]
GROUPS_BIG = [('mirror', 1), ('dihedral', 3), ('dihedral', 4), ('cyclic', 4), ('dihedral', 5), ('cyclic', 5), ('dihedral', 6), ('cyclic', 6)]

# 구간별 기본 틀: 룬 수, 탭 범위, 풀이 밀도 상한
TIER = {
    'learn': dict(n=(6, 9), taps=(1, 3), moves=(2, 4), dens=0.34, target=(3.8, 6.8), groups=GROUPS_SMALL, dmin=0.2, maxTaps=4),
    'mix': dict(n=(8, 12), taps=(2, 4), moves=(3, 6), dens=0.16, target=(6.5, 10.0), groups=GROUPS_MID, dmin=0.2, maxTaps=5),
    'deep': dict(n=(13, 19), taps=(2, 6), moves=(5, 9), dens=0.08, target=(10.5, 15.0), groups=GROUPS_BIG, dmin=0.18, maxTaps=6),
}

# 유물별 규칙. 값은 decorate/솔버 인자 덮어쓰기.
RELIC = {
    1: dict(learn=dict(hp2=.4, hp3=.05), mix=dict(hp2=.42, hp3=.14), deep=dict(hp2=.42, hp3=.18)),
    # 저주 룬만으로는 "닿는 선을 다 끊는다"가 전부라 생각할 거리가 없다. 고리를 같이 써서 어디를 누를지가 퍼즐이 되게 한다.
    2: dict(learn=dict(specials=[C], hp2=.35, minCuts=1), mix=dict(specials=[C, C], hp2=.4, hp3=.08, minCuts=2),
            deep=dict(specials=[C, C], hp2=.4, hp3=.12, minCuts=2, maxTaps=5)),
    3: dict(learn=dict(specials=[C], dir=.5, taps=(1, 3)), mix=dict(specials=[C, C], hp2=.3, dir=.45),
            deep=dict(specials=[C, C], hp2=.35, hp3=.08, dir=.45, maxTaps=5)),
    4: dict(learn=dict(specials=[SH], taps=(1, 3)), mix=dict(specials=[SH, CS], hp2=.3, dir=.2),
            deep=dict(specials=[SH, SH, C], hp2=.35, hp3=.08, dir=.25, maxTaps=5)),
    5: dict(learn=dict(specials=[DF], taps=(1, 3)), mix=dict(specials=[DF, CS], hp2=.25, dir=.2),
            deep=dict(specials=[DF, DF, CS], hp2=.3, dir=.2, maxTaps=5)),
    # 7(정화)의 앞면은 여기서 만든 밑판(relic7.json)에 erode.py 가 붉은 선·정화 룬을 얹어 완성한다 (→ out/erode7.json 을 앞면으로 씀)
    7: dict(learn=dict(hp2=.35, hp3=.04), mix=dict(specials=[C], hp2=.35, hp3=.06, minCuts=1), deep=dict(specials=[C, C], hp2=.35, hp3=.1, minCuts=1, maxTaps=5)),
    6: dict(learn=dict(specials=[WD, C], cutCap=0, shellCap=1, minShells=1, taps=(1, 3), n=(7, 9)),
            mix=dict(specials=[WD, C, CS], hp2=.25, cutCap=1, shellCap=2, minShells=1),
            deep=dict(specials=[WD, C, C, CS], hp2=.3, dir=.2, cutCap=1, shellCap=2, minShells=2, maxTaps=4, n=(13, 17))),
}

def score(lv, r):
    dens = max(1e-4, (r['ok'] / max(1, r['total'])) * (r['pok'] / max(1, r['ptot'])))
    specials = sum(1 for o in lv.nodes if not o.is_seal and o.type != WARDEN)
    return r['taps'] + r['cuts'] + r['shells'] + 0.8 * -math.log2(dens) + 0.12 * len(lv.nodes) + 0.5 * specials, dens

def replay_ok(lv, r):
    """독립 구현(Python World)으로 풀이를 재생해 확인."""
    w = World(lv)
    for k in r['cutSet']: w.cut[k] = True
    for i in r['shellSet']:
        if not w.add_shell(i): return False
    ls = r.get('launches', [])
    for j in range(0, len(ls), 2):
        w.now = 0.0
        if not w.launch(ls[j], ls[j + 1]): return False
        w.run()
        if w.failed: return False
    for t in r['tapOrder']:
        w.now = 0.0
        if not w.tap(t): return False
        w.run()
        if w.failed: return False
    return w.solved

def make_one(args):
    relic, tier, slot, salt = args
    cfg = dict(TIER[tier]); cfg.update(RELIC[relic][tier])
    rng = random.Random(f'r{relic}-{tier}-{slot}-{salt}')
    frac = slot / max(1, {'learn': N_LEARN, 'mix': N_MIX, 'deep': N_DEEP}[tier] - 1)
    n_lo, n_hi = cfg['n']
    span = n_hi - n_lo
    lo = n_lo + round(span * 0.4 * frac); hi = n_hi - round(span * 0.4 * (1 - frac))
    t0 = time.time(); cands = []
    for attempt in range(4000):
        if time.time() - t0 > (150 if cands else 400): break
        g, n = cfg['groups'][(slot + attempt // 500) % len(cfg['groups'])]  # 자리마다 대칭군을 돌려 가며 쓴다
        pat = build_pattern(rng, g, n, lo, hi, dmin=cfg['dmin'], rmax=0.4 if tier != 'deep' else 0.41)
        if not pat or len(pat['edges']) < len(pat['pts']): continue  # 고리가 하나는 있어야 문양처럼 보인다
        lv = decorate(rng, pat, specials=cfg.get('specials', ()), hp2=cfg.get('hp2', 0), hp3=cfg.get('hp3', 0), dir_p=cfg.get('dir', 0))
        if not lv: continue
        r = csolve(lv, cfg['maxTaps'], cfg.get('cutCap', 3), cfg.get('shellCap', 0), timeout=25)
        if not r: continue
        moves = r['taps'] + r['cuts'] + r['shells']
        if not (cfg['taps'][0] <= r['taps'] <= cfg['taps'][1]) or not (cfg['moves'][0] <= moves <= cfg['moves'][1]): continue
        if r['cuts'] < cfg.get('minCuts', 0) or r['shells'] < cfg.get('minShells', 0): continue
        sc, dens = score(lv, r)
        if dens > cfg['dens']: continue
        if not replay_ok(lv, r): print('REPLAY MISMATCH', relic, tier, slot, flush=True); continue
        cands.append(dict(relic=relic, tier=tier, slot=slot, group=f'{g}{n}', score=sc, dens=dens, attempt=attempt,
                    nodes=[[o.x, o.y, o.type, o.hp] for o in lv.nodes], edges=[[e.a, e.b, int(e.directed)] for e in lv.edges],
                    taps=r['taps'], cuts=r['cuts'], shells=r['shells'], cutSet=r['cutSet'], tapOrder=r['tapOrder'], shellSet=r['shellSet']))
        if len(cands) >= 8: break
    if not cands: return dict(relic=relic, tier=tier, slot=slot, fail=True)
    # 자리의 목표 밀도(구간 안에서 점점 낮아진다)에 가장 가까운 후보를 고른다
    target = cfg['target'][0] + (cfg['target'][1] - cfg['target'][0]) * frac
    return min(cands, key=lambda c: abs(c['score'] - target))

if __name__ == '__main__':
    relics = [int(a) for a in sys.argv[1:]] or list(RELIC)
    os.makedirs('out', exist_ok=True)
    for relic in relics:
        jobs = [(relic, t, i, 0) for t, n in (('learn', N_LEARN), ('mix', N_MIX), ('deep', N_DEEP)) for i in range(n)]
        t0 = time.time()
        with Pool(2) as p: res = p.map(make_one, jobs, chunksize=1)
        fails = [r for r in res if r.get('fail')]
        res = [r for r in res if not r.get('fail')]
        out = []
        for t in ('learn', 'mix', 'deep'):
            out += sorted([r for r in res if r['tier'] == t], key=lambda r: r['score'])
        json.dump(out, open(f'out/relic{relic}.json', 'w'))
        print(f'relic {relic}: {len(out)} ok, {len(fails)} fail, {time.time()-t0:.0f}s', flush=True)
        for r in out: print(f"  {r['tier']:5} {r['group']:10} N={len(r['nodes']):2} t={r['taps']} c={r['cuts']} s={r['shells']} dens={r['dens']:.3f} score={r['score']:.2f} att={r['attempt']}", flush=True)
        for f in fails: print('  FAIL', f['tier'], f['slot'], flush=True)
