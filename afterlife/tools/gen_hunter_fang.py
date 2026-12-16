"""Original 32px hooked knife, palette and silhouette specific to the hunter."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
im=Image.new('RGBA',(32,32));d=ImageDraw.Draw(im)
d.line([(5,27),(12,21)],fill=(81,52,42,255),width=4)
d.ellipse((3,25,8,30),fill=(129,86,49,255))
d.line([(8,18),(14,24)],fill=(178,127,66,255),width=2)
d.polygon([(11,19),(16,15),(19,8),(23,4),(28,2),(25,7),(24,13),(21,17),(15,22)],fill=(135,144,137,255))
d.line([(12,19),(18,13),(21,7),(27,3)],fill=(228,213,180,255),width=1)
d.line([(15,20),(20,15),(22,10)],fill=(69,74,71,255),width=1)
d.polygon([(24,8),(28,7),(26,11),(23,13)],fill=(174,185,165,255))
a=im.getchannel('A').filter(ImageFilter.MaxFilter(3)); edge=Image.new('RGBA',im.size,(8,7,13,255));edge.putalpha(a);edge.alpha_composite(im)
edge.save(Path(__file__).resolve().parent.parent/'assets/sprites/weapons/icon_hunter_fang.png')
