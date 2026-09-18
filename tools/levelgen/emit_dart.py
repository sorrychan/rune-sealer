"""out/relic*.json → campaign_data.dart (stdout 아님, 인자로 받은 경로에 쓴다).
   python3 emit_dart.py ../../lib/levels/campaign_data.dart"""
import json, glob, re, sys
TYPE = {'curse': 'RuneType.curse', 'shield': 'RuneType.shield', 'deflect': 'RuneType.deflect', 'warden': 'RuneType.warden'}
PHASE = {'learn': 'Phase.learn', 'mix': 'Phase.mix', 'deep': 'Phase.deep'}
def node(n):
    x, y, t, hp = n
    extra = ''
    if t != 'seal': extra += f', type: {TYPE[t]}'
    if hp != 1: extra += f', hp: {hp}'
    return f'RuneNode({x!r}, {y!r}{extra})'
def edge(e): return f'Edge({e[0]}, {e[1]}, directed: true)' if e[2] else f'Edge({e[0]}, {e[1]})'
out = ["""// GENERATED: tools/levelgen/emit_dart.py 가 만든 파일. 손으로 고치지 말 것.
// 대칭 문양 생성 → C 솔버로 최소 해·풀이 밀도 계산 → Python 엔진으로 재생 검증한 판들이다.
// ignore_for_file: lines_longer_than_80_chars
import '../core/level.dart';

/// 미리 구운 캠페인 판 하나.
class BakedStage {
  final Phase phase;
  final Level level;

  /// 난이도 점수 (구간 안에서 오름차순) 와 풀이 밀도 (성공하는 조합의 비율. 낮을수록 생각이 필요).
  final double score, density;

  /// 문양의 대칭군 (예: dihedral5 = 5각 거울 대칭, cyclic4 = 4회전).
  final String pattern;

  /// 검증된 최소 해: 끊을 선, 보호막을 씌울 룬, 누를 룬 순서.
  final List<int> cutSet, shellSet, tapOrder;

  const BakedStage({
    required this.phase,
    required this.level,
    required this.score,
    required this.density,
    required this.pattern,
    this.cutSet = const [],
    this.shellSet = const [],
    required this.tapOrder,
  });
}

const bakedStages = <int, List<BakedStage>>{"""]
files = sorted(glob.glob('out/relic*.json'), key=lambda f: int(re.findall(r'\d+', f)[-1]))
total = 0
for f in files:
    relic = int(re.findall(r'\d+', f)[-1])
    out.append(f'  {relic}: [')
    for r in json.load(open(f)):
        total += 1
        hint = []
        if r['shellSet']: hint.append(f"shell: {r['shellSet'][0]}")
        if r['cutSet']: hint.append(f"cut: {r['cutSet'][0]}")
        hint.append(f"tap: {r['tapOrder'][0]}")
        out.append('    BakedStage(')
        out.append(f"      phase: {PHASE[r['tier']]}, score: {r['score']:.2f}, density: {r['dens']:.4f}, pattern: '{r['group']}',")
        out.append('      level: Level(')
        out.append(f"        nodes: [{', '.join(node(n) for n in r['nodes'])}],")
        out.append(f"        edges: [{', '.join(edge(e) for e in r['edges'])}],")
        out.append(f"        taps: {r['taps']}, cuts: {r['cuts']}, shells: {r['shells']}, hint: Hint({', '.join(hint)}),")
        out.append('      ),')
        extra = ''
        if r['cutSet']: extra += f"cutSet: {r['cutSet']}, "
        if r['shellSet']: extra += f"shellSet: {r['shellSet']}, "
        out.append(f"      {extra}tapOrder: {r['tapOrder']},")
        out.append('    ),')
    out.append('  ],')
out.append('};')
open(sys.argv[1], 'w').write('\n'.join(out) + '\n')
print('wrote', total, 'stages from', len(files), 'relics')
