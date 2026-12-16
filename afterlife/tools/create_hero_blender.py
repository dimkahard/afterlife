"""Original low-poly experiment. Run in Blender's Python or with bpy installed.
Z-up authoring; glTF export converts to Godot Y-up. Animations are driven in Godot
by named articulated pivots, so timings follow the live combat simulation.
"""
import bpy, math, os
from mathutils import Vector
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
for datablocks in (bpy.data.meshes, bpy.data.materials):
    for d in list(datablocks):
        if d.users == 0: datablocks.remove(d)

def mat(name,color,metal=0):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF'); p.inputs['Base Color'].default_value=(*color,1); p.inputs['Metallic'].default_value=metal; p.inputs['Roughness'].default_value=.8
    return m
cloth=mat('Ash black cloth',(.055,.065,.085)); mantle=mat('Weathered midnight mantle',(.12,.15,.20)); iron=mat('Tarnished iron',(.24,.26,.29),.65); edge=mat('Worn steel',(.47,.50,.51),.7); leather=mat('Oxidised leather',(.20,.105,.075)); gold=mat('Old brass',(.48,.32,.13),.6); glow=mat('Soul light',(.26,.78,.91)); skin=mat('Pale ash',(.43,.39,.34))
def empty(name,parent=None,loc=(0,0,0)):
    ob=bpy.data.objects.new(name,None); bpy.context.collection.objects.link(ob); ob.parent=parent; ob.location=loc; return ob
def mesh(name,parent,loc,scale,material,kind='cube',vertices=8):
    if kind=='sphere': bpy.ops.mesh.primitive_uv_sphere_add(segments=10,ring_count=6)
    elif kind=='cone': bpy.ops.mesh.primitive_cone_add(vertices=vertices,radius1=1,radius2=.72,depth=2)
    else: bpy.ops.mesh.primitive_cube_add(size=2)
    ob=bpy.context.object; ob.name=name; ob.parent=parent; ob.location=loc; ob.scale=scale
    ob.data.materials.append(material); return ob
def boot(name,parent,loc,width,length,height,material):
    # Octagonal toe, narrowing toward the ankle: no unmodified cube feet.
    outline=[(-.62,-1.0),(.62,-1.0),(1.0,-.72),(1.0,.72),(.68,1.0),(-.68,1.0),(-1.0,.72),(-1.0,-.72)]
    verts=[]
    for upper in (False,True):
        for x,y in outline:
            # The top of the toe slopes down, while the heel covers the ankle.
            z=(height*(0.35 if y < -.7 else 1.0)) if upper else -height
            verts.append((x*width*(.87 if upper else 1.0), y*length*(.88 if upper else 1.0),z))
    faces=[tuple(range(7,-1,-1)),tuple(range(8,16))]
    faces += [(i,(i+1)%8,(i+1)%8+8,i+8) for i in range(8)]
    data=bpy.data.meshes.new(name+' mesh'); data.from_pydata(verts,[],faces); data.materials.append(material); data.update()
    ob=bpy.data.objects.new(name,data); bpy.context.collection.objects.link(ob); ob.parent=parent; ob.location=loc
    return ob
def prism(name,parent,outline,depth,material):
    # Outline in weapon X/Z plane; faceted edges remain readable at game scale.
    verts=[(x,y,z) for y in (-depth,depth) for x,z in outline]
    n=len(outline)
    faces=[tuple(range(n-1,-1,-1)),tuple(range(n,n*2))]
    faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    data=bpy.data.meshes.new(name+' mesh'); data.from_pydata(verts,[],faces); data.materials.append(material); data.update()
    ob=bpy.data.objects.new(name,data); bpy.context.collection.objects.link(ob); ob.parent=parent
    return ob

def dagger(parent, prefix):
    mesh(prefix+' pommel',parent,(0,0,-.075),(.035,.035,.04),gold,'sphere')
    mesh(prefix+' leather grip',parent,(0,0,.03),(.027,.027,.09),leather,'cone')
    mesh(prefix+' crossguard',parent,(0,0,.125),(.095,.025,.018),gold)
    prism(prefix+' tapered blade',parent,[(-.044,.14),(-.050,.24),(-.026,.40),(0,.49),(.026,.40),(.050,.24),(.044,.14)],.012,edge)
    mesh(prefix+' blade ridge',parent,(0,-.014,.29),(.007,.005,.13),iron,'cone')

root=empty('AshenHero')
body=empty('BodyPivot',root,(0,0,.70))
mesh('Robe',body,(0,0,.02),(.24,.14,.33),cloth,'cone')
mesh('Breastplate',body,(0,-.005,.30),(.235,.135,.20),iron,'cone')
mesh('Mantle',body,(0,.10,.23),(.28,.07,.28),mantle,'cone')
# Faceted split cloak broadens the top-down silhouette without a texture atlas.
cloak_mesh=bpy.data.meshes.new('Split cloak cloth mesh')
cloak_mesh.from_pydata([(-.24,.12,.39),(.24,.12,.39),(-.29,.24,-.20),(-.10,.28,-.28),(0,.25,-.16),(.10,.28,-.28),(.29,.24,-.20)],[],[(0,1,6,5,4,3,2),(2,3,4,5,6,1,0)])
cloak_mesh.materials.append(mantle)
cloak=bpy.data.objects.new('Split travelling cloak',cloak_mesh); bpy.context.collection.objects.link(cloak); cloak.parent=body
mesh('Mantle clasp',body,(0,-.157,.43),(.035,.02,.045),gold,'sphere')
mesh('Belt',body,(0,-.025,.04),(.24,.15,.045),leather)
mesh('Buckle',body,(0,-.181,.04),(.045,.015,.045),gold)
mesh('Torn tabard',body,(0,-.153,-.14),(.12,.018,.24),mantle,'cone')
mesh('Chest rune',body,(0,-.148,.32),(.025,.012,.09),gold)
head=empty('HeadPivot',body,(0,0,.58))
mesh('Hood',head,(0,0,.105),(.175,.155,.19),cloth,'sphere')
mesh('Face',head,(0,-.12,.09),(.115,.06,.105),skin,'sphere')
mesh('Visor',head,(0,-.171,.11),(.115,.018,.045),iron)
for x in (-.055,.055): mesh('Soul eye',head,(x,-.192,.11),(.023,.009,.009),glow)
mesh('Hood crest',head,(0,.0,.28),(.055,.075,.06),mantle,'cone')
mesh('Hood crown seam',head,(0,-.015,.285),(.012,.095,.012),gold)
for side,x in [('Left',-.19),('Right',.19)]:
    arm=empty(side+'ArmPivot',body,(x,0,.43))
    mesh(side+' pauldron',arm,(0,0,0),(.13,.16,.105),iron,'sphere')
    mesh(side+' sleeve',arm,(0,0,-.16),(.08,.08,.18),cloth,'cone')
    mesh(side+' bracer',arm,(0,-.01,-.30),(.075,.085,.11),leather,'cone')
    mesh(side+' hand',arm,(0,-.01,-.39),(.065,.065,.07),iron,'sphere')
    if side=='Right':
        grip=empty('WeaponPivot',arm,(0,-.04,-.39))
        blade=empty('Weapon_blade',grip)
        mesh('Sword pommel',blade,(0,0,-.09),(.045,.045,.045),gold,'sphere')
        mesh('Sword grip',blade,(0,0,.025),(.032,.032,.115),leather,'cone')
        for z in [-.03,.02,.07]: mesh('Grip binding',blade,(0,0,z),(.035,.035,.008),gold)
        prism('Swept brass crossguard',blade,[(-.20,.155),(-.19,.19),(-.09,.205),(0,.18),(.09,.205),(.19,.19),(.20,.155),(.09,.165),(0,.14),(-.09,.165)],.026,gold)
        mesh('Guard ruby',blade,(0,-.03,.18),(.028,.012,.028),glow,'sphere')
        # A long mostly intact sword with a small chipped edge, not a short stump.
        prism('Chipped longsword blade',blade,[(-.060,.20),(-.066,.40),(-.061,.67),(-.048,.70),(-.059,.73),(-.042,.92),(-.018,1.02),(.017,1.08),(.041,.93),(.059,.56),(.058,.20)],.014,edge)
        prism('Sword dark fuller',blade,[(-.012,.23),(-.012,.73),(0,.93),(.012,.73),(.012,.23)],.016,iron)
        scythe=empty('Weapon_scythe',grip)
        mesh('Scythe oak shaft',scythe,(0,0,.46),(.029,.029,.61),leather,'cone')
        for z in [-.05,.08,.27,.77,1.0]: mesh('Shaft binding',scythe,(0,0,z),(.038,.038,.014),gold)
        mesh('Scythe heel',scythe,(0,0,-.16),(.05,.04,.045),iron,'cone')
        mesh('Scythe socket',scythe,(0,0,1.03),(.085,.05,.075),iron,'sphere')
        prism('Reaper crescent',scythe,[(0,1.10),(.14,1.20),(.31,1.23),(.47,1.17),(.61,1.03),(.73,.80),(.61,.91),(.47,1.00),(.32,1.05),(.18,1.03),(.07,.95),(.01,.96)],.017,edge)
        prism('Reaper dark inner ridge',scythe,[(.04,1.08),(.17,1.16),(.32,1.18),(.46,1.12),(.58,.99),(.45,1.07),(.31,1.11),(.18,1.10),(.06,1.02)],.020,iron)
        daggers=empty('Weapon_daggers',grip)
        dagger(daggers,'Right fang')
        staff=empty('Weapon_staff',grip)
        mesh('Staff black shaft',staff,(0,0,.45),(.032,.032,.62),iron,'cone')
        for z in [-.08,.08,.17,.26,.75,.95]: mesh('Staff gold collar',staff,(0,0,z),(.043,.043,.014),gold)
        mesh('Staff base spike',staff,(0,0,-.20),(.048,.045,.08),gold,'cone')
        mesh('Staff socket',staff,(0,0,1.07),(.10,.08,.075),gold,'sphere')
        mesh('Staff soul crystal',staff,(0,-.005,1.19),(.085,.065,.13),glow,'sphere')
        for x in [-.10,.10]:
            horn=mesh('Staff curved claw',staff,(x,0,1.19),(.025,.035,.17),iron,'cone')
            horn.rotation_euler.y=(-.28 if x < 0 else .28)
        mesh('Staff crystal crown',staff,(0,0,1.34),(.045,.04,.045),gold,'sphere')
    else:
        offhand=empty('Weapon_offhand',arm,(0,-.04,-.39))
        dagger(offhand,'Left fang')
for side,x in [('Left',-.105),('Right',.105)]:
    leg=empty(side+'LegPivot',root,(x,0,.59))
    mesh(side+' thigh',leg,(0,0,-.105),(.085,.085,.125),cloth,'cone')
    knee=empty(side+'KneePivot',leg,(0,0,-.22))
    mesh(side+' knee plate',knee,(0,-.025,.0),(.082,.085,.06),iron,'sphere')
    mesh(side+' shin',knee,(0,0,-.10),(.075,.08,.12),cloth,'cone')
    mesh(side+' greave',knee,(0,-.045,-.11),(.067,.05,.105),iron,'cone')
    boot(side+' articulated boot',knee,(0,-.055,-.25),.087,.14,.07,iron)
# Select all and save compact editable Blender source, plus runtime glTF.
for o in bpy.context.scene.objects: o.select_set(True)
bpy.context.view_layer.objects.active=root
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('tools/ashen_hero.blend.source'),compress=True)
bpy.ops.export_scene.gltf(filepath=os.path.abspath('assets/models/ashen_hero.glb'),export_format='GLB',export_animations=False,export_cameras=False,export_lights=False)
print('EXPORTED', len(bpy.context.scene.objects),'objects')
