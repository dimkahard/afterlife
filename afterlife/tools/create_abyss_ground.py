"""Create three original 2.5D Abyss ground maps, no external assets.

These are visual-only maps over the same fixed flat combat geometry. Broad
fractures and basalt strata intentionally avoid red/bright attack-warning hues.
No game RNG or physics changes. Output size 640x360, one map per fixed room.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

W,H=640,360
OUT=Path(__file__).resolve().parents[1]/'assets/tiles'

def smooth_noise(rng,w,h):
    small=Image.fromarray(rng.integers(0,256,(h,w),dtype=np.uint8))
    return np.asarray(small.resize((W,H),Image.Resampling.BICUBIC),dtype=np.float32)/255-.5

def jagged(draw,points,width,dark,edge=None):
    if edge: draw.line([(x+1,y+1) for x,y in points],fill=edge,width=width+2,joint='curve')
    draw.line(points,fill=dark,width=width,joint='curve')

def make(room):
    rng=np.random.default_rng(81390+room*33)
    # Organic low-frequency and fine grain; no rectangular mortar grid.
    n=(smooth_noise(rng,11,7)*.52+smooth_noise(rng,27,16)*.26+
       smooth_noise(rng,76,44)*.14+smooth_noise(rng,180,110)*.08)
    yy,xx=np.mgrid[:H,:W]
    drift=np.sin((xx*.020+yy*.034)+2*np.sin(xx*.008))*1.6
    value=n*34+drift*1.4
    base=np.empty((H,W,3),dtype=np.uint8)
    for i,c in enumerate((44,52,65)):
        base[:,:,i]=np.clip(c+value*(.8 if i==0 else 1.0),0,255).astype('uint8')
    im=Image.fromarray(base,'RGB')
    # Irregular mineral plates: angular silhouettes, deliberately not a tile grid.
    layer=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(layer)
    for k in range(68):
        x=float(rng.uniform(-30,W+30));y=float(rng.uniform(-25,H+25))
        rx=float(rng.uniform(11,37));ry=float(rng.uniform(5,17))
        count=int(rng.integers(5,9));angles=np.linspace(0,2*np.pi,count,endpoint=False)
        points=[(int(x+np.cos(a)*rx*rng.uniform(.7,1.3)),int(y+np.sin(a)*ry*rng.uniform(.7,1.3))) for a in angles]
        tone=(rng.integers(-1,2))
        fill=(94,112,120,int(rng.integers(16,31))) if tone>=0 else (8,15,25,int(rng.integers(22,40)))
        d.polygon(points,fill=fill)
        d.line(points[:3],fill=(117,142,148,23),width=1)
    # Shallow striations follow long, uneven contours rather than stacked tiles.
    for k in range(34):
        y=float(rng.uniform(-35,H+25)); x0=float(rng.uniform(-140,0))
        points=[]
        for j in range(18):
            x=x0+j*50
            points.append((int(x),int(y+18*np.sin(x*.009+k*.7)+rng.uniform(-4,4))))
        d.line(points,fill=(105,132,138,int(rng.integers(10,20))),width=int(rng.integers(1,3)))
    # Broken fissures: dark not glowing, narrow, and not gameplay obstacles.
    cracks=12 if room!=8 else 18
    for k in range(cracks):
        x=float(rng.uniform(-20,W+20)); y=float(rng.uniform(-5,H+5))
        length=int(rng.integers(36,115)); angle=float(rng.uniform(-.45,.45))
        direction=-1 if k%2 else 1
        pts=[(int(x),int(y))]
        for j in range(length//9):
            x+=direction*rng.uniform(5,12)
            y+=rng.uniform(-5,5)+angle*5
            pts.append((int(x),int(y)))
        jagged(d,pts,int(rng.integers(1,3)),(7,14,21,150),(128,161,159,55))
        if len(pts)>5:
            a=pts[len(pts)//2]
            branch=[a,(a[0]+direction*8,a[1]+11),(a[0]+direction*17,a[1]+17)]
            jagged(d,branch,1,(7,14,21,90))
    # Each arena gets a different large-scale footprint, not a repeated grid.
    if room==6:
        # An ancient diagonal mineral current, fractured by darker cuts.
        mineral=Image.new('RGBA',(W,H)); md=ImageDraw.Draw(mineral)
        md.polygon([(0,55),(42,66),(103,86),(165,120),(238,137),(294,157),(377,179),(435,209),(496,231),(578,267),(640,304),(640,344),(579,315),(504,280),(448,267),(366,229),(303,217),(226,188),(151,178),(102,149),(41,128),(0,111)],fill=(68,122,125,31))
        mineral=mineral.filter(ImageFilter.GaussianBlur(11))
        layer=Image.alpha_composite(layer,mineral)
        d=ImageDraw.Draw(layer)
        for pts in [[(2,90),(47,105),(92,125),(115,133)],[(190,159),(225,171),(261,183)],[(325,198),(359,208),(397,222)],[(493,266),(534,280),(574,301)]]:
            d.line(pts,fill=(122,170,164,32),width=1)
    elif room==7:
        # Split stone shelf, offset from the main path; irregular border only.
        d.polygon([(0,0),(640,0),(640,68),(548,87),(445,75),(361,89),(270,77),(156,96),(61,77),(0,88)],fill=(74,94,100,24))
        d.line([(0,88),(61,77),(156,96),(270,77),(361,89),(445,75),(548,87),(640,68)],fill=(8,15,23,100),width=3)
    else:
        # Beast den: radiating scars, subtle desaturated tones, never a hazard.
        center=(395,182)
        for a in np.linspace(0,2*np.pi,13,endpoint=False):
            c=np.cos(a);s=np.sin(a);pts=[]
            for radius in (65,90,125,160,210,260,330):
                pts.append((int(center[0]+c*radius+rng.uniform(-8,8)),int(center[1]+s*radius*.63+rng.uniform(-6,6))))
            jagged(d,pts,2,(7,13,20,85),(109,132,130,18))
    im=Image.alpha_composite(im.convert('RGBA'),layer).convert('RGB')
    # Fine chips are low contrast and sparse so sprites and warning rings stand out.
    d=ImageDraw.Draw(im)
    for i in range(180):
        x=int(rng.integers(0,W));y=int(rng.integers(0,H));r=int(rng.integers(1,3))
        c=tuple(int(v) for v in np.clip(np.asarray(im.getpixel((x,y)))+rng.integers(-7,8),0,255))
        d.line((x,y,x+r,y-1),fill=c,width=1)
    OUT.mkdir(parents=True,exist_ok=True)
    path=OUT/f'abyss_bedrock_{room:02}.png'
    im.save(path,optimize=True)
    print(path, path.stat().st_size)

if __name__=='__main__':
    for room in (6,7,8):make(room)
