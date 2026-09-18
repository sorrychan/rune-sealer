import sys
from rs import *
from csolve import csolve
import camp
n=bad=0
for ch in (2,4,5,6):
    for ph,i,sp in camp.chapter_specs(camp.CH[ch])[:12]:
        lv=generate_from_spec(f'c{ch}-{ph}-{i}/0',sp)
        if not lv: continue
        cap=sp['shellCap']
        a=solve(lv,4,sp['cutCap'],10**7,cap); b=csolve(lv,4,sp['cutCap'],cap)
        n+=1
        if (a[0],a[1],a[2],a[3],a[4],a[5])!=(b['taps'],b['cuts'],b['cutSet'],b['tapOrder'],b['shellSet'],b['launches']): bad+=1; print('DIFF',ch,ph,i,a,b)
print('compared',n,'diff',bad)
