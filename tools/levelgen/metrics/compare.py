"""조건 비교: 표본 판을 지금 규칙(A)과 핵 규칙(C)으로 풀어 판별 지표를 모은다. python3 -m metrics compare"""
import json, os, sys, time
from multiprocessing import Pool

from . import lib

FRONT = [f'relic{i}' for i in range(1, 7)] + ['erode7']  # 게임의 앞면: VII 앞면은 erode7
BACK = [f'erode{i}' for i in range(1, 7)]
ROMAN = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII']


def pick(idx, k):
    if k <= 0 or not idx:
        return []
    if k >= len(idx):
        return list(idx)
    return [idx[round(j * (len(idx) - 1) / (k - 1))] if k > 1 else idx[len(idx) // 2] for j in range(k)]


def sample(per, back):
    """앞면은 유물마다 익히기 3 · 섞기 3 · 심화 2 (per=8 기준 비율), 뒷면은 섞기·심화에서 back 판. 구간 안에서 slot 순으로 고르게."""
    jobs = []
    split = {'learn': round(per * 3 / 8), 'mix': round(per * 3 / 8)}
    split['deep'] = per - split['learn'] - split['mix']
    for face, files in (('front', FRONT), ('back', BACK)):
        for name in files:
            d = lib.load(name)
            by = {t: sorted((i for i, r in enumerate(d) if r['tier'] == t), key=lambda i: d[i]['slot']) for t in lib.TIERS}
            if face == 'front':
                chosen = [i for t in lib.TIERS for i in pick(by[t], split[t])]
            else:
                chosen = pick(by['mix'], back - back // 2) + pick(by['deep'] or by['mix'], back // 2)
            for i in dict.fromkeys(chosen):
                jobs.append((name, i, face))
    return jobs


def caps(name, r):
    """찾아볼 한도(탭, 끊기, 보호막) = 굽을 때 쓴 한도. bake.py 판은 유물·구간 설정(bake.TIER/RELIC),
    erode.py 판(뒷면과 VII 앞면)은 끊기 3 · 보호막 2(앞면에 보호막이 있었으면)이고, 탭은 유물·구간 설정의 maxTaps."""
    from bake import TIER, RELIC
    cfg = dict(TIER[r['tier']])
    cfg.update(RELIC[r['relic']][r['tier']])
    if name.startswith('erode'):
        return cfg['maxTaps'], 3, 2 if r['shells'] else 0
    return cfg['maxTaps'], cfg.get('cutCap', 3), cfg.get('shellCap', 0)


def measure(lv, prep, taps, K, goal, max_cuts, max_shells):
    """한 판·한 규칙의 지표. prep/taps = 최단 풀이."""
    d = lib.density(lv, prep, K, max_cuts, max_shells, goal)
    classes, w = lib.replay_classes(lv, prep, taps, goal)
    g1, g1_ok, _ = lib.greedy_taps(lv, prep, goal)
    g2_taps, g2_ok = lib.greedy_cuts(lv, prep, goal, len(prep[0]))
    left = sum(1 for i, o in enumerate(lv.nodes) if w.is_seal_at(i) and not w.broken[i])
    return dict(K=K, cuts=len(prep[0]), shells=len(prep[1]), launches=len(prep[2]) // 2, prep=len(prep[0]) + len(prep[1]) + len(prep[2]) // 2,
                **d, score=lib.score(lv, K, len(prep[0]), len(prep[1]), d['dens']),
                plan_classes=classes, g1_classes=g1, g1_ok=bool(g1_ok and len(g1) <= K), g2_ok=bool(g2_ok and g2_taps <= K),
                seals_left=left, unique=d['ok'] == 1 and d['pok'] == 1)


def run_one(args):
    name, i, face, needs, budget = args
    r = lib.load(name)[i]
    t0 = time.time()
    mt, mc, ms = caps(name, r)
    lv = lib.to_level(r)
    prep, taps = lib.plan_of(r)
    res = dict(file=name, idx=i, face=face, relic=r['relic'], tier=r['tier'], slot=r['slot'],
               A=dict(**measure(lv, prep, taps, r['taps'], 'all', mc, ms), dens_c=r['dens']))
    for need in needs:
        lvc, how, ci, lines = lib.with_core(r, need)
        key = f'C{need}'
        if lvc is None:
            res[key] = dict(solvable=False, why=how)
            continue
        st = {}
        sol = lib.solve(lvc, mt, mc, budget, ms, goal='core', stats=st)
        base = dict(how=how, lines=lines, need=lvc.nodes[ci].hp, used=st.get('used'))
        if sol is None:
            base.update(solvable=False, why=why_unsolved(lvc, ci, mt, mc, ms, budget, st))
        else:
            K, _, cs, tp, ss, ls = sol
            base.update(solvable=True, **measure(lvc, (cs, ss, ls), tp, K, 'core', mc, ms))
        res[key] = base
    res['sec'] = round(time.time() - t0, 1)
    return res


def why_unsolved(lv, ci, mt, mc, ms, budget, st):
    if st.get('budget_hit'):
        return 'budget'
    if lv.nodes[ci].hp > sum(1 for e in lv.edges if e.touches(ci) and not lv.nodes[e.other(ci)].curse_like
                               and not lv.nodes[e.other(ci)].is_inert and not e.cursed and not (e.directed and e.b != ci)):
        return 'need>lines'
    if lv.nodes[ci].hp > 0 and not any(e.touches(ci) for e in lv.edges):
        return 'isolated'
    st2 = {}
    if lib.solve(lv, mt + 2, mc, budget, ms, goal='core', stats=st2) is not None:
        return 'tap-cap'
    return 'budget' if st2.get('budget_hit') else 'none'


def cmd_compare(argv):
    opt = dict(need='1,2,deg', per='8', back='2', budget='400000', jobs=str(max(1, (os.cpu_count() or 2) - 1)))
    for j in range(0, len(argv), 2):
        opt[argv[j].lstrip('-')] = argv[j + 1]
    needs = [n if n == 'deg' else int(n) for n in opt['need'].split(',')]
    jobs = [(n, i, f, needs, int(opt['budget'])) for n, i, f in sample(int(opt['per']), int(opt['back']))]
    t0 = time.time()
    with Pool(int(opt['jobs'])) as p:
        res = []
        for k, x in enumerate(p.imap_unordered(run_one, jobs)):
            res.append(x)
            print(f'  [{k + 1}/{len(jobs)}] {x["file"]}#{x["idx"]} {x["sec"]}s', file=sys.stderr, flush=True)
    res.sort(key=lambda x: (x['face'], x['relic'], lib.TIERS.index(x['tier']), x['slot']))
    os.makedirs(os.path.join(os.path.dirname(__file__), 'out'), exist_ok=True)
    path = os.path.join(os.path.dirname(__file__), 'out', 'compare.json')
    json.dump(dict(options=opt, results=res), open(path, 'w'), ensure_ascii=False, indent=1)
    print(f'{len(res)} levels, {time.time() - t0:.0f}s → {path}', file=sys.stderr)


