"""Original 32px Grave Sabre overlay; no external art."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
im=Image.new('RGBA',(32,32)); d=ImageDraw.Draw(im)
d.line([(5,28),(12,21)],fill=(79,53,50,255),width=4)
d.ellipse((3,26,7,30),fill=(195,154,92,255))
d.line([(9,18),(15,24)],fill=(192,146,73,255),width=3)
d.polygon([(11,19),(14,16),(16,10),(21,5),(27,2),(25,8),(22,10),(19,16),(15,22)],fill=(115,174,162,255))
d.line([(13,18),(17,11),(22,6),(26,3)],fill=(223,247,224,255),width=1)
d.line([(15,20),(19,15),(22,10)],fill=(55,94,91,255),width=1)
d.point((13,20),fill=(121,230,202,255))
a=im.getchannel('A').filter(ImageFilter.MaxFilter(3))
outline=Image.new('RGBA',im.size,(8,7,13,255));outline.putalpha(a);outline.alpha_composite(im)
out=Path(__file__).resolve().parent.parent/'assets/sprites/weapons/icon_grave_sabre.png';outline.save(out)
