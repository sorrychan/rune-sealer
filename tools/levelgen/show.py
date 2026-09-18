import json,sys
from rs import Node,Edge,Level
from preview import sheet
for n in sys.argv[1:]:
    items=[]
    for r in json.load(open(f'out/relic{n}.json')):
        lv=Level([Node(x,y,t,hp) for x,y,t,hp in r['nodes']],[Edge(a,b,bool(d)) for a,b,d in r['edges']])
        items.append((lv,f"{r['tier']} {r['group']} t{r['taps']} c{r['cuts']} s{r['shells']} d={r['dens']:.3f} tap={r['tapOrder']}"))
    sheet(items,6,300,f'out/relic{n}.png')
