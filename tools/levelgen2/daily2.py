"""오늘의 봉인(데일리) 굽기: python3 daily2.py [일수] → out/v2daily.json (기본 56일 = 168판, 10코어에서 22분 안팎)

하루 = 세 판. 캠페인을 마친 뒤에 열리므로 모든 유물의 규칙이 나온다. 판의 조건은 bake2 의 자리 조건을 그대로 빌린다:
  1겹 섞기 중반(자리 4~9, 두 동작) · 2겹 섞기 끝(자리 10~11, 두세 동작) · 3겹 심화(자리 0~5, 세 동작 이상).
캠페인과 난수 갈래(salt)가 달라 같은 판이 나오지 않고, 구성 지문(bake2.signature)이 캠페인이나 풀 안의 판과 겹치는 후보는 버린다.
날마다 세 겹이 서로 다른 유물의 규칙이 되게 돌려 가며 고르고(유물 = (3×날 + 2×겹) mod 7 + 1), 하루 안에서는 섞기 두 판을 점수 오름차순으로,
심화 판을 늘 마지막에 놓는다(전부 점수로 정렬하면 심화 판이 가운데 오는 날이 생긴다 — 점수가 조금 낮아도 체감은 심화가 가장 어렵다).
앱은 날짜 번호 mod 일수로 하루치를 고른다(lib/levels/daily.dart). 풀을 다시 구우면 날짜별 판이 바뀐다.
"""
import glob, json, os, sys, time
from multiprocessing import Pool
from bake2 import RELIC, make_one, signature

# 겹마다 굽는 자리: (구간, 자리, 난수 갈래). 한 자리에서 후보가 여러 개 나오므로 자리마다 조금씩 가져온다.
STEPS = [
    [('mix', s, 'daily') for s in range(4, 10)],
    [('mix', s, f'daily{j}') for s in (10, 11) for j in range(3)],
    [('deep', s, 'daily') for s in range(6)],
]


def harvest(results, need, used):
    """한 (겹, 유물)의 자리들을 돌아가며, 지문이 겹치지 않는 후보를 목표 점수에 가까운 것부터 [need]개까지 모은다."""
    queues = [list(r['cands']) for r in results]
    out = []
    while len(out) < need and any(queues):
        for q in queues:
            while q:
                c = q.pop(0)
                if signature(c) in used: continue
                used.add(signature(c))
                out.append(c)
                break
            if len(out) >= need: break
    return out


def day_order(c):
    """하루 안의 순서: 섞기 판들을 점수 오름차순으로, 심화 판은 늘 마지막."""
    return (c['tier'] == 'deep', c['score'])


def assemble(pool, days):
    """pool[겹][유물] → 하루치 목록. 그 유물의 판이 떨어졌으면 그날 아직 안 쓴 유물 가운데 가장 많이 남은 쪽에서 가져온다."""
    relics = sorted(RELIC)
    out = []
    for d in range(days):
        day, seen = [], set()
        for s in range(len(STEPS)):
            r = relics[(3 * d + 2 * s) % len(relics)]
            if not pool[s][r] or r in seen:
                rest = [x for x in relics if x not in seen and pool[s][x]]
                if not rest: return out
                r = max(rest, key=lambda x: len(pool[s][x]))
            seen.add(r)
            day.append(pool[s][r].pop(0))
        day.sort(key=day_order)
        for k, c in enumerate(day): c.update(day=d, step=k, key=f'v2-daily-{d}-{k}')
        out.append(day)
    return out


def bake(days):
    relics = sorted(RELIC)
    jobs = [(r, tier, slot, salt) for s in range(len(STEPS)) for r in relics for tier, slot, salt in STEPS[s]]
    step_of = [s for s in range(len(STEPS)) for r in relics for _ in STEPS[s]]
    t0 = time.time()
    with Pool(10) as p: allres = p.map(make_one, jobs, chunksize=1)
    used = {signature(c) for f in glob.glob('out/v2relic*.json') for c in json.load(open(f))}
    need = -(-days // len(relics)) + 1  # 유물마다 하나씩 여유
    pool = [{r: [] for r in relics} for _ in STEPS]
    for s in range(len(STEPS)):
        for r in relics:
            res = [x for x, st in zip(allres, step_of) if st == s and x['relic'] == r]
            pool[s][r] = harvest(res, need, used)
    print(f'굽기 {time.time() - t0:.0f}s. 겹·유물별 판 수 (필요 {need - 1}):', flush=True)
    for s in range(len(STEPS)): print(f'  {s + 1}겹 ' + ' '.join(f'{len(pool[s][r]):2}' for r in relics), flush=True)
    out = assemble(pool, days)
    json.dump([c for day in out for c in day], open('out/v2daily.json', 'w'))
    print(f'{len(out)}일 ({sum(len(d) for d in out)}판)' + ('' if len(out) == days else f' — {days}일을 채우지 못함'), flush=True)
    for day in out:
        print(f"  {day[0]['day']:2}일 " + '  |  '.join(
            f"{c['relic']} {c['tier']:4} N={len(c['nodes']):2} E={len(c['edges']) + len(c['slots']):2} c={c['cuts']} l={c['links']} s={c['shells']} "
            f"L={len(c['launches'])} dens={c['dens']:.3f} {c['score']:5.2f}" for c in day), flush=True)


if __name__ == '__main__':
    os.makedirs('out', exist_ok=True)
    bake(int(sys.argv[1]) if len(sys.argv) > 1 else 56)
