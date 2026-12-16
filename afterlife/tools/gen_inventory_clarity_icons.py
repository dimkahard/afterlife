"""Original icon redraws: cloak silhouette and steel/gold sabre."""
from pathlib import Path
from PIL import Image, ImageDraw
R=Path(__file__).resolve().parents[1]
def canvas():
 im=Image.new('RGBA',(64,64));return im,ImageDraw.Draw(im)
im,d=canvas()
# Broad shoulders and a long, split, recognisably cloth silhouette.
d.polygon([(17,8),(25,5),(39,5),(47,8),(56,15),(51,24),(47,22),(52,52),(44,57),(37,53),(32,58),(27,53),(20,57),(12,52),(17,22),(13,24),(8,15)],fill='#33523c',outline='#ddd2a5',width=2)
d.polygon([(20,18),(28,15),(36,15),(44,18),(48,50),(41,52),(32,49),(23,52),(16,50)],fill='#496d4a',outline='#18281e',width=2)
d.polygon([(11,14),(23,8),(32,13),(41,8),(53,14),(49,22),(40,19),(32,22),(24,19),(15,22)],fill='#7d9870',outline='#d3c7a0',width=2)
d.line([(23,20),(27,38),(24,49)],fill='#9ea982',width=2);d.line([(41,20),(37,38),(40,49)],fill='#9ea982',width=2)
d.ellipse((29,17,35,23),fill='#b99d63',outline='#e6dca9');d.line([(21,14),(27,12)],fill='#dbe0b7',width=2)
im.save(R/'assets/ui/loot_armor_hunter_mantle.png',optimize=True)
im,d=canvas()
# Silver blade with dark fuller and warm guard, echoing the actual 3D weapon.
d.line([(10,55),(23,42)],fill='#3b261e',width=7);d.line([(12,53),(22,43)],fill='#ac8656',width=2)
d.ellipse((5,53,13,61),fill='#c49e5c',outline='#f4d28c',width=2)
d.polygon([(16,35),(23,37),(27,41),(32,48),(28,50),(23,45),(19,42),(14,39)],fill='#a77a38',outline='#f0cd78',width=2)
d.polygon([(23,39),(27,29),(40,13),(54,4),(57,3),(53,12),(44,24),(32,41),(28,44)],fill='#a8b2af',outline='#e8dfc4',width=2)
d.polygon([(28,37),(34,26),(44,14),(54,6),(49,15),(41,25),(31,40)],fill='#535f60')
d.line([(26,38),(35,25),(48,11),(55,5)],fill='#f5f2dd',width=2)
d.line([(30,39),(40,27),(48,16)],fill='#d6c9a4',width=1)
d.ellipse((24,38,29,43),fill='#dab15d',outline='#fff0be')
im.save(R/'assets/sprites/weapons/icon_grave_sabre.png',optimize=True)
