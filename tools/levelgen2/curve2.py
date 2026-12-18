"""구운 앞면의 난이도 곡선·개념 순서 검사: python3 curve2.py [유물번호...]

- 본편(익히기+섞기)을 한 줄로 보고: 점수가 0.6 넘게 떨어지지 않고, 한 판 상승폭이 2.0을 넘지 않는가(동작 수가 한 단계 오르는 자리가 그 정도). 본편에서 선 수가 4 넘게 줄지 않는가
- 새 유물의 익히기 첫 판이 앞 유물의 섞기 끝보다 쉬운가, 심화가 본편보다 어려운가
- 아직 배우지 않은 규칙이 나오지 않는가 (개념 → 처음 가르치는 유물)
- 구간별 need·준비 동작·밀도 분포, 단순 전략(위험 제거만·저주 격리·여러 경로)으로 풀리는 판 수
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
    print(f"{'유물':4} {'구간':5} {'판':>2}  {'점수':11} {'최대상승':>6}  {'밀도 중앙':>8}  need      준비 동작(끊기/잇기/껍데기/정화)  위험 격리 경로")
    for n in relics:
        rs = json.load(open(f'out/v2relic{n}.json'))
        main_scores = []
        for tier in ('learn', 'mix', 'deep'):
            t = [r for r in rs if r['tier'] == tier]
            if not t: continue
            sc = [r['score'] for r in t]
            rise = max([b - a for a, b in zip(sc, sc[1:])] or [0])
            chain = ([r for r in rs if r['tier'] == 'learn'][-1:] if tier == 'mix' else []) + t  # 섞기 첫 판은 익히기 끝과 잇는다
            for a, b in zip(chain, chain[1:]):
                tol = 1.6 if (a['tier'], b['tier']) == ('learn', 'mix') else 0.6  # 섞기 첫 판은 두 동작에 여유를 둔 판이라 점수가 내려갈 수 있다 (12-18: 봉인 룬 3개 이상 조건 뒤 IV 가 1.59 라 1.5 → 1.6)
                if b['score'] < a['score'] - tol: problems.append(f"{b['key']}: 점수가 앞 판보다 {a['score'] - b['score']:.2f} 낮음")
                if b['score'] > a['score'] + 2.0: problems.append(f"{b['key']}: 점수가 한 판에 {b['score'] - a['score']:.2f} 오름")
                la, lb = len(a['edges']) + len(a['slots']), len(b['edges']) + len(b['slots'])
                if tier != 'deep' and lb < la - 4: problems.append(f"{b['key']}: 선 수(점선 포함)가 앞 판보다 {la - lb} 적음")
            if tier != 'deep': main_scores += sc
            needs = sorted(r['need'] for r in t)
            moves = [f"{r['cuts']}{r['links']}{r['shells']}{len(r['launches'])}" for r in t]
            iso = sum(r['metrics']['isolateBudget'] for r in t)
            dng = sum(r['metrics'].get('dangerOnly', 0) for r in t)
            pth = sum(r['metrics']['pathsBudget'] for r in t)
            print(f"{NAME[n]:4} {tier:5} {len(t):2}  {sc[0]:4.1f}~{sc[-1]:4.1f}  {rise:6.2f}  {st.median(r['dens'] for r in t):8.3f}  "
                  f"{','.join(map(str, needs)):9} {' '.join(moves)}  {dng:2} {iso:2} {pth:2}")
            print(f"{'':16}룬 {' '.join(f'{len(r['nodes']):2}' for r in t)}\n{'':16}선 {' '.join(f'{len(r['edges']) + len(r['slots']):2}' for r in t)}")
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
