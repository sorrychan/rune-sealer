# 일일 검증 스크립트 (V2, 2026-10-02~)

사용자 Mac의 rune-sealer 폴더가 이 작업에 연결돼 있으면 device_bash에서 `$HOME/dc/`에 아래 두 파일을 만들고 `tools/levelgen2`에서 실행. 저장소는 고치지 않는다. (V2 엔진 `rs2.py` 그대로 사용, 7개 유물 + 데일리 168판 전체 스캔 ≈ 2.5분, 대부분 VI)

- `python3 $HOME/dc/an.py out/v2daily.json <날번호>` — 오늘 세 판: 해 목록, 밀도, 단순 전략, 해마다 깨진 룬/안 닿은 룬, 첫 수 후보
- `python3 $HOME/dc/scan.py out/<파일>.json` — 판마다 닿을 수 없는 룬, 바꿔도 해 집합이 같은 장식 요소(고리→1, 통로/방패→봉인, 방패→저주, 흐르는 선→보통), 잇기+저주선 끊기(+저주 껍데기)만으로 풀리는지(dangerLink). 결과는 `~/dc/scan_<파일>.json`
- 날번호 = (현지 날짜 − 2026-01-01).days, 판 = 날번호 mod 56 (`lib/levels/daily.dart`)
- 주의: 통로→봉인 무변화는 설계상 "통로는 모양만"이라 문제 아님. 배운 첫 3판(learn-0~2)은 dangerLink 허용 구간.

## an.py
```python
import sys, json, itertools, os
sys.path.insert(0, os.path.expanduser('~/mnt/rune-sealer/tools/levelgen2'))
from rs2 import *
from rs2 import _preps
from bake2 import level_of

def sols(lv, c, l, s):
    out=[]
    for lo in launch_options(lv):
        for cs, ls, ss in _preps(lv, c, l, s):
            if ok(lv, cs, ls, ss, lo): out.append((cs, ls, ss, tuple(map(tuple,lo))))
    return out

def trace(lv, cs, ls, ss, lo=()):
    w = World(lv)
    for p,j in lo: w.purify_at(p,j)
    for k in cs: w.cut_edge(k)
    for j in ls: w.link(j)
    for i in ss: w.add_shell(i)
    hits=[]
    oh=w._hit
    def h(i,v,via):
        hits.append((round(w.now,3), i, w.type_of(i), v, via)); oh(i,v,via)
    w._hit=h
    w.release(); w.run()
    return w, hits

def describe(r, name):
    lv = level_of(r)
    n = lv.nodes
    E = lv.all_edges
    print(f"\n### {name}: relic {r['relic']} {r['tier']} slot {r['slot']} N={len(n)} E={len(lv.edges)} slots={len(lv.slots)} need={lv.need} budget c{lv.cuts} l{lv.links} s{lv.shells} score {r['score']:.2f}")
    for i,o in enumerate(n):
        deg=[k for k,e in enumerate(E) if e.touches(i)]
        print(f"  n{i} {o.type}{' hp'+str(o.hp) if o.hp>1 else ''} lines={deg}")
    for k,e in enumerate(E):
        print(f"  e{k} {e.a}-{e.b}{' dir' if e.directed else ''}{' SLOT' if k>=len(lv.edges) else ''}")
    S = sols(lv, lv.cuts, lv.links, lv.shells)
    tot = sum(1 for lo in launch_options(lv) for _ in _preps(lv, lv.cuts, lv.links, lv.shells))
    print(f"  solutions {len(S)}/{tot} dens {len(S)/tot:.4f} (baked {r['good']}/{r['total']})")
    m = solve(lv, max_cuts=lv.cuts+1, max_links=lv.links+1, max_shells=lv.shells)
    print("  min solve:", m and {k:m[k] for k in ('cuts','links','shells','total')})
    print("  noprep", noprep_ok(lv), "isolate", isolate_ok(lv), "dangerOnly", danger_only_ok(lv), "paths", paths_ok(lv), "pathsBudget", paths_ok(lv, True))
    for sol in S:
        w,h = trace(lv,*sol)
        broken=[i for i in range(len(n)) if w.broken[i] and n[i].type=='seal']
        touched=sorted(set(x[1] for x in h))
        print(f"  SOL cuts={sol[0]} links={sol[1]} shells={sol[2]} got={w.got} broken={broken} untouched={[i for i in range(len(n)) if i not in touched and i not in lv.sources]} t_end={h[-1][0] if h else 0}")
    good_first=set()
    for sol in S:
        for k in sol[0]: good_first.add(('cut',k))
        for j in sol[1]: good_first.add(('link',j))
        for i in sol[2]: good_first.add(('shell',i))
    allc = [('cut',k) for k in cut_candidates(lv)] + [('link',j) for j in range(len(lv.slots))] + ([('shell',i) for i in shell_targets(lv)] if lv.shells else [])
    print(f"  first moves in some solution: {len(good_first)}/{len(allc)} -> {sorted(good_first)}")
    return lv, S

if __name__=='__main__':
    d=json.load(open(sys.argv[1]))
    day=int(sys.argv[2])
    for c in d:
        if c['day']==day: describe(c, c['key'])
```

## scan.py
```python
import sys, json, glob, os, time, copy
sys.path.insert(0, os.path.expanduser('~/mnt/rune-sealer/tools/levelgen2'))
from rs2 import *
from rs2 import _preps
from bake2 import level_of

def combos(lv):
    out=[]
    for lo in launch_options(lv):
        for cs, ls, ss in _preps(lv, lv.cuts, lv.links, lv.shells):
            out.append((cs,ls,ss,tuple(map(tuple,lo))))
    return out

def solset(lv, C):
    return frozenset(i for i,c in enumerate(C) if ok(lv,*c))

def reach(lv):
    # 기원에서 힘이 닿을 수 있는 룬 (점선 전부 이음, 끊기 무시, 힘을 내보내지 않는 룬에서 멈춤)
    n=lv.nodes; E=lv.all_edges; src=lv.sources[0]
    seen={src}; q=[src]
    while q:
        i=q.pop()
        if i!=src and n[i].type in NON_EMIT: continue
        for e in E:
            if not e.touches(i): continue
            if e.directed and e.a!=i: continue
            t=e.other(i)
            if t in seen or n[t].is_inert: continue
            seen.add(t); q.append(t)
    return seen

def danger_link_ok(lv):
    import itertools
    n=lv.nodes
    dl=[k for k in cut_candidates(lv) if n[lv.edges[k].a].curse_like or n[lv.edges[k].b].curse_like]
    cs=[i for i,o in enumerate(n) if o.curse_like]
    for nl in range(0, lv.links+1):
      for ls in itertools.combinations(range(len(lv.slots)), nl):
        for nc in range(0, min(lv.cuts,len(dl))+1):
          for c in itertools.combinations(dl,nc):
            for ns in range(0, min(lv.shells,len(cs))+1):
              for s in itertools.combinations_with_replacement(cs,ns):
                if ok(lv,list(c),list(ls),list(s)): return True
    return False

def analyze(r):
    lv=level_of(r); n=lv.nodes
    C=combos(lv)
    S=solset(lv,C)
    res=dict(key=r.get('key') or f"r{r['relic']}-{r['tier']}-{r['slot']}", relic=r['relic'], tier=r['tier'], N=len(n), good=len(S), total=len(C),
             moves=lv.cuts+lv.links+lv.shells+len(r['launches']))
    R=reach(lv)
    res['unreach']=[f"n{i}:{o.type}{'' if o.hp==1 else 'hp'+str(o.hp)}" for i,o in enumerate(n) if i not in R and not o.is_inert and o.type!='core']
    deco=[]
    for i,o in enumerate(n):
        variants=[]
        if o.hp>1: variants.append(('hp1', lambda x: setattr(x,'hp',1)))
        if o.type in ('shield','deflect','conduit') : variants.append(('->seal', lambda x: setattr(x,'type','seal')))
        if o.type=='shield': variants.append(('->curse', lambda x: setattr(x,'type','curse')))
        for name,f in variants:
            lv2=copy.deepcopy(lv); f(lv2.nodes[i])
            if solset(lv2,C)==S: deco.append(f"n{i}:{o.type}{'hp'+str(o.hp) if o.hp>1 else ''}{name}")
    for k,e in enumerate(lv.edges):
        if e.directed:
            lv2=copy.deepcopy(lv); lv2.edges[k].directed=False
            if solset(lv2,C)==S: deco.append(f"e{k}:dir")
    res['deco']=deco
    res['dangerLink']=danger_link_ok(lv) if (lv.links or lv.shells) else danger_only_ok(lv)
    return res

if __name__=='__main__':
    files=sys.argv[1:]
    rows=[]
    t0=time.time()
    for f in files:
        for r in json.load(open(f)):
            rows.append(analyze(r))
    json.dump(rows, open(os.path.expanduser('~/dc/scan_'+os.path.basename(files[0])),'w'))
    print(len(rows), f"{time.time()-t0:.0f}s")
```
