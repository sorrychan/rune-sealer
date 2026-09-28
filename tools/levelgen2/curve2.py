"""구운 앞면의 난이도 곡선·개념 순서 검사: python3 curve2.py [유물번호...]

- 구간(익히기·섞기·심화) 안에서 점수 오름차순, 구간 안 최대 상승폭
- 새 유물의 익히기 첫 판이 앞 유물의 섞기 끝보다 쉬운가, 심화가 본편보다 어려운가
- 아직 배우지 않은 규칙이 나오지 않는가 (개념 → 처음 가르치는 유물)
- 구간별 need·준비 동작·밀도 분포, 예산 안 단순 전략(저주 격리·여러 경로)으로 풀리는 판 수
"""
import json, statistics as st, sys
from rs2 import SEAL, CONDUIT, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER

TAUGHT = dict(curse=1, ring=1, link=2, conduit=2, dir=3, shield=4, deflect=5, shell=6, purify=7)
NAME = {1: 'I', 2: 'II', 3: 'III', 4: 'IV', 5: 'V', 6: 'VI', 7: 'VII'}


def concepts(r):
    c = set()
    for x, y, t, hp, path in r['nodes']:
        if t == CURSE: c.add('curse')
        if t == SEAL and hp > 1: c.add('ring')
        if t == CONDUIT: c.add('conduit')
        if t == SHIELD: c.add('shield')
        if t == DEFLECT: c.add('deflect')
        if t == WARDEN: c.add('shell')
        if t == PURIFIER: c.add('purify')
    if r['slots']: c.add('link')
    if any(d for a, b, d, cu in r['edges']): c.add('dir')
    if any(cu for a, b, d, cu in r['edges']): c.add('purify')
    return c


def main(relics):
    prev_mix_end = None
    problems = []
    print(f"{'유물':4} {'구간':5} {'판':>2}  {'점수':11} {'최대상승':>6}  {'밀도 중앙':>8}  need      준비 동작(끊기/잇기/껍데기/정화)  격리 경로")
    for n in relics:
        rs = json.load(open(f'out/v2relic{n}.json'))
        main_scores = []
        for tier in ('learn', 'mix', 'deep'):
            t = [r for r in rs if r['tier'] == tier]
            if not t: continue
            sc = [r['score'] for r in t]
            rise = max([b - a for a, b in zip(sc, sc[1:])] or [0])
            if sc != sorted(sc): problems.append(f'{NAME[n]} {tier}: 점수가 오름차순이 아님')
            if tier != 'deep': main_scores += sc
            needs = sorted(r['need'] for r in t)
            moves = [f"{r['cuts']}{r['links']}{r['shells']}{len(r['launches'])}" for r in t]
            iso = sum(r['metrics']['isolateBudget'] for r in t)
            pth = sum(r['metrics']['pathsBudget'] for r in t)
            print(f"{NAME[n]:4} {tier:5} {len(t):2}  {sc[0]:4.1f}~{sc[-1]:4.1f}  {rise:6.2f}  {st.median(r['dens'] for r in t):8.3f}  "
                  f"{','.join(map(str, needs)):9} {' '.join(moves)}  {iso:2} {pth:2}")
            for r in t:
                bad = [c for c in concepts(r) if TAUGHT[c] > n]
                if bad: problems.append(f"{r['key']}: 아직 배우지 않은 규칙 {bad}")
            if tier == 'learn' and prev_mix_end is not None and sc[0] >= prev_mix_end:
                problems.append(f'{NAME[n]} 익히기 첫 판({sc[0]:.2f})이 앞 유물 섞기 끝({prev_mix_end:.2f})보다 쉽지 않음')
            if tier == 'mix': prev_mix_end = sc[-1]
            if tier == 'deep' and main_scores and st.mean(sc) <= st.mean(main_scores):
                problems.append(f'{NAME[n]} 심화가 본편보다 어렵지 않음')
    print()
    print('문제 없음' if not problems else '\n'.join(problems))


if __name__ == '__main__':
    main([int(a) for a in sys.argv[1:]] or list(range(1, 8)))
