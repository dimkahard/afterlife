"""Original per-frame Brute plate art, reusing the hero's drawing geometry."""
from gen_hero_v2 import hero
from pixelart import save_strip
for anim,n in [('idle',4),('run',4),('attack',12),('dodge',4),('hurt',2),('death',5),('cast',4)]:
    save_strip([hero(i,anim,armor=True) for i in range(n)],f'sprites/player_armor/brute_plate/{anim}.png')
print('Generated Brute plate animation strips')

for anim,n in [('idle',4),('run',4),('attack',12),('dodge',4),('hurt',2),('death',5),('cast',4)]:
    save_strip([hero(i,anim,armor='hunter_mantle') for i in range(n)],f'sprites/player_armor/hunter_mantle/{anim}.png')
print('Generated Hunter mantle animation strips')
