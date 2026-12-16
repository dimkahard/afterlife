extends "res://scripts/experimental/hollow_knight_25d.gd"
## King-specific visual proxy for isolated tests. Fighter remains authoritative.
## Shares the Knight's rig and measured hand location, not gameplay or materials.
var phase_four_marks: Array[Node3D] = []

func _sword_blade() -> ArrayMesh:
 if shared_meshes.has("king_regal_blade"): return shared_meshes.king_regal_blade
 # Broad flared shoulders with a long, pointed cleaver. +Y follows the grip.
 var outline := PackedVector2Array([Vector2(-.085,0),Vector2(-.16,.12),Vector2(-.19,.27),Vector2(-.14,.38),Vector2(-.11,.92),Vector2(-.075,1.08),Vector2(0,1.23),Vector2(.075,1.08),Vector2(.11,.92),Vector2(.14,.38),Vector2(.19,.27),Vector2(.16,.12),Vector2(.085,0)])
 var vertices := PackedVector3Array()
 for p in outline: vertices.append(Vector3(p.x,p.y,.045))
 for p in outline: vertices.append(Vector3(p.x,p.y,-.045))
 var triangles := Geometry2D.triangulate_polygon(outline)
 var faces: Array = []
 var n := outline.size()
 for i in range(0,triangles.size(),3):
  var a: int = triangles[i]
  var b: int = triangles[i+1]
  var c: int = triangles[i+2]
  faces.append([a,b,c]); faces.append([c+n,b+n,a+n])
 for i in n:
  var j := (i+1)%n
  faces.append([i,j,j+n]); faces.append([i,j+n,i+n])
 return _faceted("king_regal_blade",vertices,faces)

func _sword_bevels() -> ArrayMesh:
 if shared_meshes.has("king_regal_bevels"): return shared_meshes.king_regal_bevels
 var heights := [0.12,0.27,0.38,0.92,1.08,1.23]
 var widths := [0.16,0.19,0.14,0.11,0.075,0.0]
 var vertices := PackedVector3Array()
 var faces: Array = []
 for face in [-1.0,1.0]:
  for edge in [-1.0,1.0]:
   var start := vertices.size()
   for i in heights.size():
    vertices.append(Vector3(edge*widths[i],heights[i],face*.048))
    vertices.append(Vector3(edge*maxf(0.0,widths[i]-.026),heights[i],face*.048))
   for i in heights.size()-1:
    var a: int = start+i*2
    faces.append([a,a+1,a+2]); faces.append([a+1,a+3,a+2])
 return _faceted("king_regal_bevels",vertices,faces)

func _recolor(n: Node, replacements: Dictionary) -> void:
 if n is MeshInstance3D and replacements.has(n.material_override):
  n.material_override = replacements[n.material_override]
 for child in n.get_children(): _recolor(child,replacements)

func _create_model() -> Node3D:
 var wrapper := super._create_model()
 wrapper.name = "HollowKingModel"
 var gilded := _mat("king_gilded",Color("b29560"),.65)
 var steel := _mat("king_iron",Color("62535a"),.65)
 var bright := _mat("king_blade",Color("c4b8a4"),.68)
 var black := _mat("king_shadow_steel",Color("29252c"),.5)
 var cloak := _mat("king_velvet",Color("522f37"))
 cloak.cull_mode = BaseMaterial3D.CULL_DISABLED
 var spectral := _mat("king_pale_embers",Color("e2bd79"))
 spectral.emission_enabled = true
 spectral.emission = Color("c88746")
 spectral.emission_energy_multiplier = .55
 var phase_glow := _mat("king_final_embers",Color("b7d9e9"))
 phase_glow.emission_enabled = true
 phase_glow.emission = Color("80aaca")
 phase_glow.emission_energy_multiplier = .65
 _recolor(wrapper,{shared_materials.knight_steel:steel,shared_materials.knight_edge:bright,shared_materials.knight_black_iron:black,shared_materials.knight_blue_steel:steel,shared_materials.knight_cloak:cloak,shared_materials.knight_trim:gilded,shared_materials.knight_pale_light:spectral})
 var torso: Node3D = wrapper.find_child("BodyPivot",true,false)
 var head_: Node3D = wrapper.find_child("HeadPivot",true,false)
 var grip: Node3D = wrapper.find_child("WeaponPivot",true,false)
 var blade: Node = wrapper.find_child("Greatsword blade",true,false)
 blade.name = "Regal greatblade"
 # High broken crown and layered mantle read from the actual top-down camera.
 var band := TorusMesh.new()
 band.inner_radius = .15
 band.outer_radius = .20
 band.rings = 24
 band.ring_segments = 6
 _part("Broken crown circlet",head_,band,Vector3(0,.30,0),Vector3.ONE,gilded)
 for i in 7:
  var a := TAU*float(i)/7.0
  var p := Vector3(sin(a)*.17,.39,cos(a)*.17)
  var spike := _part("Crown thorn",head_,_taper(),p,Vector3(.065,.28 if i%2 == 0 else .20,.065),gilded)
  spike.rotation.z = sin(a)*-.22
  spike.rotation.x = cos(a)*.22
 _part("Crown front jewel",head_,_unit_sphere(),Vector3(0,.33,.185),Vector3(.09,.10,.07),spectral)
 _part("Regal mantle",torso,_cape_mesh(),Vector3(0,-.08,-.13),Vector3(1.60,1.52,1.2),cloak)
 for side in [-1.0,1.0]:
  var collar := _part("Upturned royal collar",torso,_taper(),Vector3(side*.28,.56,-.12),Vector3(.16,.57,.23),black)
  collar.rotation.z = side*-.50
  _part("Collar gold edge",torso,_unit_box(),Vector3(side*.33,.68,-.035),Vector3(.04,.34,.04),gilded).rotation.z = side*-.50
  var insignia := _part("Royal shoulder crest",torso,_unit_box(),Vector3(side*.27,.40,.19),Vector3(.13,.23,.045),gilded)
  insignia.rotation.z = side*.5
  var ghost := _part("Final echo crown shard",head_,_taper(),Vector3(side*.30,.48,-.12),Vector3(.08,.34,.07),phase_glow)
  ghost.rotation.z = side*-.55
  phase_four_marks.append(ghost)
  var rune := _part("Final echo shoulder rune",torso,_unit_box(),Vector3(side*.32,.39,.22),Vector3(.05,.25,.018),phase_glow)
  rune.rotation.z = side*.5
  phase_four_marks.append(rune)
 # Add a royal emblem to the existing grip/guard without shifting the hand.
 _part("Royal guard medallion",grip,_unit_sphere(),Vector3(0,.23,.08),Vector3(.18,.18,.075),gilded)
 _part("Regal blade spine",grip,_unit_box(),Vector3(0,.93,.052),Vector3(.035,.90,.014),gilded)
 for j in 4:
  var rune := _part("Engraved blade rune",grip,_unit_box(),Vector3(0,.58+j*.11,.056),Vector3(.10,.018,.01),spectral)
  rune.rotation.z = .25 if j%2==0 else -.25
 # Shorten the hilt above the hand and bring the guard/blade closer to it.
 # This lets the King strike nearby foes without sending his arm backwards.
 var handle: Node3D = grip.find_child("Leather sword grip",false,false)
 handle.position.y = .02
 handle.scale.y = .24
 for part in grip.get_children():
  if part is Node3D and part.position.y >= .14: part.position.y -= .08
 return wrapper

func _ready() -> void:
 super._ready()
 model.scale = Vector3.ONE*1.58
 bar.position.y = 2.70
 _set_phase(1)

func _set_phase(p: int) -> void:
 visible_phase = clampi(p,1,4)
 for mark in phase_two_marks: mark.visible = visible_phase >= 2
 for mark in phase_three_marks: mark.visible = visible_phase >= 3
 for mark in phase_four_marks: mark.visible = visible_phase >= 4

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
 super.sync(source,pos,dt,camera)
 if not is_instance_valid(source) or source.dead: return
 # Keep the arm beside and slightly ahead of the shoulder at contact. The
 # blade, not a backward-stretched forearm, reaches toward the warned target.
 # These are local rig angles; interpolation keeps the hand on the grip.
 if source.chosen_pattern == "melee" and source.state in ["windup","recover"]:
  var arm_contact := Vector2(-.16775,-.67612)
  var grip_contact := Basis.from_euler(Vector3(1.49735,.65172,.67128))
  if source.state == "windup":
   var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,.001),0.0,1.0)
   var gather := smoothstep(0.0,.52,t)
   var strike := smoothstep(.52,1.0,t)
   right_arm.rotation.x = lerpf(lerpf(-.28,-1.45,gather),arm_contact.x,strike)
   right_arm.rotation.z = lerpf(lerpf(-.10,-.50,gather),arm_contact.y,strike)
   var rest := Basis.from_euler(Vector3(-.22,0,-.18))
   var raised := Basis.from_euler(Vector3(-.50,0,-.40))
   # Fixed keyframes avoid the quaternion shortest-path changing halfway
   # through the strike as an independently moving source basis crosses 180°.
   var prepared := rest.slerp(raised,gather)
   sword_grip.basis = prepared.slerp(grip_contact,strike).orthonormalized()
   # Turn the blade about its own long axis so the sharpened edge leads
   # the descending strike, rather than its broad face slapping the target.
   var edge_roll := -1.295*smoothstep(0.0,.52,t)
   sword_grip.basis = (sword_grip.basis * Basis(Vector3.UP,edge_roll)).orthonormalized()
  else:
   var t: float = 1.0-clampf(source.timer/maxf(source.recover,.001),0.0,1.0)
   var ease := smoothstep(0.0,1.0,t)
   right_arm.rotation.x = lerpf(arm_contact.x,-.28,ease)
   right_arm.rotation.z = lerpf(arm_contact.y,-.10,ease)
   sword_grip.basis = grip_contact.slerp(Basis.from_euler(Vector3(-.22,0,-.18)),ease).orthonormalized()
   var edge_roll := -1.295*(1.0-smoothstep(.25,1.0,t))
   sword_grip.basis = (sword_grip.basis * Basis(Vector3.UP,edge_roll)).orthonormalized()
 if source.chosen_pattern in ["crown","impact","requiem"] and source.state in ["windup","recover"]:
  var t: float = 1.0-clampf(source.timer/maxf(source.windup_total if source.state == "windup" else source.recover,.001),0.0,1.0)
  var lift: float = smoothstep(0.0,.65,t) if source.state == "windup" else 1.0-smoothstep(0.0,1.0,t)
  left_arm.rotation.x = lerpf(.12,-1.65,lift)
  left_arm.rotation.z = lerpf(0.0,-.42,lift)
  right_arm.rotation.x = lerpf(-.28,-1.10,lift)
  sword_grip.rotation.z = lerpf(-.18,-.65,lift)
