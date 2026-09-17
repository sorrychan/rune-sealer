import time,sys
from rs import *
def S(n0,n1,m0,m1,sp=(),hp2=0,hp3=0,d=0,mc=0,ms=4):
    return dict(minRings=0,minNodes=n0,maxNodes=n1,minMoves=m0,maxMoves=m1,specials=[list(x) for x in sp],hp2=hp2,hp3=hp3,dir=d,minCuts=mc,minSeals=ms)
C,SH,DF=[CURSE],[SHIELD],[DEFLECT]
CH={
1:dict(learn=[S(4,5,2,2,hp2=.3),S(5,5,2,2,hp2=.3),S(5,6,2,3,hp2=.35),S(5,6,2,3,hp2=.4),S(6,6,3,3,hp2=.4)],
       mix=[S(6,7,3,3,hp2=.4,hp3=.08),S(6,7,3,3,hp2=.4,hp3=.1),S(7,7,3,4,hp2=.4,hp3=.12),S(7,8,3,4,hp2=.4,hp3=.12)],
       fin=S(7,8,4,4,hp2=.4,hp3=.15)),
2:dict(learn=[S(5,5,2,2,[C],mc=1),S(5,6,2,2,[C],mc=1),S(5,6,2,3,[C],mc=1),S(6,6,2,3,[C],mc=1),S(6,7,3,3,[C,C],mc=1)],
       mix=[S(6,6,3,3,[C],hp2=.3,mc=1),S(6,7,3,3,[C],hp2=.35,mc=1),S(6,7,3,4,[C,C],hp2=.3,mc=1),S(7,7,3,4,[C,C],hp2=.35,mc=1)],
       fin=S(7,8,4,5,[C,C],hp2=.35,hp3=.08,mc=2)),
3:dict(learn=[S(5,5,2,2,[C],d=.5),S(5,6,2,2,[C],d=.5),S(5,6,2,3,[C],d=.5),S(6,6,2,3,[C],d=.5),S(6,7,3,3,[C],d=.5)],
       mix=[S(6,6,3,3,[C],hp2=.3,d=.4),S(6,7,3,3,[C],hp2=.3,d=.4),S(6,7,3,4,[C,C],hp2=.3,d=.4),S(7,7,3,4,[C,C],hp2=.35,d=.4)],
       fin=S(7,8,4,5,[C,C],hp2=.35,hp3=.08,d=.4,mc=1)),
4:dict(learn=[S(5,5,2,2,[SH]),S(5,6,2,2,[SH]),S(5,6,2,3,[SH]),S(6,6,2,3,[SH]),S(6,7,3,3,[SH,SH])],
       mix=[S(6,6,3,3,[SH],hp2=.3),S(6,7,3,3,[SH,C],hp2=.25),S(6,7,3,4,[SH,C],hp2=.3,d=.3),S(7,7,3,4,[SH,C],hp2=.3,d=.3)],
       fin=S(7,8,4,5,[SH,C],hp2=.35,hp3=.08,d=.3,mc=1)),
5:dict(learn=[S(5,5,2,2,[DF]),S(5,6,2,2,[DF]),S(5,6,2,3,[DF]),S(6,6,2,3,[DF]),S(6,7,3,3,[DF])],
       mix=[S(6,6,3,3,[DF],hp2=.3),S(6,7,3,3,[DF,C],hp2=.25),S(6,7,3,4,[DF,[CURSE,SHIELD]],hp2=.3,d=.25),S(7,7,3,4,[DF,[CURSE,SHIELD]],hp2=.3,d=.25)],
       fin=S(7,8,4,5,[DF,[CURSE,SHIELD]],hp2=.35,hp3=.08,d=.25,mc=1)),
}
def score(lv):
    n=lv.nodes
    return lv.taps+lv.cuts+0.5*max(0,len(n)-5)+sum(not o.is_seal for o in n)+0.5*sum(o.hp-1 for o in n if o.is_seal)+0.25*min(4,sum(e.directed for e in lv.edges))
LEARN=[(2.5,3.25),(3,3.75),(3.5,4.25),(4,4.75),(4.5,5.5)]
MIX=[(5,5.75),(5.5,6.5),(6,7),(6.5,7.5)]
for ch,d in CH.items():
    off=-0.5 if ch==1 else 0
    for sp,(a,b) in zip(d['learn'],LEARN): sp['minScore'],sp['maxScore']=a+off,b+off
    for sp,(a,b) in zip(d['mix'],MIX): sp['minScore'],sp['maxScore']=a+off,b+off; sp['minRings']=1
    d['fin']['minScore'],d['fin']['maxScore']=7.5+off*2,9+off*2; d['fin']['minRings']=1
if __name__=='__main__':
  for ch,d in CH.items():
    for ph in ('learn','mix','fin'):
        specs=d[ph] if ph!='fin' else [d[ph]]
        for i,sp in enumerate(specs):
            t=time.time(); lv=None
            for v in range(40):
                lv=generate_from_spec(f'c{ch}-{ph}-{i}/{v}',sp)
                if lv: break
            if not lv: print(ch,ph,i,'FAIL',round(time.time()-t,1)); continue
            print(ch,ph,i,f'v={v} att={lv.attempt} n={len(lv.nodes)} t={lv.taps} c={lv.cuts} sp={[o.type for o in lv.nodes if not o.is_seal]} hp={sum(o.hp-1 for o in lv.nodes)} dir={sum(e.directed for e in lv.edges)} D={score(lv):.2f} {time.time()-t:.1f}s')
