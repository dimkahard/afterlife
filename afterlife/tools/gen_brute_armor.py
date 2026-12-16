"""Original 32px icon for the Brute's run-only plate armor."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
im=Image.new('RGBA',(32,32));d=ImageDraw.Draw(im)
d.polygon([(5,6),(11,4),(13,7),(19,7),(21,4),(27,6),(29,12),(25,16),(24,25),(20,29),(12,29),(8,25),(7,16),(3,12)],fill='#4d4540',outline='#c9a36b',width=1)
d.polygon([(8,9),(12,7),(14,10),(18,10),(20,7),(24,9),(23,15),(22,23),(19,26),(13,26),(10,23),(9,15)],fill='#8c7461',outline='#2a2527')
d.line([(11,11),(16,14),(21,11)],fill='#dfc09a',width=1)
d.line([(16,14),(16,25)],fill='#4a3830',width=2)
d.polygon([(12,18),(16,15),(20,18),(19,23),(16,25),(13,23)],fill='#6c5147',outline='#c09b69')
d.line([(5,10),(8,12)],fill='#f2d5a0');d.point((22,10),fill='#e3d2b1')
a=im.getchannel('A').filter(ImageFilter.MaxFilter(3));edge=Image.new('RGBA',im.size,(8,7,13,255));edge.putalpha(a);edge.alpha_composite(im)
out=Path(__file__).resolve().parent.parent/'assets/ui/loot_armor_brute_plate.png';edge.save(out,optimize=True)
