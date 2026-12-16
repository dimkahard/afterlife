"""Independent prototype: more natural proportions/material study, not gameplay.

Derives from our authored inventory hero. Preserves combat rig and all weapons,
so a staged 2.5D camera can be tested without changing the production actor.
No downloaded art or external textures. Blender 5.1 / bpy required to rebuild.
"""
from pathlib import Path
import math, random, os
from PIL import Image, ImageFilter
import bpy
R=Path(__file__).resolve().parent.parent
OUT=R/'assets'/'textures'/'hero_study';OUT.mkdir(parents=True,exist_ok=True)
# Subtle hand-authored 256px repeatable weave, seeded and deterministic.
def cloth(name,base,seed):
 rng=random.Random(seed);im=Image.new('RGB',(256,256));p=im.load()
 for y in range(256):
  for x in range(256):
   weave=(2.7 if x%4 in (0,1) else -2.7)+(2.1 if y%5 in (0,1) else -2.1)
   fiber=2.0*math.sin(x*math.pi*2/64)+2.0*math.cos(y*math.pi*2/128)
   n=rng.gauss(0,2.3)+weave+fiber
   p[x,y]=tuple(max(0,min(255,round(c+n))) for c in base)
 im.save(OUT/(name+'.png'),optimize=True)
cloth('ash_wool',(71,76,75),722)
cloth('dark_linen',(42,48,48),723)
# Preserve the editable source and GLB of the old hero; work on a copy.
bpy.ops.wm.open_mainfile(filepath=str(R/'tools/inventory_hero.blend.source'))
body=bpy.data.objects['BodyPivot'];body.location.z=.78
head=bpy.data.objects['HeadPivot'];head.scale=(.78,.78,.78)
# Keep articulated knee and hand/weapon pivots as before, but extend legs.
for side in ('Left','Right'):
 leg=bpy.data.objects[side+'LegPivot'];leg.location.z=.65;leg.scale.z=1.12
 arm=bpy.data.objects[side+'ArmPivot'];arm.location.x=(-.215 if side=='Left' else .215)
 # Inventory-specific armor is hidden in the live study unless explicitly set.
# The larger pauldron shape read like exaggerated toy shoulders; reduce only
# base clothing geometry while preserving actual individual equipment geometry.
for side in (-1,1):
 for prefix in ('Portrait layered shoulder ',):
  o=bpy.data.objects.get(prefix+str(side))
  if o:o.scale.x*=.90;o.scale.y*=.91;o.scale.z*=.83
# Create PBR image maps on original UV-mapped cloth objects, not globally on
# the gameplay material or on procedural non-UV accessories.
def material_image(name,path):
 old=bpy.data.materials.get(name)
 m=old.copy();m.name=name+' • textured study';m.use_nodes=True
 n=m.node_tree.nodes;p=n.get('Principled BSDF')
 tex=n.new('ShaderNodeTexImage');tex.name='Original 256px woven cloth';tex.image=bpy.data.images.load(str(path),check_existing=True);tex.image.pack()
 m.node_tree.links.new(tex.outputs['Color'],p.inputs['Base Color'])
 p.inputs['Roughness'].default_value=.92
 return m
wool=material_image('Portrait • folded grey cloth',OUT/'ash_wool.png')
linen=material_image('Portrait • worn blue-black cloth',OUT/'dark_linen.png')
for o in bpy.data.objects:
 if o.type!='MESH' or not o.data.uv_layers: continue
 if o.name.startswith(('Portrait fitted gambeson','Portrait lower face scarf')):
  o.data.materials.clear();o.data.materials.append(wool)
 elif o.name.startswith(('Portrait waist fabric','Portrait shaped sleeve','Portrait thigh','Portrait shaped shin')):
  o.data.materials.clear();o.data.materials.append(linen)
# Blender Studio Human Base Meshes 1.4.1 (CC0), head animation base only.
# The full bundle lives outside the project; the resulting compact edited mesh
# is saved in our .blend source and GLB. Original armour/clothes remain ours.
base_path=Path(os.environ.get('HUMAN_BASE_BLEND',str(Path.home()/'.cache/human-base/human-base-meshes-bundle-v1.4.1/human_base_meshes_bundle.blend')))
if not base_path.is_file():
 raise FileNotFoundError('Set HUMAN_BASE_BLEND to Blender Studio human base bundle')
names=['GEO-head_animation_realistic','GEO-head_animation_realistic.sclera.L','GEO-head_animation_realistic.sclera.R','GEO-head_animation_realistic.iris.L','GEO-head_animation_realistic.iris.R']
with bpy.data.libraries.load(str(base_path),link=False) as (source,target):
 target.objects = list(names)
parts={o.name:o for o in target.objects if o is not None}
if any(n not in parts for n in names): raise RuntimeError('Blender base head parts missing')
for o in list(bpy.data.objects):
 if o.name in ('Portrait face','Portrait nose') or o.name.startswith(('Eye socket','Soul eye')):
  bpy.data.objects.remove(o,do_unlink=True)
source_head=parts[names[0]]
origin=source_head.location.copy()
new_origin=(0,-.06,-.045)
for name,part in parts.items():
 original_offset=part.location-origin
 bpy.context.collection.objects.link(part)
 part.parent=head
 part.location=(new_origin[0]+original_offset.x*.68,new_origin[1]+original_offset.y*.68,new_origin[2]+original_offset.z*.68)
 part.scale=(.68,.68,.68)
 for mod in list(part.modifiers): part.modifiers.remove(mod)
 # The source is an untextured basemesh; muted materials and scarf are ours.
 part.data.materials.clear()
 if 'sclera' in name:
  m=bpy.data.materials.new('Study • subdued eyes');m.diffuse_color=(.27,.27,.23,1);m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.27,.27,.23,1)
 elif 'iris' in name:
  m=bpy.data.materials.new('Study • iris');m.diffuse_color=(.035,.045,.04,1);m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.035,.045,.04,1)
 else:
  m=bpy.data.materials['Portrait • ash skin']
 part.data.materials.append(m)
 for poly in part.data.polygons: poly.use_smooth=True
# Export all gear pivots, so this study can exercise real weapon grip math.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(R/'tools/natural_hero_study.blend.source'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(R/'assets/models/natural_hero_study.glb'),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
print('CREATED independent prototype: live model remains unchanged')
