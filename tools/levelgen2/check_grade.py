"""등급(봉인 룬 최대치) 검사.  python3 check_grade.py  /  python3 check_grade.py report"""
import json, sys
import rs2
from rs2 import Node, Edge, Level, seal_solutions, grade_of, trick_ok

def base():
    return Level([Node(.5, .5, 'core'), Node(.22, .326), Node(.78, .326), Node(.5, .272), Node(.135, .609, 'curse'), Node(.865, .609, 'source')],
                 [Edge(0, 3), Edge(1, 3), Edge(2, 3), Edge(1, 4), Edge(2, 5), Edge(0, 1), Edge(0, 2)], sources=[5], core=0, need=2, cuts=1)

def selftest():
    lv = base()
    sols = seal_solutions(lv)
    assert [(s['count'], s['cuts']) for s in sols] == [(2, [1]), (3, [3])], sols
    g = grade_of(lv)
    assert (g['maxSeals'], g['minSeals'], g['full']['cuts']) == (3, 2, [3]), g
    assert trick_ok(lv, sols) is True          # 저주에 닿는 선 3을 끊는 풀이가 최대치
    # 재봉인: 깨졌다가 굴절로 다시 봉인된 룬(4)은 세지 않는다
    rs_ = Level([Node(.1, .5, 'source'), Node(.3, .5), Node(.6, .5, 'deflect'), Node(.3, .8, 'core'), Node(.45, .4)],
                [Edge(0, 1), Edge(1, 2), Edge(1, 3), Edge(1, 4), Edge(2, 4)], sources=[0], core=3, need=1)
    assert [s['count'] for s in seal_solutions(rs_)] == [1]
    # 정화: 봉인이 된 저주(2)는 깨져도 세지 않는다
    pu = Level([Node(.1, .5, 'source'), Node(.3, .5), Node(.5, .5, 'curse'), Node(.7, .5, 'core'), Node(.5, .2, 'purifier', path=[2])],
               [Edge(0, 1), Edge(1, 2), Edge(2, 3), Edge(4, 2)], sources=[0], core=3, need=1)
    assert [(s['count'], s['launches']) for s in seal_solutions(pu)] == [(1, [[4, 0]])]
    assert trick_ok(pu, seal_solutions(pu)) is None   # 끊기가 없는 판
    import bake2
    assert bake2.MIN_SEALS == 3
    bake2.TIER['deep']['time'] = 20      # 한 번의 호출(180초) 안에 끝나도록 줄인다
    bake2.TIER['learn']['time'] = 10
    r = bake2.make_one((1, 'deep', 0, 0))
    print('deep stats:', r['stats'])
    assert r['cands'], '심화 후보가 없다'
    for c in r['cands']:
        assert c['maxSeals'] > c['minSeals'] >= 0, c['maxSeals']
        assert sum(1 for n in c['nodes'] if n[2] == 'seal') >= 3
        lv = bake2.level_of(c)
        assert rs2.ok(lv, c['fullSet']['cuts'], c['fullSet']['links'], c['fullSet']['shells'], [tuple(x) for x in c['fullSet']['launches']])
    d = bake2.make_one((1, 'deep', 0, 'daily-x'))  # 오늘의 봉인 갈래: 등급 조건 없음
    assert all(c['maxSeals'] == 0 for c in d['cands'])
    m = bake2.make_one((2, 'learn', 0, 0))
    assert all(c['maxSeals'] == 0 and sum(1 for n in c['nodes'] if n[2] == 'seal') >= 3 for c in m['cands'])
    print('check_grade: ok')

def report():
    import bake2
    min_seals = getattr(bake2, 'MIN_SEALS', 3)
    bad, few = False, []
    for relic in range(1, 8):
        recs = json.load(open(f'out/v2relic{relic}.json'))
        for r in recs:
            ns = sum(1 for nd in r['nodes'] if nd[2] == 'seal')
            if ns < min_seals: few.append(f"{r['key']}({ns})")
        deep = [r for r in recs if r['tier'] == 'deep']
        cells, graded, varying, tricks = [], 0, 0, 0
        for r in deep:
            if 'maxSeals' in r:
                mx, mn, tr = r['maxSeals'], r.get('minSeals', r['maxSeals']), r.get('trick')
            else:
                g = grade_of(bake2.level_of(r))
                mx, mn, tr = (g['maxSeals'], g['minSeals'], g['trick']) if g else (0, 0, None)
            ns = sum(1 for nd in r['nodes'] if nd[2] == 'seal')
            cells.append(f'{mx}/{ns}')
            if mx > 0: graded += 1
            if mx > mn: varying += 1
            if tr: tricks += 1
        print(f'유물 {relic}: 심화 {len(deep)}판, 등급 판 {graded}, 개수가 달라지는 판 {varying}, 요령이 통하는 판 {tricks} | 최대/봉인 ' + ' '.join(cells))
        if varying != 6: bad = True
    daily = json.load(open('out/v2daily.json'))
    for r in daily:
        ns = sum(1 for nd in r['nodes'] if nd[2] == 'seal')
        if ns < min_seals: few.append(f"{r['key']}({ns})")
    print(f'봉인 룬 {min_seals}개 미만인 판 {len(few)}: ' + ', '.join(few))
    if few: bad = True
    if bad: sys.exit(1)

if __name__ == '__main__':
    report() if sys.argv[1:] == ['report'] else selftest()
