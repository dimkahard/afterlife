#!/usr/bin/env python3
"""Original 32px reliquary icons; no external art dependencies."""
from PIL import Image,ImageDraw
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'assets'/'ui'
out.mkdir(parents=True,exist_ok=True)
def canvas():
 im=Image.new('RGBA',(32,32));return im,ImageDraw.Draw(im)
def save(im,name): im.save(out/f'loot_{name}.png',optimize=True)
# Basalt and silver, warmed by gold; deliberately asymmetric light.
im,d=canvas(); d.ellipse((5,7,27,29),fill='#211f27',outline='#b7a589',width=2);d.ellipse((8,10,24,26),fill='#6e6a70',outline='#e9dbc1',width=2);d.ellipse((11,13,21,23),fill=(0,0,0,0),outline='#383740',width=2);d.polygon([(11,7),(14,3),(19,3),(22,7),(19,11),(14,11)],fill='#544e5e',outline='#d8c69f');d.polygon([(14,6),(17,4),(20,6),(17,9)],fill='#91d7d7');d.point((16,5),fill='#efffff');save(im,'ring')
im,d=canvas();d.arc((5,1,27,23),10,170,fill='#d6c49d',width=2);d.arc((8,2,24,20),15,165,fill='#625c55',width=1);d.line([(12,15),(12,19),(16,23),(20,19),(20,15)],fill='#dac59c',width=2);d.polygon([(11,17),(16,13),(21,17),(22,24),(16,30),(10,24)],fill='#38303e',outline='#d8c69e');d.polygon([(13,19),(16,16),(19,19),(19,23),(16,27),(13,23)],fill='#bcdad7');d.line([(14,20),(16,18),(18,20)],fill='#f3ffff');save(im,'amulet')
im,d=canvas();d.line([(10,3),(10,11),(22,11),(22,3)],fill='#d0be9a',width=2);d.polygon([(8,10),(24,10),(26,17),(22,27),(16,30),(10,27),(6,17)],fill='#4f4a4b',outline='#d6c29c');d.polygon([(10,13),(22,13),(23,18),(20,25),(16,27),(12,25),(9,18)],fill='#9d8b72',outline='#312d34');d.line([(16,13),(16,24)],fill='#efe0bc',width=2);d.line([(12,17),(20,17)],fill='#efe0bc',width=2);d.polygon([(15,20),(16,18),(18,20),(16,23)],fill='#7dc4cc');save(im,'seal')
im,d=canvas();d.line([(16,1),(16,7)],fill='#d7c59e',width=2);d.ellipse((13,3,19,9),outline='#e5d1a8',width=2);d.polygon([(7,12),(16,7),(25,12),(23,23),(16,30),(9,23)],fill='#38353d',outline='#decaaa');d.line([(10,13),(16,10),(22,13)],fill='#8c8175');d.ellipse((11,14,21,24),fill='#d7cbb4',outline='#312d35');d.rectangle((12,18,14,20),fill='#26232d');d.rectangle((18,18,20,20),fill='#26232d');d.rectangle((14,23,18,25),fill='#d7cbb4');d.point((16,21),fill='#26232d');save(im,'talisman')
