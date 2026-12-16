"""Create the experimental Lost enemy in Blender. Runtime poses use named pivots."""
import bpy, os, math
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
def mat(name,color,metal=0):
 m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF'); p.inputs['Base Color'].default_value=(*color,1); p.inputs['Metallic'].default_value=metal; p.inputs['Roughness'].default_value=.9
 return m
cloth=mat('Tattered dark wool',(.075,.065,.07)); rust=mat('Corroded plate',(.24,.135,.09),.45); iron=mat('Blackened iron',(.13,.14,.15),.55); bone=mat('Dead pale flesh',(.40,.34,.28)); eye=mat('Dying embers',(.8,.17,.035)); blade=mat('Broken iron blade',(.30,.28,.24),.65); straps=mat('Ancient bindings',(.19,.12,.08))
def pivot(name,parent=None,loc=(0,0,0)):
 o=bpy.data.objects.new(name,None); bpy.context.collection.objects.link(o); o.parent=parent; o.location=loc; return o
def part(name,parent,loc,scale,material,kind='cube',vertices=8):
 if kind=='sphere': bpy.ops.mesh.primitive_uv_sphere_add(segments=10,ring_count=6)
 elif kind=='cone': bpy.ops.mesh.primitive_cone_add(vertices=vertices,radius1=1,radius2=.72,depth=2)
 else: bpy.ops.mesh.primitive_cube_add(size=2)
 o=bpy.context.object; o.name=name; o.parent=parent; o.location=loc; o.scale=scale; o.data.materials.append(material); return o
def boot(name,parent,loc,width,length,height,material):
 outline=[(-.62,-1.0),(.62,-1.0),(1.0,-.72),(1.0,.72),(.68,1.0),(-.68,1.0),(-1.0,.72),(-1.0,-.72)]
 verts=[]
 for upper in (False,True):
  for x,y in outline:
   z=(height*(.35 if y < -.7 else 1.0)) if upper else -height
   verts.append((x*width*(.87 if upper else 1.0),y*length*(.88 if upper else 1.0),z))
 faces=[tuple(range(7,-1,-1)),tuple(range(8,16))]
 faces += [(i,(i+1)%8,(i+1)%8+8,i+8) for i in range(8)]
 data=bpy.data.meshes.new(name+' mesh');data.from_pydata(verts,[],faces);data.materials.append(material);data.update()
 ob=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(ob);ob.parent=parent;ob.location=loc
 return ob
root=pivot('LostRoot'); body=pivot('BodyPivot',root,(0,0,.58))
part('Frayed robe',body,(0,0,0),(.21,.13,.28),cloth,'cone')
part('Rust breastplate',body,(0,0,.25),(.20,.14,.19),rust,'cone')
part('Belt',body,(0,-.01,.01),(.205,.15,.035),straps)
# Distinct broad, torn shoulder rag: visible from the arena camera.
rag_mesh=bpy.data.meshes.new('Torn rag mesh')
rag_mesh.from_pydata([(-.24,.12,.34),(.24,.12,.34),(-.26,.20,-.14),(-.13,.23,-.24),(-.04,.19,-.10),(.06,.23,-.21),(.16,.21,-.08),(.25,.19,-.15)],[],[(0,1,7,6,5,4,3,2),(2,3,4,5,6,7,1,0)])
rag_mesh.materials.append(cloth)
rag=bpy.data.objects.new('Torn shoulder rag',rag_mesh); bpy.context.collection.objects.link(rag); rag.parent=body
part('Oxidised collar',body,(0,0,.42),(.22,.14,.045),iron,'cone')
part('Ragged front',body,(0,-.145,-.13),(.095,.015,.17),straps,'cone')
for x,angle in [(-.075,-.50),(.075,.50)]:
 o=part('Crossed binding',body,(x,-.151,.24),(.022,.015,.19),straps); o.rotation_euler.y=angle
head=pivot('HeadPivot',body,(0,0,.51))
part('Head',head,(0,0,.10),(.13,.12,.15),bone,'sphere')
part('Helm',head,(0,.008,.15),(.15,.14,.14),iron,'sphere')
part('Helm brow',head,(0,-.125,.12),(.13,.035,.035),rust)
for x in [-.115,.115]: part('Broken helmet spike',head,(x,0,.27),(.035,.045,.11),iron,'cone')
part('Helm nose guard',head,(0,-.15,.07),(.018,.025,.08),rust)
for x in [-.062,.062]: part('Ember eye',head,(x,-.15,.08),(.021,.012,.012),eye)
for side,x in [('Left',-.17),('Right',.17)]:
 arm=pivot(side+'ArmPivot',body,(x,0,.34))
 part(side+' shoulder',arm,(0,0,0),(.11,.13,.09),rust,'sphere')
 part(side+' sleeve',arm,(0,0,-.15),(.065,.075,.15),cloth,'cone')
 part(side+' forearm',arm,(0,-.008,-.27),(.06,.07,.09),bone,'cone')
 part(side+' shackle',arm,(0,0,-.32),(.075,.08,.035),iron)
 if side=='Right':
  hand=pivot('WeaponPivot',arm,(0,-.025,-.35))
  part('Worn grip',hand,(0,0,.06),(.025,.025,.10),straps)
  part('Iron guard',hand,(0,0,.17),(.11,.028,.025),rust)
  part('Jagged sword',hand,(0,0,.34),(.048,.018,.17),blade,'cone')
for side,x in [('Left',-.085),('Right',.085)]:
 leg=pivot(side+'LegPivot',root,(x,0,.48))
 part(side+' thigh',leg,(0,0,-.085),(.068,.074,.10),cloth,'cone')
 knee=pivot(side+'KneePivot',leg,(0,0,-.18))
 part(side+' knee',knee,(0,-.01,0),(.065,.07,.055),rust,'sphere')
 part(side+' shin',knee,(0,0,-.09),(.06,.065,.11),cloth,'cone')
 boot(side+' battered boot',knee,(0,-.04,-.23),.072,.115,.065,iron)
for o in bpy.context.scene.objects:o.select_set(True)
bpy.context.view_layer.objects.active=root
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('tools/lost_enemy.blend.source'),compress=True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('assets/models/lost_enemy.glb'),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
print('EXPORTED',len(bpy.context.scene.objects),'objects')
