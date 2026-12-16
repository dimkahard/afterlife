extends "res://scripts/experimental/hunter_25d.gd"
## Boss-only presentation. Fighter remains authoritative for phase, target, zones,
## movement, damage and Echo interactions; nothing here creates combat effects.
var phase_two_marks: Array[Node3D] = []
var phase_three_marks: Array[Node3D] = []
var visible_phase := 1
var axe_grip: Node3D

func _axe_mesh() -> ArrayMesh:
 if shared_meshes.has("executioner_axe"): return shared_meshes.executioner_axe
 # Extruded asymmetric bearded axe with a hooked lower edge.
 var outline := PackedVector2Array([
  Vector2(-0.06,-0.23), Vector2(0.08,-0.23), Vector2(0.20,-0.30),
  Vector2(0.34,-0.43), Vector2(0.47,-0.38), Vector2(0.42,-0.21),
  Vector2(0.48,0.04), Vector2(0.43,0.26), Vector2(0.32,0.36),
  Vector2(0.18,0.24), Vector2(0.08,0.20), Vector2(-0.06,0.20)])
 var triangles := Geometry2D.triangulate_polygon(outline)
 var vertices := PackedVector3Array()
 for p in outline: vertices.append(Vector3(p.x,p.y,0.035))
 for p in outline: vertices.append(Vector3(p.x,p.y,-0.035))
 var faces: Array = []
 var count := outline.size()
 for i in range(0,triangles.size(),3):
  var a: int = triangles[i]
  var b: int = triangles[i+1]
  var c: int = triangles[i+2]
  faces.append([a,b,c])
  faces.append([c+count,b+count,a+count])
 for i in count:
  var j := (i+1)%count
  faces.append([i,j,j+count])
  faces.append([i,j+count,i+count])
 return _faceted("executioner_axe",vertices,faces)

func _axe_edge_mesh() -> ArrayMesh:
 if shared_meshes.has("executioner_axe_edge"): return shared_meshes.executioner_axe_edge
 # A continuous cutting bevel follows the hooked blade, not a glowing stripe.
 var outer := [Vector2(0.34,-0.43),Vector2(0.47,-0.38),Vector2(0.42,-0.21),Vector2(0.48,0.04),Vector2(0.43,0.26),Vector2(0.32,0.36)]
 var vertices := PackedVector3Array()
 for side in [-1.0,1.0]:
  for point in outer:
   vertices.append(Vector3(point.x,point.y,side*0.040))
   vertices.append(Vector3(point.x-0.030,point.y,side*0.040))
 var faces: Array = []
 for side in 2:
  var base := side*outer.size()*2
  for i in range(outer.size()-1):
   var a := base+i*2
   faces.append([a,a+1,a+2])
   faces.append([a+1,a+3,a+2])
 return _faceted("executioner_axe_edge",vertices,faces)

func _create_model() -> Node3D:
 var iron := _mat("exec_iron",Color("4e5054"),0.65)
 var steel := _mat("exec_edge",Color("c5c2b6"),0.45)
 steel.cull_mode = BaseMaterial3D.CULL_DISABLED
 var axe_iron := _mat("exec_axe_iron",Color("747b7c"),0.4)
 var rust := _mat("exec_rust",Color("89564a"),0.25)
 var hide := _mat("exec_hide",Color("715857"))
 var dark := _mat("exec_dark",Color("211f24"))
 var leather := _mat("exec_leather",Color("4c3631"))
 var cloth := _mat("exec_cloth",Color("4b3138"))
 var cloth_back := _mat("exec_cape",Color("35292e"))
 cloth_back.cull_mode = BaseMaterial3D.CULL_DISABLED
 var gold := _mat("exec_bronze",Color("9d805b"),0.4)
 var glow := _mat("exec_ember",Color("ea8761"))
 glow.emission_enabled = true
 glow.emission = Color("dc6246")
 glow.emission_energy_multiplier = 0.7
 var wrapper := Node3D.new()
 wrapper.name = "ExecutionerModel"
 var root := _pivot("LostRoot",wrapper,Vector3.ZERO)
 var torso := _pivot("BodyPivot",root,Vector3(0,0.58,0))
 _part("Hunched iron back",torso,_unit_sphere(),Vector3(-0.07,0.40,-0.08),Vector3(0.80,0.70,0.55),iron)
 # Large, layered silhouette detail remains legible from the raised camera.
 for side in [-1,1]:
  var backplate := _part("Overlapping back plate",torso,_taper(),Vector3(side*0.20,0.55,-0.22),Vector3(0.31,0.45,0.10),iron)
  backplate.rotation.z = side*-0.16
  var rim := _part("Back plate raised rim",torso,_unit_box(),Vector3(side*0.20,0.72,-0.22),Vector3(0.29,0.035,0.10),gold)
  rim.rotation.z = side*-0.14
  for i in 3:
   var band := _part("Back plate iron ridge",torso,_unit_box(),Vector3(side*0.21,0.39+0.11*i,-0.28),Vector3(0.25,0.025,0.035),steel)
   band.rotation.z = side*-0.15
 _part("Back spine clasp",torso,_taper(),Vector3(0,0.56,-0.30),Vector3(0.12,0.45,0.08),gold)
 _part("Torn mantle",torso,_cape_mesh(),Vector3(0,0.14,-0.04),Vector3(1.55,1.12,1.0),cloth_back)
 _part("Executioner chest",torso,_taper(),Vector3(0,0.28,0.03),Vector3(0.67,0.68,0.46),hide)
 _part("Breastplate",torso,_taper(),Vector3(0,0.31,0.22),Vector3(0.55,0.50,0.14),iron)
 for side in [-1,1]:
  var strap := _part("Cross harness",torso,_unit_box(),Vector3(side*0.12,0.32,0.305),Vector3(0.075,0.54,0.04),leather)
  strap.rotation.z = side*0.55
  var skirt := _part("Split executioner apron",torso,_taper(),Vector3(side*0.13,-0.20,0.18),Vector3(0.27,0.48,0.10),cloth)
  skirt.rotation.z = side*0.08
  _part("Apron bronze seam",torso,_unit_box(),Vector3(side*0.13,-0.38,0.24),Vector3(0.20,0.025,0.025),gold)
 _part("Heavy belt",torso,_unit_box(),Vector3(0,0.01,0.21),Vector3(0.65,0.12,0.10),leather)
 _part("Iron buckle",torso,_unit_box(),Vector3(0,0.01,0.27),Vector3(0.13,0.12,0.035),gold)
 var head_ := _pivot("HeadPivot",torso,Vector3(0,0.65,0.03))
 _part("Execution hood",head_,_hood_mesh(),Vector3.ZERO,Vector3(1.45,1.24,1.25),dark)
 var crown_band := _part("Hood iron crown band",head_,_unit_box(),Vector3(0,0.26,0),Vector3(0.39,0.045,0.21),gold)
 crown_band.rotation.x = -0.18
 _part("Hood ridge",head_,_taper(),Vector3(0,0.31,-0.04),Vector3(0.09,0.16,0.18),iron)
 _part("Iron execution mask",head_,_unit_sphere(),Vector3(0,0.05,0.12),Vector3(0.38,0.35,0.19),iron)
 _part("Mask eye slit",head_,_unit_box(),Vector3(0,0.105,0.215),Vector3(0.28,0.035,0.025),dark)
 for x in [-0.075,0.075]:
  _part("Red eye",head_,_unit_box(),Vector3(x,0.105,0.231),Vector3(0.05,0.014,0.015),glow)
 for x in [-0.075,0,0.075]:
  _part("Mask breathing slot",head_,_unit_box(),Vector3(x,-0.015,0.215),Vector3(0.025,0.09,0.025),dark)
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var arm := _pivot(label+"ArmPivot",torso,Vector3(side*0.36,0.44,0))
  _part(label+" heavy pauldron",arm,_unit_sphere(),Vector3.ZERO,Vector3(0.39,0.25,0.39),iron)
  _part(label+" pauldron rim",arm,_unit_box(),Vector3(0,0.06,0.02),Vector3(0.30,0.04,0.30),gold)
  _part(label+" upper arm",arm,_taper(),Vector3(0,-0.16,0),Vector3(0.23,0.32,0.24),hide)
  _part(label+" bracer",arm,_taper(),Vector3(0,-0.39,0),Vector3(0.25,0.28,0.26),iron)
  _part(label+" gauntlet",arm,_unit_sphere(),Vector3(0,-0.56,0.02),Vector3(0.20,0.18,0.20),leather)
  var hand := _pivot("WeaponPivot" if side > 0 else "ExecutionerOffhand",arm,Vector3(0,-0.56,0.04))
  if side > 0:
   # The gauntlet surrounds the grip; the weapon follows this same hand pivot.
   hand.rotation.z = -0.24
   hand.rotation.x = -0.10
   _part("Axe long haft",hand,_taper(),Vector3(0,0.18,0),Vector3(0.075,1.24,0.075),leather)
   for band in 4:
    var wrap := _part("Axe grip wrap",hand,_unit_box(),Vector3(0,-0.12+float(band)*0.055,0),Vector3(0.09,0.025,0.09),dark)
    wrap.rotation.y = float(band)*0.35
   _part("Axe neck collar",hand,_unit_box(),Vector3(0,0.55,0),Vector3(0.12,0.085,0.12),gold)
   _part("Axe bottom cap",hand,_unit_sphere(),Vector3(0,-0.43,0),Vector3(0.11,0.11,0.11),gold)
   # Cutting edge projects forward rather than the flat or butt of the haft.
   var axe_head := _pivot("AxeHeadPivot",hand,Vector3(0,0.70,0))
   axe_head.rotation.y = -PI/2.0
   _part("Executioner's axe blade",axe_head,_axe_mesh(),Vector3.ZERO,Vector3(1.25,1.25,1.0),axe_iron)
   _part("Axe forged cutting bevel",axe_head,_axe_edge_mesh(),Vector3.ZERO,Vector3(1.25,1.25,1.0),steel)
   _part("Axe central rivet",axe_head,_unit_sphere(),Vector3(0.11,0.02,0.055),Vector3(0.10,0.10,0.035),gold)
   var nick := _part("Rust scar on axe",axe_head,_unit_box(),Vector3(0.29,-0.06,0.047),Vector3(0.25,0.025,0.012),rust)
   nick.rotation.z = 0.55
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var leg := _pivot(label+"LegPivot",root,Vector3(side*0.16,0.48,0))
  _part(label+" thigh",leg,_taper(),Vector3(0,-0.09,0),Vector3(0.22,0.20,0.22),dark)
  var knee := _pivot(label+"KneePivot",leg,Vector3(0,-0.18,0))
  _part(label+" plated shin",knee,_taper(),Vector3(0,-0.10,0),Vector3(0.21,0.22,0.20),iron)
  _part(label+" boot",knee,_boot_mesh(),Vector3(0,-0.23,0.025),Vector3(1.3,1.15,1.4),dark)
 # Local per-instance visibility; the materials are shared and never mutated per boss.
 for side in [-1,1]:
  var ember_line := _part("Phase two fissure",torso,_unit_box(),Vector3(side*0.12,0.35,0.305),Vector3(0.025,0.25,0.015),glow)
  ember_line.rotation.z = side*0.5
  phase_two_marks.append(ember_line)
  var back_ember := _part("Phase two back fissure",torso,_unit_box(),Vector3(side*0.23,0.69,-0.18),Vector3(0.045,0.035,0.30),glow)
  back_ember.rotation.y = side*0.25
  phase_two_marks.append(back_ember)
  var plume := _part("Phase three crown ember",head_,_unit_sphere(),Vector3(side*0.13,0.23,0.0),Vector3(0.12,0.14,0.12),glow)
  phase_three_marks.append(plume)
  var top_flame := _part("Phase three crown spire",head_,_taper(),Vector3(side*0.14,0.36,-0.02),Vector3(0.09,0.25,0.09),glow)
  top_flame.rotation.z = side*-0.22
  phase_three_marks.append(top_flame)
 return wrapper

func _ready() -> void:
 super._ready()
 model.scale = Vector3.ONE*1.48
 axe_grip = model.find_child("WeaponPivot",true,false)
 bar.position.y = 2.48
 for child in get_children():
  if child.get_script() == preload("res://scripts/experimental/ground_shadow_25d.gd"):
   child.scale = Vector3(0.78,1,0.54)
 _set_phase(1)

func _set_phase(phase_: int) -> void:
 visible_phase = clampi(phase_,1,3)
 for node in phase_two_marks: node.visible = visible_phase >= 2
 for node in phase_three_marks: node.visible = visible_phase >= 3

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
 super.sync(source,pos,dt,camera)
 if not is_instance_valid(source): return
 _set_phase(source.phase)
 if source.dead: return
 # Reset per-frame so the prior attack cannot leave the wrist twisted.
 axe_grip.rotation = Vector3(-0.10,0,-0.24)
 # The inherited Hunter charge curve joins windup, dash and recovery.
 if source.chosen_pattern == "charge": return
 if source.chosen_pattern == "melee":
  # The warned target point is locked when the attack begins. Slightly bend
  # the elbow for close targets and extend for distant ones, without changing
  # simulation range or steering the hit to a later moving target.
  var distance: float = (source.attack_point-source.global_position).length()
  var near := clampf((80.0-distance)/40.0,0.0,1.0)
  var contact_arm := clampf((80.0-distance)*(0.015 if distance <= 80.0 else 0.024),-0.36,0.60)
  var contact_z := 0.20*near
  var contact_grip := 0.40-0.20*near+0.78*clampf((distance-80.0)/15.0,0.0,1.0)
  if source.state == "windup":
   var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
   var gather := smoothstep(0.0,0.52,t)
   var swing := smoothstep(0.52,1.0,t)
   right_arm.rotation.x = lerpf(lerpf(-0.28,-1.45,gather),contact_arm,swing)
   right_arm.rotation.z = lerpf(lerpf(-0.10,-0.35,gather),contact_z,swing)
   body.rotation.y = lerpf(-0.18*gather,0.0,swing)
   axe_grip.rotation.x = lerpf(lerpf(-0.10,-0.65,gather),contact_grip,swing)
   axe_grip.rotation.z = lerpf(lerpf(-0.24,-0.55,gather),0.60,swing)
  elif source.state == "recover":
   var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
   var ease := smoothstep(0.0,1.0,t)
   right_arm.rotation.x = lerpf(contact_arm,-0.28,ease)
   right_arm.rotation.z = lerpf(contact_z,-0.10,ease)
   axe_grip.rotation.x = lerpf(contact_grip,-0.10,ease)
   axe_grip.rotation.z = lerpf(0.60,-0.24,ease)
  return
 if source.chosen_pattern not in ["impact", "sentence"]: return
 if source.state == "windup":
  var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
  var prepare := smoothstep(0.0,0.62,t)
  var strike := smoothstep(0.62,1.0,t)
  body.rotation.x = lerpf(-0.28*prepare,0.25,strike)
  right_arm.rotation.x = lerpf(lerpf(-0.28,-2.25,prepare),0.0,strike)
  left_arm.rotation.x = lerpf(lerpf(0.12,-0.65,prepare),0.18,strike)
  right_arm.rotation.z = lerpf(lerpf(-0.10,-0.35,prepare),0.0,strike)
  body.rotation.y = lerpf(-0.18*prepare,0.0,strike)
  axe_grip.rotation.x = lerpf(lerpf(-0.10,-0.65,prepare),0.40,strike)
  axe_grip.rotation.z = lerpf(lerpf(-0.24,-0.55,prepare),0.60,strike)
 elif source.state == "recover":
  var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
  var ease := smoothstep(0.0,1.0,t)
  body.rotation.x = lerpf(0.25,0.0,ease)
  right_arm.rotation.x = lerpf(0.0,-0.28,ease)
  left_arm.rotation.x = lerpf(0.18,0.12,ease)
  right_arm.rotation.z = lerpf(0.0,-0.10,ease)
  axe_grip.rotation.x = lerpf(0.40,-0.10,ease)
  axe_grip.rotation.z = lerpf(0.60,-0.24,ease)
