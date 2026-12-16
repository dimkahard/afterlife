"""Original visual-only floor maps for the three fixed Forgotten Temple arenas.

No physical obstacles, red hazard markings, game RNG, or external art. Each
map is a full arena UV, so old fixed-room Echo recordings stay compatible.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
W,H=640,360
OUT=Path(__file__).resolve().parents[1]/'assets/tiles'

def noise(rng,w,h):
    x=Image.fromarray(rng.integers(0,256,(h,w),dtype=np.uint8))
    return np.asarray(x.resize((W,H),Image.Resampling.BICUBIC),dtype=np.float32)/255-.5

def medallion(draw,cx,cy,r,kind):
    # Geometric floor mosaic, a painted marking and not a raised obstacle.
    gold=(155,131,83,95);shadow=(32,44,41,125);stone=(115,128,110,55)
    def poly(rad,n=8,phase=np.pi/8):
        return [(int(cx+np.cos(phase+2*np.pi*i/n)*rad),int(cy+np.sin(phase+2*np.pi*i/n)*rad)) for i in range(n)]
    p=poly(r);draw.polygon(p,fill=(48,63,58,46),outline=gold,width=2)
    draw.line(poly(r-5)+[poly(r-5)[0]],fill=shadow,width=2)
    draw.line(poly(r-9)+[poly(r-9)[0]],fill=gold,width=1)
    if kind=='sun':
        for a in np.linspace(0,2*np.pi,12,endpoint=False):
            x,y=np.cos(a),np.sin(a)
            draw.polygon([(int(cx+x*r*.25),int(cy+y*r*.25)),
                          (int(cx+np.cos(a-.12)*r*.74),int(cy+np.sin(a-.12)*r*.74)),
                          (int(cx+x*r*.91),int(cy+y*r*.91)),
                          (int(cx+np.cos(a+.12)*r*.74),int(cy+np.sin(a+.12)*r*.74))],fill=stone)
        draw.ellipse((cx-r*.18,cy-r*.18,cx+r*.18,cy+r*.18),outline=gold,width=2)
    else:
        for angle in (0,np.pi/4):
            p=poly(r*.7,4,angle)
            draw.line(p+[p[0]],fill=gold,width=2)
        draw.polygon(poly(r*.17,4,0),fill=(145,124,80,65))

def make(room):
    rng=np.random.default_rng(731923+room*71)
    variation=noise(rng,9,5)*16+noise(rng,34,20)*8+noise(rng,150,90)*3
    base=np.empty((H,W,3),dtype=np.uint8)
    for i,c in enumerate((75,82,72)):
        base[:,:,i]=np.clip(c+variation*(.9 if i==0 else 1),0,255).astype('uint8')
    im=Image.fromarray(base,'RGB').convert('RGBA')
    layer=Image.new('RGBA',(W,H));d=ImageDraw.Draw(layer)
    # Wide, old flagstones: rectilinear in a built sanctuary, unlike Abyss rock.
    # Large varying bands are non-repeating across the arena.
    for y in range(0,H,45):
        d.line((0,y,W,y),fill=(24,34,31,85),width=2)
        offset=0 if (y//45)%2==0 else 57
        for x in range(offset,W,114):
            d.line((x,y+1,x,y+44),fill=(30,41,37,75),width=2)
            d.line((x+3,y+3,x+104,y+3),fill=(156,156,128,15),width=1)
    # Thin continuous bands; no boxes/pits, so walking remains visually honest.
    for y in (38,44,315,321):d.line((14,y,626,y),fill=(163,137,88,80),width=1)
    for x in (17,23,616,622):d.line((x,38,x,321),fill=(163,137,88,80),width=1)
    if room==3:
        # Long nave and sun-inlaid shrine, with a calm centre under characters.
        d.rectangle((32,137,608,223),fill=(44,60,53,45))
        for y in (136,143,217,224):d.line((32,y,608,y),fill=(171,145,92,80),width=1)
        medallion(d,320,180,61,'sun')
        for x in (105,535):medallion(d,x,180,34,'star')
    elif room==4:
        # Paired side chapels and a weathered central scripture seal.
        for x in (157,483):medallion(d,x,180,64,'star')
        d.rectangle((265,132,375,228),fill=(43,58,50,45),outline=(162,138,88,80),width=2)
        d.line((273,140,367,220),fill=(145,126,88,55),width=1)
        d.line((367,140,273,220),fill=(145,126,88,55),width=1)
    else:
        # Knight's duelling sanctuary: faded octagonal emblem, no false hazard.
        medallion(d,320,180,112,'star')
        for x in (113,527):medallion(d,x,180,30,'sun')
    # A few aged cracks and worn areas, subtle enough to keep warnings clear.
    for i in range(20):
        x=int(rng.integers(25,W-25));y=int(rng.integers(35,H-35))
        points=[(x,y)]
        for j in range(int(rng.integers(2,6))):
            x+=int(rng.integers(3,10));y+=int(rng.integers(-3,4));points.append((x,y))
        d.line(points,fill=(21,32,30,65),width=1)
    im=Image.alpha_composite(im,layer).convert('RGB')
    OUT.mkdir(parents=True,exist_ok=True)
    p=OUT/f'temple_mosaic_{room:02}.png'
    im.save(p,optimize=True)
    print(p,p.stat().st_size)
if __name__=='__main__':
    for r in (3,4,5):make(r)
