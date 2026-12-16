"""Original flat worn Citadel paving. No external art, game RNG, or false pits."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
W,H=640,360
OUT=Path(__file__).resolve().parents[1]/'assets/tiles'
def make(room):
 rng=np.random.default_rng(817231+room*217)
 macro=Image.fromarray(rng.integers(0,256,(10,19),dtype=np.uint8)).resize((W,H),Image.Resampling.BICUBIC)
 noise=(np.asarray(macro,dtype=float)-128)*.07+rng.normal(0,1.5,(H,W))
 base=np.empty((H,W,3),dtype=np.uint8)
 for i,c in enumerate((76,65,62)):base[:,:,i]=np.clip(c+noise,0,255)
 im=Image.fromarray(base,'RGB').convert('RGBA'); layer=Image.new('RGBA',(W,H));d=ImageDraw.Draw(layer)
 # Broad blocks are drawn as flush stone, not raised false obstacles.
 for y in range(-3,H,52):
  offset=(y//52%2)*68
  for x in range(-140+offset,W,136):
   d.rectangle((x+2,y+2,x+133,y+49),fill=(104,92,85,34),outline=(31,26,29,70),width=2)
   d.line((x+6,y+5,x+125,y+5),fill=(180,155,131,18),width=1)
 gold=(160,129,95,62); dim=(133,105,82,40)
 def crest(cx,cy,r):
  # Crown and open chevrons, inlaid in the floor rather than a glowing warning.
  d.line([(cx-r,cy+r//3),(cx-r,cy-r//2),(cx-r//2,cy),(cx,cy-r*.7),(cx+r//2,cy),(cx+r,cy-r//2),(cx+r,cy+r//3)],fill=gold,width=2)
  d.line((cx-r,cy+r//2,cx+r,cy+r//2),fill=gold,width=2)
  d.line((cx-r*.65,cy+r*.7,cx+r*.65,cy+r*.7),fill=dim,width=2)
 def seam(points):d.line(points,fill=(25,22,24,75),width=1)
 if room==9:
  # Processional route meets the old court, defined by worn lengthwise inlay.
  d.polygon([(15,142),(625,142),(625,218),(15,218)],fill=(79,43,45,72))
  for y in (145,151,209,215):d.line((18,y,622,y),fill=dim,width=2)
  crest(320,180,30)
  for x in (110,530):d.line((x-24,180,x,165,x+24,180,x,195,x-24,180),fill=dim,width=2)
 elif room==10:
  # An antechamber: interrupted red inlays and offset royal seals, open centre.
  for x in (100,540):
   d.polygon([(x-38,27),(x+38,27),(x+38,333),(x-38,333)],fill=(80,43,45,58))
   for t in (-33,33):d.line((x+t,30,x+t,330),fill=dim,width=2)
   crest(x,180,23)
  for y in (105,255):d.line((180,y,460,y),fill=dim,width=2)
  crest(320,180,22)
 else:
  # The throne hall faces north; the faded approach leads toward the throne.
  d.polygon([(265,16),(375,16),(375,344),(265,344)],fill=(85,43,46,78))
  for x in (271,278,362,369):d.line((x,18,x,342),fill=dim,width=2)
  for y in (88,180,272):crest(320,y,20)
  for x in (125,515):
   for y in (90,270):
    d.line((x-30,y,x,y-22,x+30,y,x,y+22,x-30,y),fill=dim,width=2)
 for _ in range(37):
  x=int(rng.integers(0,W));y=int(rng.integers(0,H));pts=[(x,y)]
  for j in range(int(rng.integers(2,6))):x+=int(rng.integers(2,8));y+=int(rng.integers(-4,5));pts.append((x,y))
  seam(pts)
 OUT.mkdir(parents=True,exist_ok=True);p=OUT/f'citadel_floor_{room:02d}.png'
 Image.alpha_composite(im,layer).convert('RGB').save(p,optimize=True);print(p,p.stat().st_size)
if __name__=='__main__':
 for room in (9,10,11):make(room)
