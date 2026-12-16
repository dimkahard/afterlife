#!/usr/bin/env python3
"""Original compact pixel-art architectural decals; no external assets.
64px transparent sprites, deterministic hand-authored forms. Cosmetic only.
"""
from PIL import Image, ImageDraw
from pathlib import Path
import random
out = Path(__file__).resolve().parents[1] / 'assets/environment'
out.mkdir(parents=True, exist_ok=True)

def canvas():
 im=Image.new('RGBA',(64,64)); return im,ImageDraw.Draw(im)
def save(im,n): im.save(out/f'{n}.png',optimize=True)
def shade(d, outline, inner, base):
 # A heavy carved silhouette with a recessed, blackened centre.
 d.polygon([(5,59),(5,24),(11,12),(32,2),(53,12),(59,24),(59,59)],fill=outline)
 d.polygon([(9,57),(9,25),(14,15),(32,6),(50,15),(55,25),(55,57)],fill=inner)
 d.polygon([(14,54),(14,27),(19,19),(32,12),(45,19),(50,27),(50,54)],fill=base)
 d.line([(7,24),(13,13),(32,4),(51,13),(57,24)],fill='#aea292',width=1)
 d.line([(10,56),(10,26),(16,16)],fill='#928979',width=1)
 d.line([(53,25),(53,55)],fill='#302d34',width=2)
def skull(d,x,y):
 d.rectangle((x+2,y,x+10,y+8),fill='#c7bca8');d.rectangle((x,y+2,x+12,y+7),fill='#a99f90')
 d.rectangle((x+3,y+3,x+5,y+5),fill='#302c32');d.rectangle((x+8,y+3,x+10,y+5),fill='#302c32')
 d.rectangle((x+3,y+8,x+9,y+10),fill='#a99e8e');d.point((x+5,y+9),fill='#514a48')
# Catacomb: recessed ossuary architecture.
im,d=canvas(); shade(d,'#292731','#625c5a','#1e1d27'); d.rectangle((13,39,51,43),fill='#77706a');d.rectangle((15,51,49,54),fill='#77706a')
for x,y in [(17,28),(32,28),(24,43),(38,43)]: skull(d,x,y)
for x in [10,54]:
 for y in range(28,56,7): d.line((x,y,x+2,y),fill='#a69b89')
save(im,'catacombs_ossuary')
im,d=canvas();d.polygon([(8,12),(19,6),(45,6),(56,12),(54,54),(48,60),(16,60),(10,54)],fill='#23232d',outline='#958b7d');d.polygon([(12,15),(20,10),(44,10),(52,15),(50,51),(46,55),(18,55),(14,51)],fill='#625b5c',outline='#a09787');d.line((32,18,32,46),fill='#b4a996',width=2);d.line((25,28,39,28),fill='#b4a996',width=2);d.line([(17,21),(20,23),(19,28),(23,31)],fill='#28262e');d.ellipse((25,46,29,49),fill='#343039');save(im,'catacombs_tomb')
im,d=canvas();d.line([(14,2),(16,10),(13,19),(16,27),(13,35)],fill='#9d9283',width=3);d.line([(48,2),(45,10),(49,19),(45,27),(48,35)],fill='#9d9283',width=3);d.polygon([(10,35),(54,35),(49,51),(15,51)],fill='#34313a',outline='#a39b8d');d.ellipse((16,38,47,49),fill='#5b5250');skull(d,17,35);skull(d,33,37);d.line((20,53,45,56),fill='#8a8173',width=2);save(im,'catacombs_bones')
# Temple: oxidised bronze and pale teal, broken lit glass.
im,d=canvas();shade(d,'#252f31','#6d7772','#172e31');d.polygon([(18,48),(18,27),(24,20),(32,15),(40,20),(46,27),(46,48)],fill='#336669',outline='#89bcb1');d.polygon([(20,28),(31,20),(31,34),(21,40)],fill='#609691');d.polygon([(34,20),(43,28),(43,40),(34,34)],fill='#385f6b');d.line([(18,35),(46,35)],fill='#b5b08d',width=2);d.line([(32,16),(32,48)],fill='#d3c89e',width=2);d.line([(19,44),(27,40),(31,45)],fill='#a9ccc2');save(im,'temple_window')
im,d=canvas();d.polygon([(7,52),(13,46),(17,46),(18,25),(24,18),(40,18),(46,25),(47,46),(51,46),(57,52),(57,58),(7,58)],fill='#3a4b49',outline='#b0b5a0');d.rectangle((15,48,49,55),fill='#798681');d.polygon([(21,42),(22,26),(32,20),(42,26),(43,42)],fill='#374e4e',outline='#a7b4a2');d.polygon([(26,36),(32,25),(38,36),(32,42)],fill='#84c2b4',outline='#c6d1b1');d.line((21,48,43,48),fill='#d2c6a0');save(im,'temple_shrine')
im,d=canvas();d.ellipse((5,9,59,57),fill='#253b3c',outline='#8fa89e',width=2);d.ellipse((11,15,53,51),fill='#58736d',outline='#c1c4a9');d.ellipse((17,20,47,46),fill='#1e383b',outline='#90afa2');d.polygon([(32,22),(43,33),(32,44),(21,33)],fill='#679f97',outline='#b5d2b9');d.line((32,16,32,50),fill='#d0c8a7');d.line((14,33,50,33),fill='#d0c8a7');save(im,'temple_mosaic')
# Abyss: crystalline forms and stitched black fractures.
im,d=canvas();d.ellipse((6,48,59,59),fill='#211d2f');d.polygon([(10,52),(15,27),(23,34),(26,49)],fill='#494262',outline='#ad90c9');d.polygon([(20,54),(25,12),(35,4),(41,49)],fill='#4b3b6a',outline='#b7a2d3');d.polygon([(28,45),(35,10),(36,40)],fill='#886eaa');d.polygon([(38,53),(46,23),(54,32),(56,53)],fill='#4c416d',outline='#957dbb');d.line((27,48,34,13),fill='#e1c7eb');d.line((44,48,48,29),fill='#d1abe0');save(im,'abyss_crystals')
im,d=canvas();d.polygon([(2,34),(13,28),(20,31),(27,23),(35,26),(45,18),(61,23),(49,28),(44,37),(36,34),(29,43),(20,38),(10,44)],fill='#151321',outline='#5f4f80');d.line([(5,35),(18,34),(25,37),(31,29),(37,31),(46,24),(59,23)],fill='#a17bbb',width=2);d.line([(31,29),(35,21),(40,20)],fill='#7d67a6');d.line([(18,34),(14,41),(8,43)],fill='#9e83bb');save(im,'abyss_rift')
im,d=canvas();d.polygon([(12,58),(16,20),(24,10),(32,4),(40,10),(48,20),(52,58)],fill='#272431',outline='#817396');d.polygon([(18,54),(20,22),(32,10),(44,22),(46,54)],fill='#3b3549');d.line([(21,22),(32,12),(43,22)],fill='#b3a0bf');d.polygon([(32,24),(38,32),(32,40),(26,32)],fill='#a485c3',outline='#d5bde0');d.line((20,48,44,48),fill='#7d6d8e');save(im,'abyss_monolith')
# Citadel: frayed heraldry and a discarded crown.
im,d=canvas();d.line((6,8,58,8),fill='#b9a47f',width=3);d.ellipse((4,6,9,10),fill='#e2c99a');d.ellipse((55,6,60,10),fill='#e2c99a');d.polygon([(12,10),(52,10),(52,51),(43,58),(36,52),(31,59),(24,52),(13,58)],fill='#4f1f2b',outline='#ad8c6b');d.polygon([(16,14),(48,14),(48,48),(40,52),(34,47),(30,53),(22,48),(16,51)],fill='#702a35');d.line((18,14,18,45),fill='#ae6863');d.line((46,14,46,45),fill='#351b29');d.polygon([(24,30),(28,23),(32,27),(36,23),(40,30),(37,36),(27,36)],fill='#d0b582');d.line((27,38,37,38),fill='#d7b991');save(im,'citadel_banner')
im,d=canvas();d.ellipse((7,45,57,58),fill='#211f27');d.polygon([(9,25),(19,36),(24,19),(32,31),(40,19),(45,36),(55,25),(50,51),(14,51)],fill='#816b52',outline='#d2bc8e');d.polygon([(13,30),(21,39),(25,26),(32,36),(39,26),(43,39),(51,30),(47,47),(17,47)],fill='#b19b73');d.line((17,47,47,47),fill='#e6d3a5',width=2);d.polygon([(28,42),(32,38),(36,42),(32,46)],fill='#a85055');save(im,'citadel_crown')
im,d=canvas();d.rectangle((29,20,35,54),fill='#7d6a55',outline='#c8b48d');d.rectangle((21,54,43,58),fill='#786652',outline='#bca580');d.line([(12,20),(12,37),(32,42),(52,37),(52,20)],fill='#a99675',width=3)
for x in [12,32,52]:
 d.rectangle((x-3,16,x+3,25),fill='#ddd0ad',outline='#7e6d5e');d.polygon([(x-2,15),(x,7),(x+2,15)],fill='#f1b45e');d.point((x,11),fill='#fff0bc')
save(im,'citadel_candelabra')
