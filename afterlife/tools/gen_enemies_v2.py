"""Six original readable monster silhouettes with animated stance and attack poses."""
from PIL import Image,ImageDraw
import numpy as np
from pixelart import new_img,outline,save_strip
S=48

def enemy(name,i,mode):
 im=new_img(S,S); d=ImageDraw.Draw(im)
 b=[0,1,0,-1][i%4]; lean=([0,-2,4,1][i%4] if mode=='attack' else [0,1,0,-1][i%4]); x=24+lean; y=b
 ink=(22,20,28,255); bone=(198,190,172,255); steel=(127,133,143,255); pale=(177,155,138,255)
 if name=='lost':
  d.polygon([(x-8,15+y),(x+8,15+y),(x+11,34+y),(x+5,32+y),(x,37+y),(x-5,33+y),(x-10,36+y)],fill=(48,47,55,255))
  d.polygon([(x-7,26+y),(x-2,27+y),(x-3,41+y),(x-9,41+y)],fill=(49,43,43,255));d.polygon([(x+2,27+y),(x+7,26+y),(x+9,41+y),(x+3,41+y)],fill=(49,43,43,255))
  d.polygon([(x-8,16+y),(x-4,13+y),(x+6,14+y),(x+9,19+y),(x+6,29+y),(x-6,30+y)],fill=(99,89,90,255))
  d.line([(x-6,19+y),(x+6,27+y)],fill=(153,102,75,255),width=2);d.line([(x+5,19+y),(x-4,27+y)],fill=(153,102,75,255),width=2)
  d.polygon([(x-8,7+y),(x-5,4+y),(x+4,4+y),(x+8,8+y),(x+6,17+y),(x-5,17+y)],fill=(79,77,82,255))
  d.line([(x-6,10+y),(x+6,10+y)],fill=ink,width=3);d.point((x-3,10+y),fill=(237,141,79,255));d.point((x+3,10+y),fill=(237,141,79,255))
  d.polygon([(x-12,17+y),(x-7,15+y),(x-6,22+y),(x-10,25+y)],fill=steel);d.line([(x+9,21+y),(x+16,39+y)],fill=(125,109,92,255),width=3);d.line([(x+9,21+y),(x+15,37+y)],fill=(188,183,168,255))
 elif name=='hunter':
  d.polygon([(x-7,15+y),(x+6,14+y),(x+10,29+y),(x+6,27+y),(x+9,36+y),(x+1,33+y),(x-4,37+y),(x-10,30+y)],fill=(43,57,48,255))
  d.line([(x-4,28+y),(x-7,41+y)],fill=(80,84,71,255),width=4);d.line([(x+4,28+y),(x+8,41+y)],fill=(80,84,71,255),width=4)
  d.polygon([(x-7,18+y),(x-13,23+y),(x-15,28+y),(x-11,29+y),(x-5,23+y)],fill=(103,119,97,255));d.polygon([(x+6,18+y),(x+12,22+y),(x+15,27+y),(x+12,29+y),(x+5,24+y)],fill=(103,119,97,255))
  for z in (-1,1):
   for k in range(3): d.line([(x+z*13,27+y+k),(x+z*(19+k),29+y+k)],fill=bone)
  d.polygon([(x-9,14+y),(x-8,8+y),(x,2+y),(x+8,8+y),(x+9,14+y),(x+5,18+y),(x-5,18+y)],fill=(49,64,52,255))
  d.polygon([(x-5,10+y),(x+5,10+y),(x+4,15+y),(x-4,15+y)],fill=ink)
  d.point((x-3,12+y),fill=(205,226,145,255));d.point((x+3,12+y),fill=(205,226,145,255))
 elif name=='wraith':
  aura=(92,157,184,200);robe=(103,164,187,220);hi=(192,230,228,230)
  d.polygon([(x-7,13+y),(x+7,13+y),(x+12,31+y),(x+7,28+y),(x+5,39+y),(x+1,31+y),(x-3,42+y),(x-5,31+y),(x-10,37+y),(x-11,27+y)],fill=robe)
  d.line([(x-8,22+y),(x-16,29+y)],fill=aura,width=4);d.line([(x+8,22+y),(x+16,28+y)],fill=aura,width=4)
  d.polygon([(x-9,14+y),(x-7,7+y),(x,1+y),(x+7,7+y),(x+9,14+y),(x+5,18+y),(x-5,18+y)],fill=(66,100,130,245))
  d.ellipse((x-5,8+y,x+5,16+y),fill=ink);d.point((x-3,11+y),fill=hi);d.point((x+3,11+y),fill=hi)
  d.line([(x-4,21+y),(x,24+y),(x+4,21+y)],fill=hi);d.line([(x,25+y),(x,30+y)],fill=hi)
 elif name=='brute':
  flesh=(139,103,87,255);shadow=(79,58,54,255); armour=(116,99,89,255)
  d.polygon([(x-11,29+y),(x-3,29+y),(x-3,42+y),(x-13,42+y)],fill=shadow);d.polygon([(x+3,29+y),(x+11,29+y),(x+13,42+y),(x+3,42+y)],fill=shadow)
  d.polygon([(x-13,15+y),(x-7,11+y),(x+8,11+y),(x+14,16+y),(x+12,32+y),(x-11,32+y)],fill=armour)
  d.polygon([(x-13,13+y),(x-19,7+y),(x-16,20+y)],fill=steel);d.polygon([(x+13,13+y),(x+19,7+y),(x+16,20+y)],fill=steel)
  d.ellipse((x-20,20+y,x-10,33+y),fill=flesh);d.ellipse((x+10,20+y,x+20,33+y),fill=flesh)
  d.line([(x-10,19+y),(x+9,28+y)],fill=shadow,width=3);d.line([(x+10,19+y),(x-8,28+y)],fill=shadow,width=3)
  d.rectangle((x-5,27+y,x+5,30+y),fill=ink);d.rectangle((x-1,27+y,x+1,29+y),fill=(190,148,89,255))
  d.polygon([(x-7,7+y),(x-5,3+y),(x+6,3+y),(x+8,7+y),(x+6,15+y),(x-6,15+y)],fill=flesh)
  d.line([(x-6,8+y),(x+6,8+y)],fill=shadow,width=2);d.point((x-3,9+y),fill=(255,189,89,255));d.point((x+3,9+y),fill=(255,189,89,255))
 elif name=='cultist':
  purple=(84,61,104,255); purple2=(51,38,67,255);accent=(164,131,160,255)
  d.polygon([(x-8,14+y),(x+8,14+y),(x+12,40+y),(x+5,38+y),(x,42+y),(x-5,38+y),(x-12,40+y)],fill=purple)
  d.polygon([(x-7,14+y),(x,14+y),(x-2,38+y),(x-10,39+y)],fill=purple2)
  d.line([(x-7,18+y),(x,23+y),(x+7,18+y)],fill=accent,width=2);d.line([(x,25+y),(x,34+y)],fill=accent);d.point((x,30+y),fill=bone)
  d.polygon([(x-8,15+y),(x-7,8+y),(x,1+y),(x+7,8+y),(x+8,15+y),(x+4,19+y),(x-4,19+y)],fill=purple2)
  d.ellipse((x-5,8+y,x+5,16+y),fill=ink);d.point((x-2,11+y),fill=(219,176,255,255));d.point((x+2,11+y),fill=(219,176,255,255))
  d.line([(x+13,11+y),(x+13,39+y)],fill=(140,112,78,255),width=2);d.ellipse((x+8,4+y,x+18,14+y),fill=(93,68,155,255));d.ellipse((x+10,6+y,x+16,12+y),fill=(179,139,249,255));d.point((x+11,7+y),fill=(244,229,255,255))
 else:
  flesh=(133,82,88,255); shadow=(81,49,57,255); scar=(208,153,137,255)
  d.line([(x-6,30+y),(x-12,42+y)],fill=shadow,width=5);d.line([(x+6,30+y),(x+12,42+y)],fill=shadow,width=5)
  d.line([(x-11,18+y),(x-19,28+y)],fill=flesh,width=6);d.line([(x+10,18+y),(x+19,24+y)],fill=flesh,width=6)
  d.line([(x-4,26+y),(x-17,35+y)],fill=shadow,width=4)
  d.ellipse((x-12,12+y,x+12,34+y),fill=flesh);d.ellipse((x-8,16+y,x+6,29+y),fill=shadow)
  d.ellipse((x-9,2+y,x+1,14+y),fill=flesh);d.ellipse((x+1,5+y,x+11,16+y),fill=shadow)
  for dx,dy in [(-6,7),(-2,8),(6,9)]:d.point((x+dx,dy+y),fill=(255,197,91,255))
  d.line([(x-5,20+y),(x+6,25+y)],fill=scar,width=2)
  for k in range(4):d.line([(x-4+k*3,19+y+k),(x-5+k*3,23+y+k)],fill=ink)
 # Apply dark silhouette outline and a consistent hand-painted highlight.
 im=outline(im)
 if mode=='death':
  arr=np.array(im);arr[:,:,3]=(arr[:,:,3]*[1,.72,.42,.12][i%4]).astype('uint8');im=Image.fromarray(arr)
 return im
for name in ('lost','hunter','wraith','brute','cultist','abomination'):
 for anim in ('idle','walk','attack','death'):
  save_strip([enemy(name,i,anim) for i in range(4)],f'sprites/enemies/{name}_{anim}.png')
 print(name,'v2 OK')
