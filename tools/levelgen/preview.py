import math
from PIL import Image, ImageDraw
from rs import SEAL, CURSE, SHIELD, DEFLECT, WARDEN
COL = {SEAL: (217,174,95), CURSE: (212,72,92), SHIELD: (212,72,92), DEFLECT: (169,135,240), WARDEN: (207,214,228)}
def draw_level(lv, size=300, label=''):
    im = Image.new('RGB', (size, size), (21,17,31)); d = ImageDraw.Draw(im)
    P = lambda o: (o.x*size, o.y*size)
    for e in lv.edges:
        a, b = P(lv.nodes[e.a]), P(lv.nodes[e.b])
        d.line([a, b], fill=(127,212,232) if e.directed else (120,100,70), width=2)
        if e.directed:
            mx, my = a[0]+(b[0]-a[0])*0.6, a[1]+(b[1]-a[1])*0.6
            an = math.atan2(b[1]-a[1], b[0]-a[0])
            for s in (2.6, -2.6):
                d.line([(mx, my), (mx+9*math.cos(an+s), my+9*math.sin(an+s))], fill=(127,212,232), width=2)
    R = size*0.06*0.7
    for i, o in enumerate(lv.nodes):
        x, y = P(o); c = COL[o.type]
        d.ellipse([x-R, y-R, x+R, y+R], fill=(29,22,8), outline=c, width=2)
        for k in range(1, o.hp if o.is_seal else 1):
            rr = R*(1+k*0.32); d.ellipse([x-rr, y-rr, x+rr, y+rr], outline=c, width=1)
        if o.type == SHIELD: rr = R*1.4; d.ellipse([x-rr, y-rr, x+rr, y+rr], outline=(240,140,150), width=1)
        d.text((x-3, y-5), str(i), fill=(239,228,207))
    d.text((4, 4), label, fill=(239,228,207))
    return im
def sheet(items, cols=4, size=300, path='sheet.png'):
    rows = (len(items)+cols-1)//cols
    im = Image.new('RGB', (cols*size, rows*size), (0,0,0))
    for k, (lv, label) in enumerate(items): im.paste(draw_level(lv, size, label), ((k%cols)*size, (k//cols)*size))
    im.save(path)
