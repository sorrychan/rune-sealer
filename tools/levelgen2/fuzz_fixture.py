"""Dart 엔진·솔버 대조용 무작위 판 고정 자료: python3 fuzz_fixture.py [판 수] → ../../test/v2/fixtures/fuzz.json

모든 룬 종류(통로·저주·방패·굴절·수호·정화·흐르는 선·붉은 선·점선 자리)가 섞인 작은 무작위 판마다
① 무준비 해방, ② 무작위 준비 조합 몇 개의 결과(핵이 받은 힘, 실패 여부), ③ 최소 해와 밀도를 Python 엔진으로 적어 둔다.
test/v2/fuzz_test.dart 가 같은 판을 Dart 엔진으로 돌려 비교한다.
"""
import json, os, random, sys
from rs2 import play, solve, density, cut_candidates, shell_targets, launch_options
from cmp2 import random_level


def outcome(lv, cuts=(), links=(), shells=(), launches=()):
    w = play(lv, cuts, links, shells, launches)
    if w is None: return None
    return dict(got=w.got, failed=w.failed, solved=w.solved)


def main(n):
    rng = random.Random(11)
    out = []
    while len(out) < n:
        lv, max_shells = random_level(rng)
        cc, tg, lo = cut_candidates(lv), shell_targets(lv), launch_options(lv)
        preps = []
        for _ in range(6):
            cuts = sorted(rng.sample(cc, min(len(cc), rng.randint(0, 3))))
            links = sorted(rng.sample(range(len(lv.slots)), min(len(lv.slots), rng.randint(0, 2))))
            shells = sorted(rng.choice(tg) for _ in range(rng.randint(0, max_shells))) if tg else []
            launches = rng.choice(lo)
            o = outcome(lv, cuts, links, shells, launches)
            if o is not None: preps.append(dict(cuts=cuts, links=links, shells=shells, launches=[v for p in launches for v in p], **o))
        r = solve(lv, 3, 2, max_shells)
        sol = None
        if r:
            g, t = density(lv, len(r['cuts']), len(r['links']), len(r['shells']))
            sol = dict(cuts=r['cuts'], links=r['links'], shells=r['shells'], launches=[v for p in r['launches'] for v in p], good=g, total=t)
        out.append(dict(
            nodes=[[o.x, o.y, o.type, o.hp, o.shield, o.path] for o in lv.nodes],
            edges=[[e.a, e.b, int(e.directed), int(e.cursed)] for e in lv.edges],
            slots=[list(s) for s in lv.slots], sources=lv.sources, core=lv.core, need=lv.need, maxShells=max_shells,
            bare=outcome(lv), preps=preps, solution=sol))
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../test/v2/fixtures/fuzz.json')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    json.dump(out, open(path, 'w'))
    print(f'{len(out)}판 (해 있음 {sum(1 for x in out if x["solution"])}, 준비 조합 {sum(len(x["preps"]) for x in out)}) → {os.path.normpath(path)}')


if __name__ == '__main__':
    main(int(sys.argv[1]) if len(sys.argv) > 1 else 300)
