"""Deterministic original stone floor textures, 32x32 logical pixels."""
from PIL import Image, ImageDraw
import random
from pathlib import Path
out=Path(__file__).resolve().parent.parent/'assets/tiles'
palettes={'catacombs':(58,57,65),'temple':(68,69,69),'abyss':(45,40,57),'citadel':(64,57,61),'void':(47,45,58)}
for theme, base in palettes.items():
 for variant in range(6):
  rnd=random.Random(114+variant*97+sum(map(ord,theme)))
  im=Image.new('RGBA',(32,32)); d=ImageDraw.Draw(im)
  def col(offset): return tuple(max(0,min(255,c+offset)) for c in base)+(255,)
  d.rectangle((0,0,31,31),fill=col(-13))
  # Broad staggered slabs: strong seams, restrained wear and a bevel.
  for y0,y1,off in [(1,15,(variant*5)%13-6),(17,31,(variant*9)%17-8)]:
   seams=([0,15,32] if off<0 else [0,8+off,32])
   for j in range(2):
    x0,x1=seams[j]+1,seams[j+1]-1
    d.rectangle((x0,y0,x1,y1-1),fill=col(rnd.randint(-5,4)))
    d.line((x0,y0,x1,y0),fill=col(8)); d.line((x0,y0,x0,y1-2),fill=col(3))
    d.line((x0+1,y1-1,x1,y1-1),fill=col(-8))
   for _ in range(6):
    x,y=rnd.randrange(2,30),rnd.randrange(y0+2,y1-1)
    d.point((x,y),fill=col(rnd.choice([-6,-3,5])))
  if variant:
   x,y=rnd.randrange(8,23),rnd.randrange(5,13)
   d.line([(x,y),(x+2,y+2),(x+1,y+4),(x+4,y+6)],fill=col(-17),width=1)
  # Sparse, restrained material identity; readable combat overlays come first.
  if theme=='catacombs':
   # Pale mineral chips and dark damp, not bright scattered icons.
   for j in range(7):
    x,y=rnd.randrange(3,29),rnd.randrange(3,29)
    d.line((x,y,x+rnd.randrange(1,4),y),fill=col(rnd.choice([-12,6,10])))
   if variant in (1,4):
    d.line([(21,19),(19,21),(20,23),(17,26)],fill=(41,39,45,255))
  elif theme=='temple':
   # Oxidised seams and quiet turquoise-green patina.
   for j in range(5):
    x,y=rnd.randrange(3,28),rnd.randrange(3,29)
    d.point((x,y),fill=(65,88,82,255))
    if j%2==0: d.line((x,y,x+2,y),fill=(61,80,75,255))
   if variant in (2,5):
    d.line([(5,20),(8,19),(10,20),(13,19)],fill=(83,97,87,255))
  elif theme=='abyss':
   # Purple fissures sink into stone; no red/orange telegraph-like marks.
   for j in range(5):
    x,y=rnd.randrange(3,28),rnd.randrange(3,29)
    d.point((x,y),fill=(65,53,80,255))
   if variant in (1,3,5):
    d.line([(11,19),(13,21),(12,23),(16,25)],fill=(74,56,92,255))
    d.point((13,22),fill=(96,70,111,255))
  elif theme=='citadel':
   # Ash, shallow scratches and old brass catches in the mortar.
   for j in range(6):
    x,y=rnd.randrange(3,28),rnd.randrange(3,29)
    d.line((x,y,x+1,y),fill=rnd.choice([(74,62,59,255),(52,44,47,255),(83,72,62,255)]))
   if variant in (2,4):
    d.line((21,20,25,20),fill=(107,88,65,255))
  im.save(out/f'{theme}_stone{variant}.png')
