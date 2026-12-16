"""Original 40px hero sprite set. Equipment is rendered separately in game."""
from PIL import Image,ImageDraw
import numpy as np
from pixelart import new_img,outline,save_strip
S=40

def hero(frame=0,anim='idle',armor=False):
 im=new_img(S,S);d=ImageDraw.Draw(im)
 bob=([0,1,0,-1][frame%4] if anim in ('idle','run') else 0)
 lean=([0,1,-1,1][frame%4] if anim=='run' else ([-2,-1,2,1][frame%4] if anim=='attack' else 0))
 crouch=([0,2,4,1][frame%4] if anim=='dodge' else 0)
 y=bob+crouch;x=20+lean
 charcoal=(24,28,39,255); dark=(37,40,52,255); mid=(65,71,83,255); steel=(105,117,128,255); pale=(192,181,165,255); red=(116,47,53,255); redhi=(168,71,64,255); gold=(170,140,91,255)
 if anim=='death' and frame>=3:
  d.polygon([(5,29),(10,24),(27,25),(34,29),(31,33),(8,34)],fill=dark)
  d.ellipse((26,23,34,30),fill=pale);d.polygon([(5,28),(12,27),(14,31),(4,33)],fill=red)
  if armor and armor != "hunter_mantle":
   d.polygon([(12,25),(23,25),(27,28),(25,31),(12,31),(10,29)],fill=(105,74,51,255),outline=(193,153,94,255))
   d.line([(14,26),(22,26)],fill=(224,187,126,255))
  elif armor == "hunter_mantle":
   d.polygon([(10,25),(23,25),(27,28),(24,31),(12,31),(8,29)],fill=(46,84,78,255),outline=(122,176,150,255))
   d.line([(12,27),(22,29)],fill=(184,205,161,255))
 else:
  # Tattered asymmetric cloak and windblown scarf.
  d.polygon([(x-6,14+y),(x+6,14+y),(x+11,30+y),(x+5,28+y),(x+2,32+y),(x-1,29+y),(x-6,33+y),(x-11,30+y)],fill=charcoal)
  d.polygon([(x-7,16+y),(x-12-(frame%2)*2,21+y),(x-8,20+y),(x-10,25+y),(x-4,22+y)],fill=red)
  d.line([(x-10,21+y),(x-6,18+y)],fill=redhi)
  step=([2,0,-2,0][frame%4] if anim=='run' else 0)
  d.polygon([(x-6,25+y),(x-1,26+y),(x-2+step,34+y),(x-8+step,34+y)],fill=dark)
  d.polygon([(x+1,26+y),(x+6,25+y),(x+8-step,34+y),(x+2-step,34+y)],fill=dark)
  d.line([(x-8+step,34+y),(x-2+step,34+y)],fill=steel,width=2)
  d.line([(x+2-step,34+y),(x+8-step,34+y)],fill=steel,width=2)
  d.polygon([(x-7,15+y),(x-4,13+y),(x+5,13+y),(x+8,17+y),(x+6,27+y),(x-6,27+y)],fill=mid)
  d.polygon([(x-6,16+y),(x,18+y),(x+6,16+y),(x+4,23+y),(x,25+y),(x-4,23+y)],fill=(83,91,103,255))
  d.line([(x-5,17+y),(x,20+y),(x+5,17+y)],fill=steel)
  d.line([(x-6,24+y),(x+6,24+y)],fill=charcoal,width=2);d.rectangle((x-1,23+y,x+1,25+y),fill=gold)
  d.polygon([(x-8,15+y),(x-11,18+y),(x-10,24+y),(x-7,24+y),(x-5,17+y)],fill=dark)
  d.polygon([(x+7,15+y),(x+10,17+y),(x+11,23+y),(x+8,24+y),(x+5,17+y)],fill=dark)
  d.line([(x-10,18+y),(x-7,16+y)],fill=steel,width=2);d.line([(x+7,16+y),(x+10,18+y)],fill=steel,width=2)
  d.rectangle((x-11,23+y,x-8,26+y),fill=pale);d.rectangle((x+8,22+y,x+11,25+y),fill=pale)
  if armor and armor != "hunter_mantle":
   # Hand-positioned against the same frame offsets as the underlying body.
   rust=(104,74,54,255); worn=(168,122,76,255); edge=(215,180,119,255); shadow=(53,43,40,255)
   d.polygon([(x-7,16+y),(x-4,14+y),(x+4,14+y),(x+7,16+y),(x+5,24+y),(x,27+y),(x-5,24+y)],fill=rust,outline=shadow)
   d.line([(x-5,16+y),(x,19+y),(x+5,16+y)],fill=edge)
   d.line([(x,19+y),(x,25+y)],fill=worn)
   d.line([(x-5,23+y),(x+5,23+y)],fill=shadow,width=2)
   d.point((x-4,21+y),fill=edge);d.point((x+4,21+y),fill=edge)
   d.polygon([(x-10,16+y),(x-7,14+y),(x-5,16+y),(x-6,19+y),(x-10,19+y)],fill=worn,outline=shadow)
   d.polygon([(x+6,15+y),(x+9,15+y),(x+11,18+y),(x+10,20+y),(x+6,19+y)],fill=worn,outline=shadow)
   d.line([(x-9,16+y),(x-7,15+y)],fill=edge)
   d.line([(x+7,15+y),(x+9,16+y)],fill=edge)
  elif armor == "hunter_mantle":
   # Layered jade leather and a sweeping asymmetrical hunter's mantle.
   shadow=(24,46,43,255); cloth=(44,86,76,255); light=(111,158,127,255); trim=(194,190,137,255)
   d.polygon([(x-8,15+y),(x-4,13+y),(x+5,14+y),(x+8,17+y),(x+5,25+y),(x,27+y),(x-5,25+y)],fill=cloth,outline=shadow)
   d.line([(x-6,16+y),(x+2,23+y),(x+5,22+y)],fill=light,width=2)
   d.line([(x-4,23+y),(x+4,23+y)],fill=trim)
   d.polygon([(x-10,13+y),(x-6,12+y),(x-2,15+y),(x-7,19+y),(x-12,18+y)],fill=light,outline=shadow)
   d.line([(x-10,15+y),(x-4,15+y)],fill=trim)
   d.polygon([(x+6,15+y),(x+10,16+y),(x+11,20+y),(x+7,19+y)],fill=cloth,outline=shadow)
   d.line([(x-2,19+y),(x+2,20+y)],fill=trim)
  # Helmet and narrow visor; scarf collar is a crisp identifying accent.
  d.polygon([(x-6,7+y),(x-4,4+y),(x+4,4+y),(x+7,8+y),(x+6,15+y),(x+3,17+y),(x-4,16+y),(x-7,13+y)],fill=dark)
  d.polygon([(x-4,6+y),(x+3,6+y),(x+5,9+y),(x-5,9+y)],fill=steel)
  d.line([(x-4,11+y),(x+4,11+y)],fill=(9,12,19,255),width=2)
  d.point((x-2,11+y),fill=(204,224,222,255));d.point((x+2,11+y),fill=(204,224,222,255))
  d.line([(x-7,15+y),(x-2,17+y),(x+5,15+y)],fill=redhi,width=2)
  d.point((x,18+y),fill=gold)
 if anim=='hurt':
  arr=np.array(im); mask=arr[:,:,3]>0; arr[:,:,0][mask]=np.minimum(255,arr[:,:,0][mask].astype(int)+35);im=Image.fromarray(arr)
 if anim=='death' and frame==4:
  arr=np.array(im);arr[:,:,3]=(arr[:,:,3]*0.55).astype('uint8');im=Image.fromarray(arr)
 return outline(im)

if __name__ == "__main__":
 for anim,n in [('idle',4),('run',4),('attack',12),('dodge',4),('hurt',2),('death',5),('cast',4)]:
  save_strip([hero(i,anim) for i in range(n)],f'sprites/player/{anim}.png')
 print('hero v2 OK')
