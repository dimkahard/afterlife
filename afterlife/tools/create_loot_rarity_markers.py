"""Original tiny colour-independent icon halos; the game applies rarity colour."""
from PIL import Image,ImageDraw,ImageFilter
from pathlib import Path
import math
OUT=Path(__file__).resolve().parents[1]/'assets/ui'
S=96; cx=cy=S//2
for rarity in ('common','magic','rare','legendary'):
 im=Image.new('RGBA',(S,S)); mask=Image.new('L',(S,S));d=ImageDraw.Draw(mask)
 if rarity=='common':d.ellipse((20,20,76,76),outline=120,width=2)
 else:
  pts=[(cx,15),(81,cy),(cx,81),(15,cy),(cx,15)]
  d.line(pts,fill=185 if rarity!='magic' else 145,width=2,joint='curve')
  if rarity in ('rare','legendary'):
   d.line([(cx,20),(76,cy),(cx,76),(20,cy),(cx,20)],fill=95,width=1,joint='curve')
  if rarity=='legendary':
   for a in range(0,360,45):
    a=math.radians(a);d.line((cx+math.cos(a)*35,cy+math.sin(a)*35,cx+math.cos(a)*43,cy+math.sin(a)*43),fill=175,width=2)
 glow=mask.filter(ImageFilter.GaussianBlur(5)).point(lambda x:min(90,int(x*.8)))
 layer=Image.new('RGBA',(S,S),(255,255,255,0));layer.putalpha(glow);im.alpha_composite(layer)
 layer=Image.new('RGBA',(S,S),(255,255,255,0));layer.putalpha(mask);im.alpha_composite(layer)
 path=OUT/f'loot_halo_{rarity}.png';im.save(path,optimize=True);print(path,path.stat().st_size)
