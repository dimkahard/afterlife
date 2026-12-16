"""Original compact item icon for the Hunter's Mantle."""
from PIL import Image, ImageDraw, ImageFilter
from pathlib import Path
im=Image.new('RGBA',(32,32)); d=ImageDraw.Draw(im)
d.polygon([(4,8),(10,5),(13,7),(19,7),(22,5),(28,9),(27,14),(24,16),(24,25),(20,29),(12,29),(8,25),(8,16),(4,15),(2,12)],fill='#304b41',outline='#c4c191')
d.polygon([(8,10),(12,8),(16,11),(20,8),(24,10),(22,22),(17,27),(10,23)],fill='#4e806b',outline='#1b302b')
d.polygon([(3,8),(10,5),(15,9),(10,13),(4,14),(2,12)],fill='#89ac89',outline='#26392f')
d.line([(4,10),(10,8),(13,10)],fill='#e0dba9')
d.line([(10,13),(20,21),(22,20)],fill='#b8c79d',width=2)
d.line([(11,22),(21,22)],fill='#d0ba80');d.rectangle((15,21,17,23),fill='#46392c')
a=im.getchannel('A').filter(ImageFilter.MaxFilter(3));edge=Image.new('RGBA',im.size,(8,7,13,255));edge.putalpha(a);edge.alpha_composite(im)
edge.save(Path(__file__).resolve().parent.parent/'assets/ui/loot_armor_hunter_mantle.png',optimize=True)
