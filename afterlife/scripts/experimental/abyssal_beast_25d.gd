extends "res://scripts/experimental/hunter_25d.gd"
## Large visual projection only: Fighter remains authoritative for all attacks,
## phase thresholds, damage, collision and recorded Echo interactions.
var phase_two_marks: Array[Node3D] = []
var phase_three_marks: Array[Node3D] = []
var visible_phase := 1
var tail: Node3D

func _spike() -> CylinderMesh:
 if not shared_meshes.has("beast_spike"):
  var mesh := CylinderMesh.new()
  mesh.top_radius = 0.0
  mesh.bottom_radius = 0.5
  mesh.height = 1.0
  mesh.radial_segments = 7
  shared_meshes.beast_spike = mesh
 return shared_meshes.beast_spike

func _create_model() -> Node3D:
 var hide := _mat("beast_hide",Color("312b3d"))
 var hide_light := _mat("beast_ridges",Color("544759"))
 var bone := _mat("beast_bone",Color("b6a897"))
 var dark := _mat("beast_dark",Color("181a27"))
 var glow := _mat("beast_glow",Color("70b4c5"))
 glow.emission_enabled = true
 glow.emission = Color("458b9b")
 glow.emission_energy_multiplier = 0.8
 var late_glow := _mat("beast_late",Color("de796e"))
 late_glow.emission_enabled = true
 late_glow.emission = Color("b64448")
 late_glow.emission_energy_multiplier = 0.8
 var wrapper := Node3D.new()
 wrapper.name = "AbyssalBeastModel"
 var root := _pivot("LostRoot",wrapper,Vector3.ZERO)
 var torso := _pivot("BodyPivot",root,Vector3(0,0.58,0))
 _part("Great abyssal body",torso,_unit_sphere(),Vector3(0,0.19,-0.08),Vector3(0.90,0.67,1.00),hide)
 _part("Armoured hunch",torso,_unit_sphere(),Vector3(0,0.38,-0.20),Vector3(0.84,0.43,0.78),hide_light)
 for side in [-1.0,1.0]:
  for i in 3:
   var armour := _part("Layered back scale",torso,_taper(),Vector3(side*0.27,0.52,-0.44+float(i)*0.22),Vector3(0.24,0.10,0.24),dark)
   armour.rotation.z = side*0.22
 _part("Underbelly",torso,_taper(),Vector3(0,-0.04,0.13),Vector3(0.62,0.37,0.60),dark)
 # Overlapping bony plates produce a distinct jagged silhouette from above.
 for i in 5:
  var plate := _part("Spinal plate %d" % i,torso,_spike(),Vector3(0,0.64-float(i)*0.035,-0.55+float(i)*0.20),Vector3(0.18,0.26,0.16),bone)
  plate.rotation.x = -0.35
 for side in [-1.0,1.0]:
  for i in 3:
   var rib := _part("Exposed side rib",torso,_unit_box(),Vector3(side*0.38,0.18,-0.30+float(i)*0.20),Vector3(0.075,0.26,0.06),bone)
   rib.rotation.z = side*0.52
 var head_ := _pivot("HeadPivot",torso,Vector3(0,0.41,0.38))
 _part("Long beast skull",head_,_unit_sphere(),Vector3(0,0.02,0.10),Vector3(0.55,0.40,0.63),hide_light)
 _part("Bone muzzle",head_,_taper(),Vector3(0,-0.11,0.36),Vector3(0.35,0.22,0.43),bone)
 _part("Abyssal maw",head_,_unit_box(),Vector3(0,-0.17,0.48),Vector3(0.30,0.07,0.10),dark)
 for side in [-1.0,1.0]:
  _part("Glowing eye",head_,_unit_sphere(),Vector3(side*0.19,0.09,0.33),Vector3(0.07,0.06,0.05),glow)
  var horn := _part("Swept skull horn",head_,_spike(),Vector3(side*0.29,0.22,-0.02),Vector3(0.12,0.52,0.12),bone)
  horn.rotation.z = side*-0.64
  horn.rotation.x = -0.38
  for tooth in 3:
   var fang := _part("Maw tooth",head_,_spike(),Vector3(side*(0.04+tooth*0.04),-0.21,0.49),Vector3(0.035,0.13,0.035),bone)
   fang.rotation.z = PI
 var tail_ := _pivot("TailPivot",torso,Vector3(0,0.17,-0.51))
 for i in 4:
  var seg := _part("Armoured tail %d" % i,tail_,_taper(),Vector3(0,0.02-float(i)*0.03,-0.12-float(i)*0.22),Vector3(0.23-float(i)*0.035,0.26,0.22),hide_light)
  seg.rotation.x = PI/2.0
 _part("Tail blade",tail_,_hook(),Vector3(0,-0.05,-1.05),Vector3(1.25,1.25,1.0),bone).rotation.x = PI/2.0
 for side in [-1,1]:
  var name_ := "Left" if side < 0 else "Right"
  var arm := _pivot(name_+"ArmPivot",torso,Vector3(side*0.43,0.30,0.18))
  _part(name_+" great shoulder",arm,_unit_sphere(),Vector3.ZERO,Vector3(0.36,0.33,0.38),hide_light)
  _part(name_+" forelimb",arm,_taper(),Vector3(0,-0.21,0.04),Vector3(0.24,0.43,0.24),hide)
  _part(name_+" forepaw",arm,_unit_sphere(),Vector3(0,-0.43,0.10),Vector3(0.27,0.15,0.30),dark)
  var hand := _pivot("WeaponPivot" if side > 0 else "BeastOffhand",arm,Vector3(0,-0.43,0.16))
  for claw in 3:
   var talon := _part(name_+" foreclaw",hand,_spike(),Vector3((claw-1)*0.08,-0.02,0.12),Vector3(0.06,0.19,0.06),bone)
   talon.rotation.x = PI/2.0
  var leg := _pivot(name_+"LegPivot",root,Vector3(side*0.28,0.48,-0.33))
  _part(name_+" haunch",leg,_unit_sphere(),Vector3(0,-0.07,0),Vector3(0.35,0.36,0.33),hide)
  var knee := _pivot(name_+"KneePivot",leg,Vector3(0,-0.17,0))
  _part(name_+" shin",knee,_taper(),Vector3(0,-0.10,0),Vector3(0.21,0.25,0.20),hide_light)
  _part(name_+" rear paw",knee,_unit_sphere(),Vector3(0,-0.22,0.10),Vector3(0.24,0.14,0.28),dark)
  for claw in 3:
   var nail := _part(name_+" rear claw",knee,_spike(),Vector3((claw-1)*0.07,-0.23,0.22),Vector3(0.05,0.16,0.05),bone)
   nail.rotation.x = PI/2.0
  for i in 2:
   var scar := _part("Phase two abyssal fissure",torso,_unit_box(),Vector3(side*0.405,0.28,-0.18+float(i)*0.26),Vector3(0.02,0.20,0.035),glow)
   scar.rotation.z = side*0.50
   phase_two_marks.append(scar)
  var spike := _part("Phase three awakened horn",head_,_spike(),Vector3(side*0.19,0.31,-0.17),Vector3(0.10,0.50,0.10),late_glow)
  spike.rotation.z = side*-0.30
  spike.rotation.x = -0.45
  phase_three_marks.append(spike)
 return wrapper

func _ready() -> void:
 super._ready()
 model.scale = Vector3.ONE*2.05
 bar.position.y = 2.65
 tail = model.find_child("TailPivot",true,false)
 for child in get_children():
  if child.get_script() == preload("res://scripts/experimental/ground_shadow_25d.gd"):
   child.scale = Vector3(1.15,1,0.90)
 _set_phase(1)

func _set_phase(value: int) -> void:
 visible_phase = clampi(value,1,3)
 for item in phase_two_marks: item.visible = visible_phase >= 2
 for item in phase_three_marks: item.visible = visible_phase >= 3

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
 super.sync(source,pos,dt,camera)
 if not is_instance_valid(source): return
 _set_phase(source.phase)
 # Only the model rises: ground shadow and simulation position remain on the
 # exact 2D trajectory. No extra collision or invulnerability is introduced.
 var jump_height := 0.0
 if not source.dead and source.state == "windup" and source.chosen_pattern == "leap":
  jump_height = 0.85*sin(PI*clampf(source.leap_progress,0.0,1.0))
 model.position.y = jump_height
 bar.position.y = 2.65+jump_height
 if source.dead: return
 if tail: tail.rotation.y = sin(clock*2.1)*0.16
 if source.state == "windup":
  var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
  if source.chosen_pattern == "leap":
   body.rotation.x = -0.30*t
   left_arm.rotation.x = -0.70*t
   right_arm.rotation.x = -0.70*t
   left_knee.rotation.x = 0.65*t
   right_knee.rotation.x = 0.65*t
  elif source.chosen_pattern in ["impact","rift"]:
   body.rotation.x = -0.22*t
   left_arm.rotation.x = -1.0*t
   right_arm.rotation.x = -1.0*t
   head.rotation.x = -0.25*t
  elif source.chosen_pattern == "volley":
   head.rotation.x = -0.38*t
   left_arm.rotation.x = -0.35*t
   right_arm.rotation.x = -0.35*t
