"""캠페인 스펙 (lib/levels/campaign.dart 와 같은 값·같은 계산). python3 camp.py 로 전 판 생성·지표 출력."""
import time, sys
from rs import *

C, SH, DF, WD = [CURSE], [SHIELD], [DEFLECT], [WARDEN]
CS = [CURSE, SHIELD]
N_LEARN, N_MIX, N_TRIAL = 8, 8, 3

def ramp(n, i, lo, hi): return lo + (hi - lo) * i / (n - 1)

def spec(n0, n1, m0, m1, center, half, p, off):
    p = dict(p); off = p.pop('off', off)
    d = dict(minNodes=n0, maxNodes=n1, minMoves=m0, maxMoves=m1, minScore=center - half + off, maxScore=center + half + off,
             specials=[], hp2=0, hp3=0, dir=0, minCuts=0, minRings=0, minSeals=4, cutCap=3, shellCap=0, minShells=0)
    d.update(p); d['specials'] = [list(x) for x in d['specials']]
    return d

def chapter_specs(ch):
    """ch: dict(off, nodeOff, learn, learnLate, mix, mixLate, finale) — 각 값은 spec 덮어쓰기 dict."""
    off, no = ch.get('off', 0), ch.get('nodeOff', 0)
    out = []
    for i in range(N_LEARN):
        n0 = 5 + no + (i * 2) // N_LEARN
        p = ch['learnLate'] if i >= N_LEARN - 2 else ch['learn']
        out.append(('learn', i, spec(n0, n0 + 1, 2, 3, ramp(N_LEARN, i, 2.75, 5.0), 0.5, p, off)))
    for i in range(N_MIX):
        n0 = min(7, 6 + no + (i * 2) // N_MIX)
        p = ch['mixLate'] if i >= N_MIX // 2 else ch['mix']
        out.append(('mix', i, spec(n0, min(8, n0 + 1), 3, 4, ramp(N_MIX, i, 5.25, 7.0), 0.5, p, off)))
    out.append(('fin', 0, spec(7, 8, 4, 5, 8.25, 0.75, ch['finale'], off * 2)))  # finale의 off 덮어쓰기가 있으면 그 값이 쓰인다
    for i in range(N_TRIAL):
        out.append(('trial', i, spec(7, 8, 3, 5, ramp(N_TRIAL, i, 7.5, 8.0), 0.75, ch['finale'], off * 2)))
    return out

CH = {
 1: dict(off=-0.5, learn=dict(hp2=.35), learnLate=dict(hp2=.4), mix=dict(hp2=.4, hp3=.1, minRings=1), mixLate=dict(hp2=.4, hp3=.12, minRings=1),
         finale=dict(hp2=.4, hp3=.15, minRings=1)),
 2: dict(learn=dict(specials=[C], minCuts=1), learnLate=dict(specials=[C], minCuts=2),
         mix=dict(specials=[C], hp2=.3, minCuts=1, minRings=1), mixLate=dict(specials=[C, C], hp2=.35, minCuts=1, minRings=1),
         finale=dict(specials=[C, C], hp2=.35, hp3=.08, minCuts=2, minRings=1)),
 3: dict(learn=dict(specials=[C], dir=.5), learnLate=dict(specials=[C], dir=.5),
         mix=dict(specials=[C], hp2=.3, dir=.4, minRings=1), mixLate=dict(specials=[C, C], hp2=.3, dir=.4, minRings=1),
         finale=dict(specials=[C, C], hp2=.35, hp3=.08, dir=.4, minCuts=1, minRings=1)),
 4: dict(learn=dict(specials=[SH]), learnLate=dict(specials=[SH, SH]),
         mix=dict(specials=[SH], hp2=.3, minRings=1), mixLate=dict(specials=[SH, C], hp2=.3, dir=.3, minRings=1),
         finale=dict(specials=[SH, C], hp2=.35, hp3=.08, dir=.3, minCuts=1, minRings=1)),
 5: dict(learn=dict(specials=[DF]), learnLate=dict(specials=[DF]),
         mix=dict(specials=[DF], hp2=.3, minRings=1), mixLate=dict(specials=[DF, CS], hp2=.3, dir=.25, minRings=1),
         finale=dict(specials=[DF, CS], hp2=.35, hp3=.08, dir=.25, minCuts=1, minRings=1)),
 6: dict(off=0.5, nodeOff=1,
         learn=dict(specials=[WD, C], cutCap=0, shellCap=1, minShells=1),
         learnLate=dict(specials=[WD, C, C], cutCap=0, shellCap=2, minShells=2, off=1.0),
         mix=dict(specials=[WD, C, C], hp2=.25, cutCap=1, shellCap=1, minShells=1, minRings=1, off=1.0),
         mixLate=dict(specials=[WD, C, CS], hp2=.3, cutCap=1, shellCap=2, minShells=1, minRings=1, off=1.0),
         finale=dict(specials=[WD, C, CS], hp2=.3, hp3=.08, dir=.25, cutCap=1, shellCap=2, minShells=2, minRings=1, off=1.0)),
}

if __name__ == '__main__':
    only = [int(a) for a in sys.argv[1:]] or list(CH)
    for ch in only:
        for ph, i, sp in chapter_specs(CH[ch]):
            t = time.time(); lv = None
            for v in range(40):
                lv = generate_from_spec(f'c{ch}-{ph}-{i}/{v}', sp)
                if lv: break
            if not lv: print(ch, ph, i, 'FAIL', f'win={sp["minScore"]:.2f}-{sp["maxScore"]:.2f}', round(time.time() - t, 1)); continue
            print(ch, ph, i, f'v={v} att={lv.attempt} n={len(lv.nodes)} t={lv.taps} c={lv.cuts} s={lv.shells} sp={[o.type[:2] for o in lv.nodes if not o.is_seal]} D={difficulty(lv):.2f} {time.time()-t:.1f}s', flush=True)
