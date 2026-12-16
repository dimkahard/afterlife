"""Build the inventory-only Ashen hero from our original combat GLB.

Run with Blender 5.1 Python (or `PYTHONPATH=... python3 tools/create_inventory_hero.py`).
Keeps the authored pivots and weapons to preserve real gear integration; replaces
presentation body/face meshes. Exports separate GLB and editable Blender source.
Does not overwrite or alter the combat model.
"""
import bpy, math
from pathlib import Path
R=Path(__file__).resolve().parent.parent
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(R/'assets/models/ashen_hero.glb'))
def obj(n): return bpy.data.objects[n]
def delete(n):
 o=bpy.data.objects.get(n)
 if o: bpy.data.objects.remove(o,do_unlink=True)
def mat(name,color,metal=0,rough=.75):
 m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
 p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*color,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 return m
cloth=mat('Portrait • worn blue-black cloth',(.045,.058,.07));cloth2=mat('Portrait • folded grey cloth',(.105,.125,.14));edge=mat('Portrait • seam thread',(.30,.285,.235));skin=mat('Portrait • ash skin',(.15,.13,.11));shadow=mat('Portrait • shadow',(.019,.023,.027));iris=mat('Portrait • pale soul',(.14,.22,.21));steel=mat('Portrait • blackened steel',(.16,.19,.20),.55);steelhi=mat('Portrait • worn steel edges',(.32,.34,.32),.65);leather=mat('Portrait • oxblood leather',(.17,.095,.065));brass=mat('Portrait • aged brass',(.38,.29,.16),.6)
def uv(name,parent,loc,scale,material):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12)
 o=bpy.context.object;o.name=name;o.parent=parent;o.location=loc;o.scale=scale;o.data.materials.append(material)
 for p in o.data.polygons:p.use_smooth=True
 return o
def cube(name,parent,loc,scale,material,angle=0,bevel=.015):
 bpy.ops.mesh.primitive_cube_add(size=1)
 o=bpy.context.object;o.name=name;o.parent=parent;o.location=loc;o.scale=scale;o.rotation_euler[1]=angle;o.data.materials.append(material)
 if bevel:
  bpy.context.view_layer.objects.active=o
  bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
  mod=o.modifiers.new('Soft worn edges','BEVEL');mod.width=bevel;mod.segments=2
  mod2=o.modifiers.new('Weighted normals','WEIGHTED_NORMAL');mod2.keep_sharp=True
 return o
def rod(name,parent,a,b,r,material):
 from mathutils import Vector
 a,b=Vector(a),Vector(b);d=b-a
 bpy.ops.mesh.primitive_cylinder_add(vertices=8,radius=r,depth=d.length)
 o=bpy.context.object;o.name=name;o.parent=parent;o.location=(a+b)*.5;o.rotation_euler=d.to_track_quat('Z','Y').to_euler();o.data.materials.append(material)
 return o
def boot(name,parent,material):
 # Octagonal sloped toe: no unmodified cube feet in the larger portrait.
 outline=[(-.055,-.18),(.055,-.18),(.074,-.145),(.074,.035),(.055,.065),(-.055,.065),(-.074,.035),(-.074,-.145)]
 verts=[(x,y,-.300) for x,y in outline]+[(x*.88,y*.9,-.235 if y > -.12 else -.26) for x,y in outline]
 faces=[tuple(range(7,-1,-1)),tuple(range(8,16))]+[(i,(i+1)%8,(i+1)%8+8,i+8) for i in range(8)]
 me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.materials.append(material);me.update()
 o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o);o.parent=parent
 return o
def cloth_panel(name,parent,verts,faces,material):
 me=bpy.data.meshes.new(name);me.from_pydata(verts,[],faces);me.materials.append(material);me.update()
 o=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(o);o.parent=parent
 sol=o.modifiers.new('cloth thickness','SOLIDIFY');sol.thickness=.008
 return o
# Remove simple presentation geometry while keeping named pivots and all weapon objects.
for n in ['Hood','Face','Visor','Soul eye','Soul eye_001','Hood crest','Hood crown seam','Robe','Breastplate','Chest rune','Torn tabard','Belt','Buckle','Mantle clasp']:
 delete(n)
for s in ['Left','Right']:
 for part in ['pauldron','sleeve','bracer','hand','thigh','knee plate','shin','greave','articulated boot']:
  delete(s+' '+part)
head=obj('HeadPivot');body=obj('BodyPivot')
# Anatomical face with brow, nose, cheeks and a scarf instead of a flat visor.
uv('Portrait head under hood',head,(0,0,.11),(.145,.13,.188),cloth)
uv('Portrait face',head,(0,-.111,.095),(.100,.055,.125),skin)
uv('Portrait lower face scarf',head,(0,-.158,.030),(.105,.034,.072),cloth2)
rod('Scarf upper fold',head,(-.085,-.183,.055),(.085,-.183,.055),.006,edge)
uv('Portrait nose',head,(0,-.168,.109),(.018,.020,.038),skin)
for sign in [-1,1]:
 x=sign
 uv('Eye socket %s'%x,head,(x*.041,-.161,.134),(.037,.012,.016),shadow)
 uv('Soul eye %s'%x,head,(x*.041,-.172,.134),(.011,.004,.004),iris)
 rod('Hood inner edge %s'%x,head,(x*.108,-.119,.18),(x*.103,-.151,.035),.014,cloth2)
 rod('Hood seam %s'%x,head,(x*.131,-.099,.19),(x*.122,-.118,.03),.003,edge)
# Hood rim follows an open oval rather than a helmet sphere. Front is negative Y.
N=20
inner=[];outer=[]
for i in range(N+1):
 a=math.pi*i/N
 inner.append((-.105*math.cos(a),-.145,.095+.142*math.sin(a)))
 outer.append((-.151*math.cos(a),-.099,.095+.190*math.sin(a)))
cloth_panel('Hood draped brow',head,inner+outer,[(i,i+1,N+2+i,N+1+i) for i in range(N)],cloth2)
rod('Hood central seam',head,(0,-.10,.284),(0,.02,.294),.003,edge)
# Soft layered tunic, readable where no armor is equipped.
uv('Portrait fitted gambeson',body,(0,0,.23),(.23,.145,.225),cloth2)
uv('Portrait waist fabric',body,(0,0,-.03),(.225,.135,.22),cloth)
cube('Portrait broad leather belt',body,(0,-.10,.045),(.41,.09,.075),leather,bevel=.012)
cube('Portrait belt clasp',body,(0,-.153,.047),(.075,.023,.066),brass,bevel=.009)
cloth_panel('Portrait front tabard',body,[(-.115,-.145,-.03),(.115,-.145,-.03),(-.13,-.18,-.35),(-.035,-.18,-.39),(0,-.17,-.32),(.035,-.18,-.39),(.13,-.18,-.35)],[(0,1,6,5,4,3,2)],cloth2)
for x in [-.075,0,.075]: rod('Tabard vertical stitch',body,(x,-.184,-.08),(x*.95,-.188,-.30),.0025,edge)
for sign in [-1,1]:
 x=sign
 rod('Cross-body leather %s'%x,body,(x*.15,-.135,.40),(-x*.08,-.16,.07),.012,leather)
 uv('Harness rivet %s'%x,body,(x*.11,-.155,.31),(.012,.008,.012),brass)
 arm=obj(('Left' if x<0 else 'Right')+'ArmPivot')
 uv('Portrait layered shoulder %s'%x,arm,(0,0,0),(.125,.145,.095),steel)
 for z in [-.045,-.075]:
  rod('Portrait shoulder edge %s'%x,arm,(-.085,-.11,z),(.085,-.11,z),.005,steelhi)
 uv('Portrait shaped sleeve %s'%x,arm,(0,0,-.16),(.075,.073,.155),cloth)
 uv('Portrait leather bracer %s'%x,arm,(0,-.005,-.295),(.073,.073,.105),leather)
 for z in [-.23,-.28,-.33]: rod('Portrait bracer strap %s'%x,arm,(-.065,-.072,z),(.065,-.072,z),.005,brass)
 uv(('Left' if x<0 else 'Right')+' hand',arm,(0,-.01,-.39),(.057,.055,.065),steel)
 leg=obj(('Left' if x<0 else 'Right')+'LegPivot');knee=obj(('Left' if x<0 else 'Right')+'KneePivot')
 uv('Portrait thigh %s'%x,leg,(0,0,-.105),(.074,.072,.125),cloth)
 uv('Portrait rounded knee %s'%x,knee,(0,-.025,0),(.077,.075,.065),steel)
 uv('Portrait shaped shin %s'%x,knee,(0,0,-.11),(.065,.064,.12),cloth)
 uv('Portrait curved greave %s'%x,knee,(0,-.045,-.11),(.059,.045,.102),steel)
 rod('Portrait greave edge %s'%x,knee,(0,-.09,-.19),(0,-.09,-.045),.005,steelhi)
 boot('Portrait boot %s'%x,knee,leather)
 for y in [-.10,-.04]:rod('Portrait boot strap %s'%x,knee,(-.06,y,-.212),(.06,y,-.212),.004,brass)
# Inventory-specific interpretations of the two actual armor items. Each group
# follows the same pivots as the runtime overlay; visibility is set from gear.
def group(name,parent):
 o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.parent=parent
 return o
brute=group('PortraitBruteBody',body)
uv('Forged cuirass',brute,(0,-.008,.29),(.245,.16,.21),steel)
rod('Breastplate central keel',brute,(0,-.169,.12),(0,-.169,.43),.009,steelhi)
for z in [.16,.21,.26]:
 rod('Breastplate overlapping seam',brute,(-.18,-.145,z),(.18,-.145,z),.004,steelhi)
for sign in [-1,1]:
 x=sign
 uv('Plate fastening %s'%x,brute,(x*.145,-.146,.36),(.014,.01,.014),brass)
 arm=obj(('Left' if x<0 else 'Right')+'ArmPivot')
 g=group('PortraitBruteArm%s'%x,arm)
 uv('Forged shoulder %s'%x,g,(0,0,.015),(.145,.155,.075),steel)
 for z in [-.01,-.05]:
  rod('Forged shoulder rim %s'%x,g,(-.11,-.105,z),(.11,-.105,z),.006,steelhi)
 uv('Forged vambrace %s'%x,g,(0,-.005,-.295),(.078,.077,.10),steel)
 for z in [-.24,-.31]:rod('Forged bracer ring %s'%x,g,(-.064,-.076,z),(.064,-.076,z),.006,steelhi)
hunter=group('PortraitHunterBody',body)
green=mat('Portrait • hunter green',(.075,.135,.085));greenhi=mat('Portrait • hunter seams',(.20,.27,.16))
cloth_panel('Hunter cloak detailed',hunter,[(-.27,.08,.44),(.27,.08,.44),(-.34,.22,-.28),(-.15,.24,-.38),(0,.23,-.27),(.15,.24,-.38),(.34,.22,-.28)],[(0,1,6,5,4,3,2)],green)
uv('Hunter shoulder mantle',hunter,(0,0,.44),(.28,.16,.09),green)
for sign in [-1,1]:
 x=sign
 rod('Hunter stitched line %s'%x,hunter,(x*.21,-.13,.46),(x*.12,-.145,.39),.004,greenhi)
 arm=obj(('Left' if x<0 else 'Right')+'ArmPivot')
 g=group('PortraitHunterArm%s'%x,arm)
 uv('Hunter leather shoulder %s'%x,g,(0,0,.015),(.13,.14,.075),leather)
 rod('Hunter shoulder stitch %s'%x,g,(-.095,-.12,-.005),(.095,-.12,-.005),.004,greenhi)
# Save editable source and compact separate asset, leaving the original untouched.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(R/'tools/inventory_hero.blend.source'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(R/'assets/models/inventory_hero.glb'),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
print('CREATED separate inventory model')
