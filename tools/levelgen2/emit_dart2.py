"""out/v2relic*.json + out/v2daily.json + hand2.py → Dart 데이터.
   python3 emit_dart2.py ../../lib/levels/v2
   → campaign_data.dart (구운 앞면), daily_data.dart (오늘의 봉인), hand_levels.dart (1단계 손 판, 6단계에서 도입 판으로 다시 쓴다)"""
import glob, json, os, sys
from rs2 import solve
from hand2 import HAND

PHASE = {'learn': 'Phase.learn', 'mix': 'Phase.mix', 'deep': 'Phase.deep'}
HEADER = """// GENERATED: tools/levelgen2/emit_dart2.py 가 만든 파일. 손으로 고치지 말 것.
// ignore_for_file: lines_longer_than_80_chars
"""


def node(n):
    x, y, t, hp = n[:4]
    path = n[4] if len(n) > 4 else []
    extra = ''
    if t != 'seal': extra += f', type: RuneType.{t}'
    if hp != 1 and t == 'seal': extra += f', hp: {hp}'
    if path: extra += f', path: {list(path)}'
    return f'RuneNode({x!r}, {y!r}{extra})'


def edge(e):
    extra = ''
    if e[2]: extra += ', directed: true'
    if len(e) > 3 and e[3]: extra += ', cursed: true'
    return f'Edge({e[0]}, {e[1]}{extra})'


def level(nodes, edges, slots, sources, core, need, cuts, links, shells, plan=None, lesson=None, indent='      '):
    out = [f'{indent}nodes: [{", ".join(node(n) for n in nodes)}],',
           f'{indent}edges: [{", ".join(edge(e) for e in edges)}],']
    if slots: out.append(f'{indent}slots: [{", ".join(f"LinkSlot({a}, {b})" for a, b in slots)}],')
    out.append(f'{indent}sources: {list(sources)}, core: {core}, need: {need}, cuts: {cuts}, links: {links}, shells: {shells},')
    if plan:
        cs, ls, ss, lo = plan
        parts = [f'{k}: {v}' for k, v in (('cuts', cs), ('links', ls), ('shells', ss), ('launches', lo)) if v]
        out.append(f'{indent}plan: Plan({", ".join(parts)}),')
    if lesson: out.append(f"{indent}lesson: '{lesson}',")
    return '\n'.join(out)


def baked(r, index, indent='  '):
    """구운 판 하나 → BakedStage(...) 리터럴. 등급 판(maxSeals > 0)의 plan 은 최대치 풀이(fullSet), 그 밖의 판은 최소 해."""
    mx = r.get('maxSeals', 0)
    if mx > 0:
        f = r['fullSet']
        plan = (f['cuts'], f['links'], f['shells'], [v for p in f['launches'] for v in p])
    else:
        plan = (r['cutSet'], r['linkSet'], r['shellSet'], [v for p in r['launches'] for v in p])
    lv = level(r['nodes'], r['edges'], r['slots'], r['sources'], r['core'], r['need'], r['cuts'], r['links'], r['shells'],
               plan, indent=indent + '    ')
    grade = f"\n{indent}  maxSeals: {mx}," if mx > 0 else ''
    return f"""{indent}BakedStage(
{indent}  chapterId: {r['relic']},
{indent}  phase: {PHASE[r['tier']]},
{indent}  index: {index},
{indent}  score: {r['score']:.3f},
{indent}  density: {r['dens']:.4f},
{indent}  pattern: '{r['group']}',
{indent}  nodeOrbit: {r['norb']},
{indent}  lineOrbit: {r['eorb'] + r['sorb']},{grade}
{indent}  level: Level(
{lv}
{indent}  ),
{indent}),"""


def campaign(path):
    out = [HEADER + """import '../../core/v2/level.dart';

/// 미리 구운 V2 캠페인 판 하나 (앞면).
class BakedStage {
  final int chapterId;
  final Phase phase;

  /// 구간 안 순서 (점수 오름차순).
  final int index;
  final Level level;

  /// 난이도 점수와 풀이 밀도 (예산 크기의 준비 조합 중 풀리는 비율. 낮을수록 생각이 필요).
  final double score, density;

  /// 문양의 대칭군 (예: dihedral5 = 5각 거울 대칭, cyclic4 = 4회전).
  final String pattern;

  /// 대칭 궤도 번호. 룬별, 선별(처음 선 뒤에 점선 자리). 같은 번호끼리는 대칭으로 서로 겹치는 자리 (힌트 2단계).
  final List<int> nodeOrbit, lineOrbit;

  /// 이 판에서 깰 수 있는 봉인 룬의 최대치. 0이면 등급이 없는 판. 등급 판의 level.plan 은 최대치 풀이다.
  final int maxSeals;

  const BakedStage({
    required this.chapterId,
    required this.phase,
    required this.index,
    required this.level,
    required this.score,
    required this.density,
    required this.pattern,
    required this.nodeOrbit,
    required this.lineOrbit,
    this.maxSeals = 0,
  });
}

const bakedStages = <BakedStage>["""]
    files = sorted(glob.glob('out/v2relic*.json'), key=lambda f: int(f.split('relic')[1].split('.')[0]))
    count = 0
    for f in files:
        idx = {}
        for r in json.load(open(f)):
            i = idx[r['tier']] = idx.get(r['tier'], -1) + 1
            out.append(baked(r, i))
            count += 1
    out.append('];\n')
    open(os.path.join(path, 'campaign_data.dart'), 'w').write('\n'.join(out))
    return count


def daily(path):
    """오늘의 봉인: out/v2daily.json (daily2.py) → daily_data.dart. 하루치씩 묶는다."""
    out = [HEADER + """import '../../core/v2/level.dart';
import 'campaign_data.dart';

/// 오늘의 봉인(데일리)에 쓰는 미리 구운 판. 하루치 = 세 판(섞기 둘을 점수 오름차순으로, 심화는 마지막), 날짜 번호로 하루치를 고른다 (lib/levels/daily.dart).
/// chapterId 는 그 판의 규칙 구성을 빌려 온 유물, index 는 하루 안 순서.
const dailyDays = <List<BakedStage>>["""]
    days = {}
    for r in json.load(open('out/v2daily.json')): days.setdefault(r['day'], []).append(r)
    for d in sorted(days):
        out.append('  [')
        out += [baked(r, r['step'], indent='    ') for r in sorted(days[d], key=lambda r: r['step'])]
        out.append('  ],')
    out.append('];\n')
    open(os.path.join(path, 'daily_data.dart'), 'w').write('\n'.join(out))
    return len(days), sum(len(v) for v in days.values())


def hand(path):
    """도입 판: hand2.py 의 손 판(lesson 이 있는 것) + intro2.py 가 찾은 판(out/intro.json). 개념 id 순서대로."""
    out = [HEADER + """import '../../core/v2/level.dart';

/// 유물 도입 판. 앞은 손으로 만든 판(tools/levelgen2/hand2.py), 뒤는 작은 문양에서 찾은 판(intro2.py).
/// 캠페인은 유물의 개념 id(lesson) 목록 순서대로, 같은 개념 안에서는 이 목록 순서대로 쓴다.
/// 예산(끊기·잇기·껍데기)은 최소 해. 준비 동작이 없는 판은 해방만 해 보는 시연 판이다.
const handLevelsV2 = <Level>["""]
    n = 0
    for lv in HAND:
        if not lv.lesson: continue
        r = solve(lv)
        nodes = [[o.x, o.y, o.type, o.hp, o.path] for o in lv.nodes]
        edges = [[e.a, e.b, int(e.directed), int(e.cursed)] for e in lv.edges]
        out.append(f"""  // {lv.name}: {lv.note}
  Level(
{level(nodes, edges, lv.slots, lv.sources, lv.core, lv.need, len(r['cuts']), len(r['links']), len(r['shells']), lesson=lv.lesson, indent='    ')}
  ),""")
        n += 1
    for r in (json.load(open('out/intro.json')) if os.path.exists('out/intro.json') else []):
        lv = level(r['nodes'], r['edges'], r['slots'], r['sources'], r['core'], r['need'], r['cuts'], r['links'], r['shells'],
                   (r['cutSet'], r['linkSet'], r['shellSet'], [v for p in r['launches'] for v in p]), lesson=r['lesson'], indent='    ')
        out.append(f"""  // {r['lesson']} (intro2.py, {r['group']}, 밀도 {r['dens']:.2f})
  Level(
{lv}
  ),""")
        n += 1
    out.append('];\n')
    open(os.path.join(path, 'hand_levels.dart'), 'w').write('\n'.join(out))
    return n


if __name__ == '__main__':
    dst = sys.argv[1]
    os.makedirs(dst, exist_ok=True)
    print(f'campaign_data.dart: {campaign(dst)}판, hand_levels.dart: {hand(dst)}판')
    if os.path.exists('out/v2daily.json'):
        nd, nb = daily(dst)
        print(f'daily_data.dart: {nd}일 {nb}판')
