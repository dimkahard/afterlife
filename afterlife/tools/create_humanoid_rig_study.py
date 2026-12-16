"""Experimental unified humanoid and skin rig, not a production character.

Uses Blender Studio's CC0 Human Base Meshes v1.4.1 (see docs/HERO_STUDY...)
as an anatomical starting point. Materials, clothing geometry and procedural
weights/rig are new. Regeneration requires the source bundle and Blender 5.1.
"""
import bpy, math, os
from pathlib import Path
from mathutils import Vector
R=Path(__file__).resolve().parent.parent
src=Path(os.environ.get('HUMAN_BASE_BLEND',str(Path.home()/'.cache/human-base/human-base-meshes-bundle-v1.4.1/human_base_meshes_bundle.blend')))
if not src.is_file():raise FileNotFoundError('Set HUMAN_BASE_BLEND to Blender Studio Human Base Meshes')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
with bpy.data.libraries.load(str(src),link=False) as (a,b):b.objects=['GEO-body_male_realistic']
body=b.objects[0];bpy.context.collection.objects.link(body)
body.name='Ashen humanoid • unified CC0-derived body';body.location=(0,0,0)
for m in list(body.modifiers):body.modifiers.remove(m)
for p in body.data.polygons:p.use_smooth=True
# Real-time palette: cloth/leather/skin. No photo sources.
def material(n,c,metal=0):
 m=bpy.data.materials.new(n);m.diffuse_color=(*c,1);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*c,1);p.inputs['Roughness'].default_value=.9;p.inputs['Metallic'].default_value=metal
 return m
skin=material('Ashen muted skin',(.23,.175,.14));wool=material('Midnight gambeson',(.065,.082,.09));pants=material('Weathered leggings',(.085,.083,.076));leather=material('Leather gloves and boots',(.13,.075,.048));linen=material('Worn cloak panels',(.12,.14,.145));thread=material('Aged seam',(.34,.29,.20));iron=material('Blackened steel',(.22,.24,.23),.5)
body.data.materials.clear()
for m in (skin,wool,pants,leather):body.data.materials.append(m)
# Garment regions on body are colored as lining. Separate tunic and skirt cover
# torso/pelvis; an intentionally modest approach, still needs cloth authoring.
for p in body.data.polygons:
 c=p.center if False else sum((body.data.vertices[i].co for i in p.vertices),Vector())/len(p.vertices)
 z=c.z;x=abs(c.x)
 p.material_index=3 if z<.16 or (x>.365 and .68<z<.90) else (2 if z<.83 else (1 if z<1.40 else 0))
# Humanoid bone structure in same Z-up coordinate system as base asset.
arm_data=bpy.data.armatures.new('AshenRig')
arm=bpy.data.objects.new('AshenRig',arm_data);bpy.context.collection.objects.link(arm)
bpy.context.view_layer.objects.active=arm;arm.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
def bone(name,head,tail,parent=None):
 b=arm_data.edit_bones.new(name);b.head=head;b.tail=tail
 if parent:b.parent=arm_data.edit_bones[parent]
 return b
bone('pelvis',(0,0,.82),(0,0,1.03));bone('spine',(0,0,1.03),(0,0,1.30),'pelvis');bone('head',(0,0,1.30),(0,0,1.67),'spine')
for side in (-1,1):
 s='L' if side<0 else 'R';x=float(side)
 bone('upper_arm.'+s,(x*.185,0,1.30),(x*.29,0,1.04),'spine')
 bone('forearm.'+s,(x*.29,0,1.04),(x*.39,0,.81),'upper_arm.'+s)
 bone('hand.'+s,(x*.39,0,.81),(x*.435,0,.73),'forearm.'+s)
 bone('thigh.'+s,(x*.10,0,.84),(x*.13,0,.48),'pelvis')
 bone('shin.'+s,(x*.13,0,.48),(x*.16,0,.10),'thigh.'+s)
 bone('foot.'+s,(x*.16,0,.10),(x*.16,-.12,.02),'shin.'+s)
bpy.ops.object.mode_set(mode='OBJECT')
# Smooth analytic weights are an initial rigging pass, not hand-painted quality.
def clamp(x):return max(0.0,min(1.0,x))
def mix(a,b,t):return {a:1-t,b:t}
def weights(v):
 x,y,z=v.x,v.y,v.z;s='L' if x<0 else 'R';a=abs(x)
 if a>.225 and .69<z<1.31:
  if z>1.08:return mix('forearm.'+s,'upper_arm.'+s,clamp((z-1.00)/.15))
  if z>.82:return mix('hand.'+s,'forearm.'+s,clamp((z-.77)/.12))
  return {'hand.'+s:1.0}
 if z<.82:
  if z<.18:return mix('foot.'+s,'shin.'+s,clamp((z-.09)/.11))
  if z<.56:return mix('shin.'+s,'thigh.'+s,clamp((z-.44)/.13))
  if z>.75:return mix('thigh.'+s,'pelvis',clamp((z-.75)/.15))
  return {'thigh.'+s:1.0}
 if z<1.08:return mix('pelvis','spine',clamp((z-.93)/.18))
 if z<1.33:return {'spine':1.0}
 return mix('spine','head',clamp((z-1.30)/.12))
def rig(obj):
 for b in arm.data.bones:obj.vertex_groups.new(name=b.name)
 for v in obj.data.vertices:
  for n,w in weights(v.co).items():
   if w>.00001:obj.vertex_groups[n].add([v.index],w,'REPLACE')
 mod=obj.modifiers.new('Ashen skin','ARMATURE');mod.object=arm
 obj.parent=arm
rig(body)
# Tailored tunic constructed as a smooth multi-ring shell, with a waist rather
# than a primitive sphere. Its diffuse texture uses a deterministic wool map.
verts=[];faces=[];N=24
rings=[(.73,.19,.125),(.82,.18,.12),(.93,.17,.125),(1.04,.175,.145),(1.15,.19,.158),(1.24,.205,.15),(1.30,.19,.12),(1.35,.12,.09)]
for z,rx,ry in rings:
 for i in range(N):
  a=math.tau*i/N;verts.append((rx*math.cos(a),ry*math.sin(a)-.005,z))
for j in range(len(rings)-1):
 for i in range(N):faces.append((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i))
me=bpy.data.meshes.new('Tailored tunic shell');me.from_pydata(verts,[],faces);me.materials.append(wool);me.update()
# The shell has stable UVs for the compact hand-generated fabric texture.
uv=me.uv_layers.new(name='ClothUV')
for poly in me.polygons:
 for loop in poly.loop_indices:
  vi=me.loops[loop].vertex_index
  uv.data[loop].uv=((vi%N)/N,(vi//N)/(len(rings)-1))
texture_path=R/'assets/textures/hero_study/dark_linen.png'
if not texture_path.is_file(): raise FileNotFoundError('Generate natural hero study textures first')
tex=wool.node_tree.nodes.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(texture_path),check_existing=True);tex.image.pack()
wool.node_tree.links.new(tex.outputs['Color'],wool.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
tunic=bpy.data.objects.new('Layered dark tunic',me);bpy.context.collection.objects.link(tunic)
for p in tunic.data.polygons:p.use_smooth=True
rig(tunic)
# Open four hanging skirt panels, lightly irregular along the lower hem.
verts=[];faces=[]
for j in range(4):
 a0=math.tau*j/4+.07;a1=math.tau*(j+1)/4-.07;base=len(verts)
 for k in range(7):
  a=a0+(a1-a0)*k/6;f=math.sin(k*math.pi/6)
  verts.append((.18*math.cos(a),.12*math.sin(a)-.005,.79))
  verts.append(((.205+.008*f)*math.cos(a),(.145+.008*f)*math.sin(a)-.005,.59-.025*f))
 for k in range(6):faces.append((base+2*k,base+2*k+1,base+2*k+3,base+2*k+2))
me=bpy.data.meshes.new('Split tunic panels');me.from_pydata(verts,[],faces);me.materials.append(linen);me.update()
coat=bpy.data.objects.new('Split travelling tunic',me);bpy.context.collection.objects.link(coat)
# Clothing panels stay attached to pelvis; a later pass needs weighted fabric.
g=coat.vertex_groups.new(name='pelvis');g.add(list(range(len(me.vertices))),1.0,'REPLACE')
m=coat.modifiers.new('Armature','ARMATURE');m.object=arm;coat.parent=arm
solid=coat.modifiers.new('Fabric thickness','SOLIDIFY');solid.thickness=.008
# Belt: flattened elliptical ring, skinned fully to pelvis.
def ring(name,z,rx,ry,width,material):
 vs=[];fs=[]
 for k in range(N):
  a=math.tau*k/N
  vs.extend([(rx*math.cos(a),ry*math.sin(a),z-width/2),(rx*math.cos(a),ry*math.sin(a),z+width/2)])
 for k in range(N):fs.append((2*k,2*k+1,2*((k+1)%N)+1,2*((k+1)%N)))
 mesh=bpy.data.meshes.new(name);mesh.from_pydata(vs,[],fs);mesh.materials.append(material);mesh.update()
 ob=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(ob)
 group=ob.vertex_groups.new(name='pelvis');group.add(list(range(len(vs))),1.0,'REPLACE')
 mod=ob.modifiers.new('Armature','ARMATURE');mod.object=arm;ob.parent=arm
ring('Leather belt',.84,.183,.12,.055,leather)
# Layered neck wrap masks the transition between a tailored collar and hood.
vs=[];fs=[]
for z,rx,ry in [(1.285,.145,.112),(1.33,.125,.105),(1.39,.100,.092),(1.415,.094,.088)]:
 for i in range(N):
  a=math.tau*i/N;vs.append((rx*math.cos(a),ry*math.sin(a)-.015,z))
for j in range(3):
 for i in range(N):fs.append((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i))
mesh=bpy.data.meshes.new('Folded neck wrap');mesh.from_pydata(vs,[],fs);mesh.materials.append(wool);mesh.update()
wrap=bpy.data.objects.new('Folded neck wrap',mesh);bpy.context.collection.objects.link(wrap)
for p in mesh.polygons:p.use_smooth=True
rig(wrap)
# Shaped boots cover the base feet rather than showing a tinted naked foot.
# Each is a smooth ring shell with an extended toe and ankle.
for sign in (-1,1):
 x=sign*.16;vs=[];fs=[]
 specs=[(.005,.095,.145,-.035),(.035,.093,.145,-.035),(.10,.083,.105,-.01),(.18,.074,.075,.015),(.25,.071,.068,.015)]
 for z,rx,ry,yc in specs:
  for i in range(N):
   a=math.tau*i/N;vs.append((x+rx*math.cos(a),yc+ry*math.sin(a),z))
 for j in range(len(specs)-1):
  for i in range(N):fs.append((j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i))
 fs.append(tuple(range(N-1,-1,-1)))
 me=bpy.data.meshes.new('Shaped boot');me.from_pydata(vs,[],fs);me.materials.append(leather);me.update()
 boot=bpy.data.objects.new('Shaped boot '+str(sign),me);bpy.context.collection.objects.link(boot)
 for p in me.polygons:p.use_smooth=True
 rig(boot)
# Hood: an open front carved from a UV shell. Only its head-bone attachment is
# animated. The untextured base face remains identifiable in close inspection.
import bmesh
bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16)
hood=bpy.context.object;hood.name='Open front travelling hood'
hood.scale=(.12,.12,.155);hood.location=(0,-.015,1.555)
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bm=bmesh.new();bm.from_mesh(hood.data)
remove=[]
for face in bm.faces:
 c=face.calc_center_median()
 if c.y<-.07 and abs(c.x)<.088 and 1.465<c.z<1.65:remove.append(face)
bmesh.ops.delete(bm,geom=remove,context='FACES');bm.to_mesh(hood.data);bm.free();hood.data.update()
hood.data.materials.append(wool)
for p in hood.data.polygons:p.use_smooth=True
v=hood.vertex_groups.new(name='head');v.add(list(range(len(hood.data.vertices))),1.0,'REPLACE')
mod=hood.modifiers.new('Armature','ARMATURE');mod.object=arm;hood.parent=arm
# Save only this experimental character/rig, never the production scene.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(R/'tools/humanoid_rig_study.blend.source'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(R/'assets/models/humanoid_rig_study.glb'),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
print('CREATED unified humanoid rig study')
