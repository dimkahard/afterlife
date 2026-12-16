"""Original pixel-art weapon overlays; each uses a distinct silhouette."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
out=Path(__file__).resolve().parent.parent/'assets/sprites/weapons'
for name in ('broken_blade','reaper','twin_daggers','abyssal_staff'):
 im=Image.new('RGBA',(32,32)); d=ImageDraw.Draw(im)
 steel=(178,187,201,255); light=(230,228,214,255); dark=(61,65,76,255); leather=(115,77,54,255); gold=(176,137,76,255)
 if name=='broken_blade':
  d.line([(6,27),(13,20)],fill=leather,width=3);d.ellipse((4,25,8,29),fill=gold)
  d.line([(9,17),(16,24)],fill=gold,width=3)
  d.polygon([(12,19),(20,10),(23,10),(23,7),(27,4),(26,12),(16,22)],fill=steel)
  d.line([(14,19),(21,12),(22,12)],fill=light,width=1); d.line([(17,19),(24,12)],fill=dark,width=1)
 elif name=='reaper':
  d.line([(5,28),(23,5)],fill=(89,66,55,255),width=3)
  d.line([(6,27),(23,5)],fill=(152,116,84,255),width=1)
  d.polygon([(22,4),(18,2),(12,2),(7,4),(4,9),(10,7),(15,7),(20,10),(24,8)],fill=(133,141,160,255))
  d.line([(4,9),(7,4),(12,2),(18,2),(22,4)],fill=light,width=1)
  d.line([(15,14),(19,16)],fill=gold,width=2)
 elif name=='twin_daggers':
  for dx,dy in ((0,0),(7,3)):
   d.line([(5+dx,26+dy),(11+dx,20+dy)],fill=leather,width=2)
   d.line([(8+dx,18+dy),(13+dx,23+dy)],fill=gold,width=2)
   d.polygon([(10+dx,19+dy),(17+dx,10+dy),(21+dx,7+dy),(18+dx,14+dy),(13+dx,22+dy)],fill=steel)
   d.line([(11+dx,19+dy),(20+dx,8+dy)],fill=light,width=1)
 else:
  d.line([(5,28),(23,6)],fill=(82,67,99,255),width=4)
  d.line([(5,27),(22,6)],fill=(162,143,169,255),width=1)
  d.ellipse((18,0,29,11),fill=(62,105,130,255),outline=gold,width=1)
  d.ellipse((20,2,27,9),fill=(85,201,223,255))
  d.ellipse((21,3,24,6),fill=(230,255,249,255))
  d.line([(11,18),(15,21)],fill=gold,width=2)
 a=im.getchannel('A'); edge=a.filter(ImageFilter.MaxFilter(3)); outline=Image.new('RGBA',im.size,(8,7,13,255));outline.putalpha(edge); outline.alpha_composite(im)
 outline.save(out/f'icon_{name}.png')
