"""깊이·외톨이 필터 수율 조사. python3 -m metrics yield [유물 ...] → metrics/out/yield.json + 표

bake.make_one 과 같은 생성 루프(같은 시드·같은 조건)로 자리마다 후보를 모으되, 고르지 않고 후보 전부의 지표를 적는다.
out/*.json 은 건드리지 않는다. 자리마다 후보는 최대 CAP 개, 시간 한도는 bake 와 같다.
"""
import json, os, random, sys, time
from multiprocessing import Pool

from . import lib

CAP = 16


def cand_metrics(lv, res, r):
    prep = (res['cutSet'], res['shellSet'], res.get('launches', []))
    plan, _ = lib.replay_classes(lv, prep, res['tapOrder'], 'all')
    g1, g1_ok, _ = lib.greedy_taps(lv, prep, 'all')
    g2_taps, g2_ok = lib.greedy_cuts(lv, prep, 'all', res['cuts'])
    lone = ('lone', 'lone_ring')
    return dict(taps=res['taps'], cuts=res['cuts'], shells=res['shells'], score=r[0], dens=r[1],
                rings=sum(o.hp - 1 for o in lv.nodes if o.is_seal),
                lone_plan=sum(c in lone for c in plan), lone_g1=sum(c in lone for c in g1),
                g1_par=bool(g1_ok and len(g1) <= res['taps']), g2_par=bool(g2_ok and g2_taps <= res['taps']))


def scan_slot(args):
    relic, tier, slot = args
    import bake
    from patterns import build_pattern, decorate
    from csolve import csolve
    cfg = dict(bake.TIER[tier])
    cfg.update(bake.RELIC[relic][tier])
    rng = random.Random(f'r{relic}-{tier}-{slot}-0')  # bake 의 salt 0 과 같은 시드
    frac = slot / max(1, {'learn': bake.N_LEARN, 'mix': bake.N_MIX, 'deep': bake.N_DEEP}[tier] - 1)
    n_lo, n_hi = cfg['n']
    span = n_hi - n_lo
    lo = n_lo + round(span * 0.4 * frac)
    hi = n_hi - round(span * 0.4 * (1 - frac))
    t0 = time.time()
    cands = []
    attempts = 0
    for attempt in range(4000):
        attempts = attempt + 1
        if time.time() - t0 > (150 if cands else 400):
            break
        g, n = cfg['groups'][(slot + attempt // 500) % len(cfg['groups'])]
        pat = build_pattern(rng, g, n, lo, hi, dmin=cfg['dmin'], rmax=0.4 if tier != 'deep' else 0.41)
        if not pat or len(pat['edges']) < len(pat['pts']):
            continue
        lv = decorate(rng, pat, specials=cfg.get('specials', ()), hp2=cfg.get('hp2', 0), hp3=cfg.get('hp3', 0), dir_p=cfg.get('dir', 0))
        if not lv:
            continue
        res = csolve(lv, cfg['maxTaps'], cfg.get('cutCap', 3), cfg.get('shellCap', 0), timeout=25)
        if not res:
            continue
        moves = res['taps'] + res['cuts'] + res['shells']
        if not (cfg['taps'][0] <= res['taps'] <= cfg['taps'][1]) or not (cfg['moves'][0] <= moves <= cfg['moves'][1]):
            continue
        if res['cuts'] < cfg.get('minCuts', 0) or res['shells'] < cfg.get('minShells', 0):
            continue
        sc, dens = bake.score(lv, res)
        if dens > cfg['dens']:
            continue
        if not bake.replay_ok(lv, res):
            continue
        cands.append(cand_metrics(lv, res, (sc, dens)))
        if len(cands) >= CAP:
            break
    return dict(relic=relic, tier=tier, slot=slot, attempts=attempts, sec=round(time.time() - t0), cands=cands)


FILTERS = [
    ('외톨이 0 (최단·G1)', lambda c: c['lone_plan'] == 0 and c['lone_g1'] == 0),
    ('외톨이 ≤1 (최단·G1)', lambda c: c['lone_plan'] <= 1 and c['lone_g1'] <= 1),
    ('깊이: G1이 완벽 못 함', lambda c: not c['g1_par']),
    ('깊이: G1·G2 둘 다 완벽 못 함', lambda c: not c['g1_par'] and not c['g2_par']),
    ('외톨이 ≤1 + G1 완벽 못 함', lambda c: c['lone_plan'] <= 1 and c['lone_g1'] <= 1 and not c['g1_par']),
]


def summarize(rows):
    import statistics
    print('| 유물 | 구간 | 자리 | 후보 | ' + ' | '.join(f'{n} (후보 비율 · 남는 자리)' for n, _ in FILTERS) + ' | 고리 수 평균 (전체 → 외톨이 0) |')
    print('|' + '---|' * (5 + len(FILTERS)))
    by = {}
    for r in rows:
        by.setdefault((r['relic'], r['tier']), []).append(r)
    for (relic, tier), rs in sorted(by.items(), key=lambda kv: (kv[0][0], ('learn', 'mix', 'deep').index(kv[0][1]))):
        cs = [c for r in rs for c in r['cands']]
        cells = []
        for _, f in FILTERS:
            ok = [c for c in cs if f(c)]
            slots = sum(any(f(c) for c in r['cands']) for r in rs)
            cells.append(f"{len(ok) / len(cs):.0%} · {slots}/{len(rs)}" if cs else '-')
        f0 = [c for c in cs if FILTERS[0][1](c)]
        rings = f"{statistics.mean(c['rings'] for c in cs):.1f} → {statistics.mean(c['rings'] for c in f0):.1f}" if f0 else '-'
        print(f"| {relic} | {tier} | {len(rs)} | {len(cs)} | " + ' | '.join(cells) + f' | {rings} |')


def cmd_yield(argv):
    import bake
    if argv and argv[0] == '--summary':
        summarize(json.load(open(os.path.join(os.path.dirname(__file__), 'out', 'yield.json'))))
        return
    relics = [int(a) for a in argv] or [1, 2, 3, 4, 5, 6]  # VII 앞면·뒷면은 erode.py 판이라 여기서 다루지 않는다
    jobs = [(relic, t, i) for relic in relics for t, n in (('learn', bake.N_LEARN), ('mix', bake.N_MIX), ('deep', bake.N_DEEP)) for i in range(n)]
    path = os.path.join(os.path.dirname(__file__), 'out', 'yield.json')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    rows = []
    t0 = time.time()
    with Pool(max(1, (os.cpu_count() or 2) - 1)) as p:
        for k, r in enumerate(p.imap_unordered(scan_slot, jobs)):
            rows.append(r)
            json.dump(rows, open(path, 'w'))
            print(f"  [{k + 1}/{len(jobs)}] relic{r['relic']} {r['tier']} {r['slot']}: 후보 {len(r['cands'])} ({r['attempts']}회, {r['sec']}s) · 누적 {time.time() - t0:.0f}s", file=sys.stderr, flush=True)
    summarize(rows)
