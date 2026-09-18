import subprocess, os
from rs import SEAL, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER
TYPE = {SEAL: 0, CURSE: 1, SHIELD: 2, DEFLECT: 3, WARDEN: 4, PURIFIER: 5}
BIN = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'solver')

def csolve(lv, max_taps, max_cuts, max_shells=0, budget=10**9, timeout=120):
    """반환: None 또는 dict(taps,cuts,shells,cutSet,tapOrder,shellSet,ok,total)"""
    lines = [f'{len(lv.nodes)} {len(lv.edges)} {max_taps} {max_cuts} {max_shells} {budget}']
    lines += [f'{o.x!r} {o.y!r} {TYPE[o.type]} {o.hp} {o.shield} {len(o.path)} ' + ' '.join(str(v) for v in o.path) for o in lv.nodes]
    lines += [f'{e.a} {e.b} {1 if e.directed else 0} {1 if e.cursed else 0}' for e in lv.edges]
    try:
        out = subprocess.run([BIN], input='\n'.join(lines) + '\n', capture_output=True, text=True, timeout=timeout).stdout.strip()
    except subprocess.TimeoutExpired:
        return None
    if not out.startswith('OK'): return None
    head, cs, to, ss, ls = out.split('|')
    h = head.split()
    ints = lambda s: [int(v) for v in s.split()]
    return dict(taps=int(h[1]), cuts=int(h[2]), shells=int(h[3]), used=int(h[4]), ok=int(h[5]), total=int(h[6]), pok=int(h[7]), ptot=int(h[8]),
                cutSet=ints(cs), tapOrder=ints(to), shellSet=ints(ss), launches=ints(ls))
