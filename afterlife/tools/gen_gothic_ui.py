"""Small original nine-slice UI textures and weapon silhouettes, no external assets."""
from PIL import Image,ImageDraw
from pathlib import Path
out=Path(__file__).resolve().parent.parent/'assets'
for state in ('idle','hover','pressed','disabled'):
 im=Image.new('RGBA',(256,64));d=ImageDraw.Draw(im)
 gold={'idle':(139,117,84,145),'hover':(230,197,139,245),'pressed':(246,213,156,255),'disabled':(105,98,90,65)}[state]
 fill={'idle':(13,13,21,175),'hover':(48,37,30,224),'pressed':(70,51,36,235),'disabled':(12,12,18,105)}[state]
 pts=[(0,32),(10,20),(10,8),(29,8),(35,3),(221,3),(227,8),(245,8),(245,20),(255,32),(245,44),(245,56),(227,56),(221,61),(35,61),(29,56),(10,56),(10,44)]
 d.polygon(pts,fill=fill);d.line(pts+[pts[0]],fill=gold,width=1)
 d.line([(14,31),(22,22),(22,12),(34,12),(38,8)],fill=gold,width=1)
 d.line([(241,31),(233,22),(233,12),(221,12),(217,8)],fill=gold,width=1)
 d.line([(14,33),(22,42),(22,52),(34,52),(38,56)],fill=gold,width=1)
 d.line([(241,33),(233,42),(233,52),(221,52),(217,56)],fill=gold,width=1)
 for x in (30,225):
  d.polygon([(x,26),(x+4,32),(x,38),(x-4,32)],outline=gold)
 d.line([(42,7),(214,7)],fill=(gold[0],gold[1],gold[2],int(gold[3]*0.35)))
 im.save(out/f'ui/gothic_button_{state}.png')
