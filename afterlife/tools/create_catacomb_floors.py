"""Original flat crypt paving, generated without game RNG or physical obstacles."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
W,H=640,360
OUT=Path(__file__).resolve().parents[1]/'assets/tiles'
def make(room):
 rng=np.random.default_rng(118223+room*157)
 low=Image.fromarray(rng.integers(0,256,(18,32),dtype=np.uint8)).resize((W,H),Image.Resampling.BICUBIC)
 grain=rng.normal(0,2,(H,W)); noise=(np.asarray(low,dtype=float)-128)*.06+grain
 base=np.empty((H,W,3),dtype=np.uint8)
 for i,c in enumerate((79,70,67)):base[:,:,i]=np.clip(c+noise,0,255)
 im=Image.fromarray(base,'RGB').convert('RGBA'); layer=Image.new('RGBA',(W,H));d=ImageDraw.Draw(layer)
 # Uneven narrow flagstones, never holes or raised collision geometry.
 y=-3
 while y<H:
  h=int(rng.integers(19,29));x=-int(rng.integers(8,50))
  while x<W:
   w=int(rng.integers(40,92));v=int(rng.integers(-9,10))
   d.rectangle((x+1,y+1,x+w-2,y+h-2),fill=(110+v,100+v,92+v,35),outline=(25,23,25,75),width=1)
   d.line((x+3,y+3,x+w-5,y+3),fill=(170,149,126,18))
   x+=w
  y+=h
 # Flat engraved memorial tablets vary with each specific room, not obstacles.
 def tablet(cx,cy,w,h):
  col=(170,151,125,55); x=cx-w//2;y=cy-h//2
  d.rectangle((x,y,x+w,y+h),fill=(40,33,34,55),outline=col,width=1)
  d.rectangle((x+4,y+4,x+w-4,y+h-4),outline=(165,148,128,40),width=1)
  d.line((cx,y+8,cx,y+h-8),fill=col,width=1)
  d.line((cx-6,cy-3,cx+6,cy-3),fill=col,width=1)
  for q in [-1,1]:
   for k in range(3):d.line((cx+q*10,cy-8+k*7,cx+q*(w//2-7),cy-8+k*7),fill=(170,150,125,29))
 if room==0:
  # Two ranks of memorials flank a broken central processional path.
  for cy in (63,297):
   for cx in (115,225,415,525):tablet(cx,cy,71,40)
  for y in (134,226):d.line((12,y,628,y),fill=(175,147,112,35),width=2)
 elif room==1:
  # Asymmetric ossuary: staggered burial rows and scattered worn inlays.
  for cy,xs in ((52,(80,190,300,410,520)),(291,(145,255,365,475,585))):
   for cx in xs:tablet(cx,cy,76,43)
  for x in (56,584):d.line((x,83,x,266),fill=(171,150,120,34),width=2)
 else:
  # Executioner's crypt, broad worn crossing slabs without a misleading ring.
  for cx in (74,155,485,566):
   for cy in (65,295):tablet(cx,cy,60,42)
  for x in (218,422):d.line((x,27,x,333),fill=(158,136,109,38),width=2)
  for y in (116,244):d.line((28,y,612,y),fill=(158,136,109,38),width=2)
 for _ in range(42):
  x=int(rng.integers(0,W));y=int(rng.integers(0,H));points=[(x,y)]
  for j in range(int(rng.integers(2,5))):x+=int(rng.integers(2,9));y+=int(rng.integers(-3,4));points.append((x,y))
  d.line(points,fill=(21,19,21,60),width=1)
 OUT.mkdir(parents=True,exist_ok=True)
 p=OUT/f'catacomb_floor_{room:02d}.png';Image.alpha_composite(im,layer).convert('RGB').save(p,optimize=True);print(p,p.stat().st_size)
if __name__=='__main__':
 for room in range(3):make(room)
