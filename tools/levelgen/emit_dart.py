"""out/relic*.json → campaign_data.dart (stdout 아님, 인자로 받은 경로에 쓴다).
   python3 emit_dart.py ../../lib/levels/campaign_data.dart"""
import json, glob, re, sys
from patterns import _ops

def orbits(r):
    """문양의 대칭군으로 룬·선의 궤도 번호를 다시 구한다 (힌트 2단계: 정답이 속한 대칭 자리들)."""
    m = re.match(r'([a-z]+)(\d+)', r['group']); ops = _ops(m.group(1), int(m.group(2)))
    pts = [(n[0], n[1]) for n in r['nodes']]
    def find(x, y):
        for i, (qx, qy) in enumerate(pts):
            if abs(x - qx) < 4e-3 and abs(y - qy) < 4e-3: return i
        raise ValueError('orbit image not found')
    perms = [[find(*f(*p)) for p in pts] for f in ops]
    norb = [-1] * len(pts); k = 0
    for i in range(len(pts)):
        if norb[i] < 0:
            for p in perms: norb[p[i]] = k
            k += 1
    key = {(min(e[0], e[1]), max(e[0], e[1])): j for j, e in enumerate(r['edges'])}
    eorb = [-1] * len(r['edges']); k = 0
    for j, e in enumerate(r['edges']):
        if eorb[j] < 0:
            for p in perms:
                t = key.get((min(p[e[0]], p[e[1]]), max(p[e[0]], p[e[1]])))
                if t is not None: eorb[t] = k
            k += 1
    return norb, eorb
TYPE = {'curse': 'RuneType.curse', 'shield': 'RuneType.shield', 'deflect': 'RuneType.deflect', 'warden': 'RuneType.warden', 'purifier': 'RuneType.purifier'}
PHASE = {'learn': 'Phase.learn', 'mix': 'Phase.mix', 'deep': 'Phase.deep'}
def node(n):
    x, y, t, hp = n[:4]
    path = n[4] if len(n) > 4 else []
    extra = ''
    if t != 'seal': extra += f', type: {TYPE[t]}'
    if hp != 1 and t == 'seal': extra += f', hp: {hp}'
    if path: extra += f', path: {list(path)}'
    return f'RuneNode({x!r}, {y!r}{extra})'
def edge(e):
    extra = ''
    if e[2]: extra += ', directed: true'
    if len(e) > 3 and e[3]: extra += ', cursed: true'
    return f'Edge({e[0]}, {e[1]}{extra})'
def main():
    out = ["""// GENERATED: tools/levelgen/emit_dart.py 가 만든 파일. 손으로 고치지 말 것.
    // 대칭 문양 생성 → C 솔버로 최소 해·풀이 밀도 계산 → Python 엔진으로 재생 검증한 판들이다.
    // ignore_for_file: lines_longer_than_80_chars
    import '../../core/v1/level.dart';

    /// 미리 구운 캠페인 판 하나.
    class BakedStage {
      final Phase phase;
      final Level level;

      /// 난이도 점수 (구간 안에서 오름차순) 와 풀이 밀도 (성공하는 조합의 비율. 낮을수록 생각이 필요).
      final double score, density;

      /// 문양의 대칭군 (예: dihedral5 = 5각 거울 대칭, cyclic4 = 4회전).
      final String pattern;

      /// 대칭 궤도 번호 (룬별·선별). 같은 번호끼리는 문양의 대칭으로 서로 겹치는 자리다.
      final List<int> nodeOrbit, edgeOrbit;

      /// 검증된 최소 해 (level.plan): 끊을 선, 보호막을 씌울 룬, 누를 룬 순서.
      List<int> get cutSet => level.plan!.cuts;
      List<int> get shellSet => level.plan!.shells;
      List<int> get tapOrder => level.plan!.taps;

      const BakedStage({
        required this.phase,
        required this.level,
        required this.score,
        required this.density,
        required this.pattern,
        required this.nodeOrbit,
        required this.edgeOrbit,
      });
    }

    """]
    total = 0
    # 앞면: relic{n}.json. 단, 정화 유물(7)의 앞면은 erode7.json 이고 7에는 뒷면이 없다.
    front = sorted(glob.glob('out/relic[0-9].json') + glob.glob('out/relic[0-9][0-9].json'))
    front = [f for f in front if not re.search(r'relic7\.json$', f)] + (['out/erode7.json'] if glob.glob('out/erode7.json') else [])
    back = [f for f in sorted(glob.glob('out/erode[0-9].json') + glob.glob('out/erode[0-9][0-9].json')) if not f.endswith('erode7.json')]
    for name, files in (('bakedStages', front), ('erodedStages', back)):
        files = sorted(files, key=lambda f: int(re.findall(r'\d+', f)[-1]))
        out.append(f'/// {"앞면(봉인)" if name == "bakedStages" else "뒷면(침식): 같은 문양에 붉은 선과 정화 룬을 얹은 판"}. 유물 id → 판 목록.')
        out.append(f'const {name} = <int, List<BakedStage>>{{')
        for f in files:
            relic = int(re.findall(r'\d+', f)[-1])
            out.append(f'  {relic}: [')
            for r in json.load(open(f)):
                total += 1
                hint = []
                if r.get('launches'): hint.append(f"launch: {r['launches'][0]}")
                if r['shellSet']: hint.append(f"shell: {r['shellSet'][0]}")
                if r['cutSet']: hint.append(f"cut: {r['cutSet'][0]}")
                hint.append(f"tap: {r['tapOrder'][0]}")
                out.append('    BakedStage(')
                out.append(f"      phase: {PHASE[r['tier']]}, score: {r['score']:.2f}, density: {r['dens']:.4f}, pattern: '{r['group']}',")
                out.append('      level: Level(')
                out.append(f"        nodes: [{', '.join(node(n) for n in r['nodes'])}],")
                out.append(f"        edges: [{', '.join(edge(e) for e in r['edges'])}],")
                out.append(f"        taps: {r['taps']}, cuts: {r['cuts']}, shells: {r['shells']}, hint: Hint({', '.join(hint)}),")
                plan = ''
                if r['cutSet']: plan += f"cuts: {r['cutSet']}, "
                if r['shellSet']: plan += f"shells: {r['shellSet']}, "
                if r.get('launches'): plan += f"launches: {r['launches']}, "
                out.append(f"        plan: Plan({plan}taps: {r['tapOrder']}),")
                out.append('      ),')
                norb, eorb = orbits(r)
                out.append(f"      nodeOrbit: {norb}, edgeOrbit: {eorb},")
                out.append('    ),')
            out.append('  ],')
        out.append('};')
        out.append('')
    open(sys.argv[1], 'w').write('\n'.join(out) + '\n')
    print('wrote', total, 'stages')


if __name__ == '__main__':
    main()
