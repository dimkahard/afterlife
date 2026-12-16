extends "res://scripts/experimental/hunter_25d.gd"
## Visual-only projection of the existing abomination fighter and its attacks.
func _fang_mesh() -> CylinderMesh:
 if not shared_meshes.has("abomination_fang"):
  var mesh := CylinderMesh.new()
  mesh.top_radius = 0.0
  mesh.bottom_radius = 0.5
  mesh.height = 1.0
  mesh.radial_segments = 6
  shared_meshes.abomination_fang = mesh
 return shared_meshes.abomination_fang

func _create_model() -> Node3D:
 var hide := _mat("abom_hide",Color("71565a"))
 var skin := _mat("abom_skin",Color("956d70"))
 var shadow := _mat("abom_shadow",Color("302a31"))
 var bone := _mat("abom_bone",Color("c0ad91"))
 var wound := _mat("abom_wound",Color("7b343f"))
 var ember := _mat("abom_eye",Color("e99c70"))
 ember.emission_enabled = true
 ember.emission = Color("e27958")
 ember.emission_energy_multiplier = 0.6
 var wrapper := Node3D.new()
 wrapper.name = "AbominationModel"
 var root := _pivot("LostRoot",wrapper,Vector3.ZERO)
 var torso := _pivot("BodyPivot",root,Vector3(0,0.58,0))
 _part("Hunched back",torso,_unit_sphere(),Vector3(-0.04,0.31,-0.10),Vector3(0.83,0.72,0.59),hide)
 _part("Exposed ribcage",torso,_unit_sphere(),Vector3(0.02,0.23,0.17),Vector3(0.55,0.51,0.25),wound)
 _part("Belly",torso,_unit_sphere(),Vector3(-0.01,-0.03,0.03),Vector3(0.55,0.42,0.40),skin)
 for side in [-1,1]:
  for i in 3:
   var rib := _part("Curved rib",torso,_unit_box(),Vector3(side*(0.13+0.02*i),0.34-float(i)*0.10,0.29),Vector3(0.22,0.035,0.035),bone)
   rib.rotation.z = side*(-0.33+float(i)*0.05)
  var shard := _part("Back spike",torso,_fang_mesh(),Vector3(side*0.18,0.62,-0.17),Vector3(0.13,0.29,0.13),bone)
  shard.rotation.z = side*-0.33
 for i in 3:
  var spike := _part("Spinal shard",torso,_fang_mesh(),Vector3(-0.07+float(i)*0.09,0.57-float(i)*0.06,-0.29),Vector3(0.095,0.26,0.095),bone)
  spike.rotation.x = -0.9
 var head_ := _pivot("HeadPivot",torso,Vector3(0.04,0.56,0.12))
 _part("Bent skull",head_,_unit_sphere(),Vector3(0,0.04,0.02),Vector3(0.42,0.34,0.35),hide)
 _part("Exposed skull plate",head_,_unit_sphere(),Vector3(0.035,0.07,0.19),Vector3(0.31,0.23,0.10),bone)
 _part("Dark maw",head_,_unit_box(),Vector3(0.02,-0.075,0.20),Vector3(0.24,0.09,0.055),shadow)
 for x in [-0.06,0.0,0.06]:
  var tooth := _part("Maw tooth",head_,_fang_mesh(),Vector3(x,-0.08,0.235),Vector3(0.035,0.075,0.035),bone)
  tooth.rotation.x = PI
 for x in [-0.07,0.09]:
  var socket := _part("Eye socket",head_,_unit_sphere(),Vector3(x,0.095,0.25),Vector3(0.12,0.075,0.045),shadow)
  socket.rotation.z = signf(x)*-0.22
  var eye := _part("Ash eye",head_,_unit_box(),Vector3(x,0.094,0.275),Vector3(0.07,0.016,0.02),ember)
  eye.rotation.z = signf(x)*-0.22
 var horn := _part("Broken crown horn",head_,_fang_mesh(),Vector3(-0.16,0.20,-0.01),Vector3(0.14,0.29,0.13),bone)
 horn.rotation.z = 0.4
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var size_ := 1.32 if side < 0 else 0.88
  var arm := _pivot(label+"ArmPivot",torso,Vector3(side*0.35,0.38,0))
  _part(label+" swollen shoulder",arm,_unit_sphere(),Vector3.ZERO,Vector3(0.35,0.31,0.35)*size_,hide)
  _part(label+" upper sinew",arm,_taper(),Vector3(0,-0.16*size_,0),Vector3(0.22,0.34,0.22)*size_,skin)
  _part(label+" forearm",arm,_unit_sphere(),Vector3(0,-0.38*size_,0.025),Vector3(0.25,0.31,0.25)*size_,hide)
  var hand := _pivot("WeaponPivot" if side > 0 else "MassiveClaw",arm,Vector3(0,-0.54*size_,0.05))
  _part(label+" palm",hand,_unit_sphere(),Vector3.ZERO,Vector3(0.23,0.16,0.19)*size_,skin)
  for i in 3:
   var claw := _part(label+" hooked talon",hand,_fang_mesh(),Vector3((float(i)-1.0)*0.075*size_,-0.10*size_,0.05),Vector3(0.05,0.21,0.055)*size_,bone)
   claw.rotation.x = PI-0.35
   claw.rotation.z = (float(i)-1.0)*0.13
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var leg := _pivot(label+"LegPivot",root,Vector3(side*0.15,0.48,0))
  _part(label+" haunch",leg,_unit_sphere(),Vector3(0,-0.08,0),Vector3(0.26,0.27,0.25),hide)
  var knee := _pivot(label+"KneePivot",leg,Vector3(0,-0.18,0))
  _part(label+" shin",knee,_taper(),Vector3(0,-0.10,0),Vector3(0.18,0.23,0.18),skin)
  _part(label+" foot",knee,_boot_mesh(),Vector3(0,-0.23,0.04),Vector3(1.2,0.9,1.1),hide)
  for i in [-1,1]:
   var toe := _part(label+" toe claw",knee,_fang_mesh(),Vector3(i*0.055,-0.26,0.19),Vector3(0.04,0.10,0.04),bone)
   toe.rotation.x = PI/2
 return wrapper

func _ready() -> void:
 super._ready()
 bar.position.y = 1.64

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
 super.sync(source,pos,dt,camera)
 if not is_instance_valid(source) or source.dead: return
 if source.state == "windup":
  var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
  if source.chosen_pattern == "charge":
   body.rotation.x = -0.40*t
   left_arm.rotation.x = -1.25*t
   right_arm.rotation.x = -0.85*t
   left_knee.rotation.x = 0.75*t
   right_knee.rotation.x = 0.75*t
  elif source.chosen_pattern == "rupture":
   body.rotation.x = -0.22*t
   left_arm.rotation.x = -1.8*t
   right_arm.rotation.x = -1.5*t
 elif source.state == "dash":
  if source.dash_direction.length_squared() > 0.001:
   last_angle = atan2(source.dash_direction.x,source.dash_direction.y)
   model.rotation.y = last_angle
  body.rotation.x = 0.50
  left_arm.rotation.x = -1.0
  right_arm.rotation.x = -0.75
  left_knee.rotation.x = 0.35
  right_knee.rotation.x = 0.35
