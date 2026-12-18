"""solver2 (C) 호출 래퍼. 빌드: gcc -O2 -o solver2 solver2.c -lm"""
import os, subprocess
from rs2 import SEAL, SOURCE, CORE, CONDUIT, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER

TYPE = {SEAL: 0, SOURCE: 1, CORE: 2, CONDUIT: 3, CURSE: 4, SHIELD: 5, DEFLECT: 6, WARDEN: 7, PURIFIER: 8}
BIN = os.environ.get('RS_SOLVER') or os.path.join(os.path.dirname(os.path.abspath(__file__)), 'solver2')


def encode(lv, max_cuts, max_links, max_shells, budget):
    lines = [f'{len(lv.nodes)} {len(lv.edges)} {len(lv.slots)} {max_cuts} {max_links} {max_shells} {lv.need} {lv.core} {budget}',
             f'{len(lv.sources)} ' + ' '.join(map(str, lv.sources))]
    lines += [f'{o.x!r} {o.y!r} {TYPE[o.type]} {o.hp} {o.shield} {len(o.path)} ' + ' '.join(map(str, o.path)) for o in lv.nodes]
    lines += [f'{e.a} {e.b} {int(e.directed)} {int(e.cursed)}' for e in lv.edges]
    lines += [f'{a} {b}' for a, b in lv.slots]
    return '\n'.join(lines) + '\n'


def csolve(lv, max_cuts=4, max_links=2, max_shells=0, budget=10 ** 9, timeout=120):
    """반환: None 또는 dict(cuts, links, shells, launches, good, total, used) — rs2.solve 와 같은 꼴 + 밀도."""
    try:
        out = subprocess.run([BIN], input=encode(lv, max_cuts, max_links, max_shells, budget), capture_output=True, text=True, timeout=timeout).stdout.strip()
    except subprocess.TimeoutExpired:
        return None
    if not out.startswith('OK'): return None
    head, cs, ls, ss, lo = out.split('|')
    h = head.split()
    ints = lambda s: [int(v) for v in s.split()]
    lo = ints(lo)
    return dict(cuts=ints(cs), links=ints(ls), shells=ints(ss), launches=[[lo[j], lo[j + 1]] for j in range(0, len(lo), 2)],
                total_moves=int(h[1]) + int(h[2]) + int(h[3]), used=int(h[4]), good=int(h[5]), total=int(h[6]))
