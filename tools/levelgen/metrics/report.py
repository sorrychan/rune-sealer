"""compare.json → 유물별 표(마크다운). python3 -m metrics report [compare.json] [--main deg]

A = 지금 규칙, B = 핵 규칙을 II에만(II는 C, 나머지는 A), C = 핵 규칙을 모든 유물에.
본 표의 C 는 --main 의 필요 수(기본 deg). 다른 필요 수와 핵 놓는 방식은 가정 표에 따로 낸다.
"""
import collections, json, os, statistics

ROMAN = {1: 'I', 2: 'II', 3: 'III', 4: 'IV', 5: 'V', 6: 'VI', 7: 'VII'}
LONE = ('lone', 'lone_ring')


def agg(vs):
    """한 묶음(같은 조건의 판들)의 지표. vs = 판별 결과 dict 목록(풀리지 않은 판 포함)."""
    sol = [v for v in vs if v.get('solvable', True)]
    n = len(vs)
    if not sol:
        return dict(n=n, sol=0)
    g1 = collections.Counter(c for v in sol for c in v['g1_classes'])
    gt = sum(g1.values())
    return dict(
        n=n, sol=len(sol),
        g1=sum(v['g1_ok'] for v in sol) / len(sol), g2=sum(v['g2_ok'] for v in sol) / len(sol),
        dens=statistics.median(v['dens'] for v in sol), K=statistics.mean(v['K'] for v in sol),
        prep=statistics.mean(v['prep'] for v in sol), score=statistics.mean(v['score'] for v in sol),
        k1=sum(v['K'] == 1 for v in sol), lone=sum(g1[c] for c in LONE) / gt if gt else 0,
        lone_lv=sum(any(c in LONE for c in v['g1_classes']) for v in sol),
        unique=sum(v['unique'] for v in sol), left=statistics.mean(v['seals_left'] for v in sol),
    )


def cell(a, key, fmt):
    if not a.get('sol'):
        return '-'
    return fmt(a[key])


COLS = [
    ('풀림', lambda a: f"{a['sol']}/{a['n']}" if a else '-', None),
    ('G1 성공', 'g1', lambda x: f'{x:.0%}'),
    ('G2 성공', 'g2', lambda x: f'{x:.0%}'),
    ('밀도(중앙)', 'dens', lambda x: f'{x:.3f}'),
    ('최소 탭', 'K', lambda x: f'{x:.1f}'),
    ('탭 1번 판', 'k1', lambda x: f'{x}'),
    ('준비 동작', 'prep', lambda x: f'{x:.1f}'),
    ('점수', 'score', lambda x: f'{x:.1f}'),
    ('G1 외톨이 탭', 'lone', lambda x: f'{x:.0%}'),
]


def row(label, conds):
    cells = [label]
    for title, key, fmt in COLS:
        parts = []
        for a in conds:
            if callable(key):
                parts.append(key(a))
            else:
                parts.append(cell(a, key, fmt))
        cells.append(' / '.join(parts))
    return '| ' + ' | '.join(cells) + ' |'


def cmd_report(argv):
    path = os.path.join(os.path.dirname(__file__), 'out', 'compare.json')
    main = 'deg'
    rest = list(argv)
    if '--main' in rest:
        j = rest.index('--main')
        main = rest[j + 1]
        del rest[j:j + 2]
    if rest:
        path = rest[0]
    data = json.load(open(path))
    res = data['results']
    ck = f'C{main}'
    B = lambda x: x[ck] if x['relic'] == 2 else x['A']  # noqa: E731

    print(f'표본 {len(res)}판 (앞면 유물마다 {data["options"]["per"]}판, 뒷면 유물마다 {data["options"]["back"]}판). 칸 = A / C (C = 핵 필요 수 {main})\n')
    print('| 유물 | ' + ' | '.join(t for t, _, _ in COLS) + ' |')
    print('|' + '---|' * (len(COLS) + 1))
    for relic in range(1, 8):
        xs = [x for x in res if x['face'] == 'front' and x['relic'] == relic]
        print(row(f'{ROMAN[relic]} 앞면', [agg([x['A'] for x in xs]), agg([x[ck] for x in xs])]))
    xs = [x for x in res if x['face'] == 'back']
    print(row('뒷면 I~VI', [agg([x['A'] for x in xs]), agg([x[ck] for x in xs])]))
    print(row('**전체**', [agg([x['A'] for x in res]), agg([x[ck] for x in res])]))
    print()
    print('전체를 A / B / C 로 (B = II만 핵 규칙):\n')
    print('| 조건 | ' + ' | '.join(t for t, _, _ in COLS) + ' |')
    print('|' + '---|' * (len(COLS) + 1))
    for label, pick in (('A 지금 규칙', lambda x: x['A']), ('B II만 핵', B), (f'C 모두 핵', lambda x: x[ck])):
        print(row(label, [agg([pick(x) for x in res])]))
    print()

    needs = [k for k in res[0] if k.startswith('C')]
    print('가정 영향 (전체 표본): 핵 필요 수 × 핵 놓는 방식\n')
    print('| 조건 | ' + ' | '.join(t for t, _, _ in COLS) + ' |')
    print('|' + '---|' * (len(COLS) + 1))
    for k in needs:
        print(row(f'{k} 전체', [agg([x[k] for x in res])]))
        for how in ('convert', 'add'):
            vs = [x[k] for x in res if x[k].get('how') == how]
            print(row(f'{k} · {how}', [agg(vs)]))
    print()

    print('이상치:\n')
    for k in needs:
        why = collections.Counter(x[k].get('why') for x in res if not x[k].get('solvable', True))
        uniq = [f"{x['file']}#{x['idx']}" for x in res if x[k].get('solvable', True) and x[k]['unique']]
        print(f"- {k}: 안 풀림 {dict(why)} · 해가 하나뿐 {len(uniq)} {uniq}")
    uniq = [f"{x['file']}#{x['idx']}" for x in res if x['A']['unique']]
    print(f"- A: 해가 하나뿐 {len(uniq)} {uniq}")
