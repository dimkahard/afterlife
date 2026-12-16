"""Isolated feasibility study using System G6's CC0 modular RPG character.

This is third-party artwork, not an original hero or production model. See
HER0 source manifest. Requires original archive and bpy; source input is
selectable with MODULAR_HERO_DIR. Export is intentionally experimental.
"""
from pathlib import Path
import os, bpy
R=Path(__file__).resolve().parent.parent
src=Path(os.environ.get('MODULAR_HERO_DIR',str(Path.home()/'.cache/candidatehero/modular_rpg_characters')))
assert (src/'human_male.blend').is_file(), 'Set MODULAR_HERO_DIR to extracted CC0 bundle'
bpy.ops.wm.open_mainfile(filepath=str(src/'human_male.blend'))
rig=bpy.data.objects['human_male']; rig.name='CC0 modular skeleton'
selected={
 'human_male_head_default':'tex_human_male_head_1.png',
 'human_male_medium_armor':'tex_human_male_medium_armor.png',
 'human_male_medium_gloves':'tex_human_female_medium_gloves.png',
 'human_male_medium_boots':'tex_human_female_medium_boots.png',
 'human_male_medium_helmet':'tex_human_female_medium_helmet.png',
}
for ob in list(bpy.data.objects):
 if ob != rig and ob.name not in selected:bpy.data.objects.remove(ob,do_unlink=True)
# Bring pre-existing modular skin weights into the same 43-bone rig. The source
# stores modules unparented, but the corresponding vertex groups are present.
for obname, filename in selected.items():
 ob=bpy.data.objects[obname]
 for collection in list(ob.users_collection): collection.objects.unlink(ob)
 bpy.context.scene.collection.objects.link(ob)
 ob.hide_set(False);ob.hide_viewport=False;ob.hide_render=False
 if not any(m.type=='ARMATURE' for m in ob.modifiers):
  mod=ob.modifiers.new('Character skeleton','ARMATURE');mod.object=rig
 ob.parent=rig
 # PBR nodes are recreated because the source predates Blender 2.8.
 image=bpy.data.images.load(str(src/'textures'/filename),check_existing=True)
 image.pack()
 for idx in range(len(ob.data.materials)):
  mat=bpy.data.materials.new('Study '+obname+' '+str(idx));mat.use_nodes=True
  mat.diffuse_color=(.7,.7,.7,1)
  bsdf=mat.node_tree.nodes.get('Principled BSDF');bsdf.inputs['Roughness'].default_value=.9
  tex=mat.node_tree.nodes.new('ShaderNodeTexImage');tex.image=image
  mat.node_tree.links.new(tex.outputs['Color'],bsdf.inputs['Base Color'])
  ob.data.materials[idx]=mat
 for poly in ob.data.polygons:poly.use_smooth=True
# 4.2 Blender units source height to approximately 1.7m. Keep skeleton and
# weighted pieces under one root so the NLA transforms stay coherent.
rig.scale=(.4,.4,.4)
for collection in list(rig.users_collection): collection.objects.unlink(rig)
bpy.context.scene.collection.objects.link(rig)
rig.hide_set(False);rig.hide_viewport=False;rig.hide_render=False
if not rig.animation_data:rig.animation_data_create()
rig.animation_data.action=None
for t in list(rig.animation_data.nla_tracks):rig.animation_data.nla_tracks.remove(t)
for name in ['human_male_idle_combat_main_hand_melee','human_male_run','human_male_cast_main_hand_melee','human_male_death']:
 action=bpy.data.actions[name]
 track=rig.animation_data.nla_tracks.new();track.name=name
 strip=track.strips.new(name,int(action.frame_range[0]),action)
 strip.action_frame_start=action.frame_range[0];strip.action_frame_end=action.frame_range[1]
# Rest pose on import; game code explicitly chooses animations when testing.
rig.data.pose_position='REST'
bpy.ops.object.select_all(action='DESELECT')
rig.select_set(True)
for obname in selected:bpy.data.objects[obname].select_set(True)
bpy.context.view_layer.objects.active=rig
out=R/'assets/models/cc0_modular_hero_study.glb'
bpy.ops.wm.save_as_mainfile(filepath=str(R/'tools/cc0_modular_hero_study.blend.source'),compress=True)
rig.data.pose_position='POSE'
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='NLA_TRACKS',export_cameras=False,export_lights=False)
print('EXPORTED experimental third-party modular study',out)
