extends "res://scripts/experimental/hunter_25d.gd"
## Original presentation of the Hollow Knight. The 2D fighter still owns AI,
## hitboxes, Mirror Echo and phase thresholds; the 3D meshes never deal damage.
var phase_two_marks: Array[Node3D] = []
var phase_three_marks: Array[Node3D] = []
var visible_phase := 1
var sword_grip: Node3D

func _sword_blade() -> ArrayMesh:
 if shared_meshes.has("knight_greatblade"): return shared_meshes.knight_greatblade
 # A long taper, shoulders and a pointed tip: local +Y is toward the point.
 var profile := PackedVector2Array([Vector2(-0.09,0.00),Vector2(-0.15,0.15),Vector2(-0.135,0.83),Vector2(-0.075,1.06),Vector2(0,1.23),Vector2(0.075,1.06),Vector2(0.135,0.83),Vector2(0.15,0.15),Vector2(0.09,0.00)])
 var vertices := PackedVector3Array()
 for p in profile: vertices.append(Vector3(p.x,p.y,0.035))
 for p in profile: vertices.append(Vector3(p.x,p.y,-0.035))
 var tris := Geometry2D.triangulate_polygon(profile)
 var faces: Array = []
 var count := profile.size()
 for i in range(0,tris.size(),3):
  var a: int = tris[i]
  var b: int = tris[i+1]
  var c: int = tris[i+2]
  faces.append([a,b,c]); faces.append([c+count,b+count,a+count])
 for i in count:
  var j := (i+1)%count
  faces.append([i,j,j+count]); faces.append([i,j+count,i+count])
 return _faceted("knight_greatblade",vertices,faces)

func _sword_bevels() -> ArrayMesh:
 if shared_meshes.has("knight_greatblade_bevels"): return shared_meshes.knight_greatblade_bevels
 var heights := [0.10,0.15,0.83,1.06,1.21]
 var widths := [0.12,0.15,0.135,0.075,0.005]
 var vertices := PackedVector3Array()
 var faces: Array = []
 for face in [-1.0,1.0]:
  for edge in [-1.0,1.0]:
   var start := vertices.size()
   for i in heights.size():
    var width: float = widths[i]
    vertices.append(Vector3(edge*width,heights[i],face*0.039))
    vertices.append(Vector3(edge*maxf(0.0,width-0.035),heights[i],face*0.039))
   for i in heights.size()-1:
    var a: int = start+i*2
    faces.append([a,a+1,a+2]); faces.append([a+1,a+3,a+2])
 return _faceted("knight_greatblade_bevels",vertices,faces)

func _create_model() -> Node3D:
 var steel := _mat("knight_steel",Color("6f777e"),0.72)
 var light_steel := _mat("knight_edge",Color("c2c8c0"),0.7)
 var black_iron := _mat("knight_black_iron",Color("303b44"),0.7)
 var blue_iron := _mat("knight_blue_steel",Color("465660"),0.62)
 var leather := _mat("knight_leather",Color("493c37"))
 var cloth := _mat("knight_cloak",Color("303b46"))
 cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
 var trim := _mat("knight_trim",Color("ae9a74"),0.55)
 var shadow := _mat("knight_shadow",Color("171e27"))
 var pale := _mat("knight_pale_light",Color("98d5de"))
 pale.emission_enabled = true
 pale.emission = Color("7bb6c8")
 pale.emission_energy_multiplier = 0.65
 var red := _mat("knight_mirror_light",Color("d56c73"))
 red.emission_enabled = true
 red.emission = Color("bd4a55")
 red.emission_energy_multiplier = 0.6
 var wrapper := Node3D.new()
 wrapper.name = "HollowKnightModel"
 var root := _pivot("LostRoot",wrapper,Vector3.ZERO)
 var torso := _pivot("BodyPivot",root,Vector3(0,0.58,0))
 _part("Torn mantle",torso,_cape_mesh(),Vector3(0,0.10,-0.06),Vector3(1.25,1.1,1.0),cloth)
 _part("Armored torso",torso,_taper(),Vector3(0,0.27,0),Vector3(0.58,0.63,0.39),black_iron)
 _part("Beveled breastplate",torso,_taper(),Vector3(0,0.31,0.16),Vector3(0.52,0.53,0.18),steel)
 _part("Center chest ridge",torso,_unit_box(),Vector3(0,0.32,0.265),Vector3(0.045,0.48,0.04),light_steel)
 for side in [-1.0,1.0]:
  var chevron := _part("Engraved breastplate",torso,_unit_box(),Vector3(side*0.12,0.35,0.267),Vector3(0.025,0.32,0.025),trim)
  chevron.rotation.z = side*-0.43
  var plate := _part("Laminated backplate",torso,_taper(),Vector3(side*0.13,0.38,-0.21),Vector3(0.26,0.44,0.08),steel)
  plate.rotation.z = side*-0.12
  for rib in 3:
   _part("Back plate ridge",torso,_unit_box(),Vector3(side*0.15,0.25+0.12*rib,-0.26),Vector3(0.22,0.026,0.025),trim)
  var skirt := _part("Split tabard",torso,_taper(),Vector3(side*0.12,-0.15,0.17),Vector3(0.23,0.43,0.07),cloth)
  skirt.rotation.z = side*0.07
  _part("Tabard hem",torso,_unit_box(),Vector3(side*0.12,-0.33,0.21),Vector3(0.18,0.023,0.025),trim)
 _part("Belt",torso,_unit_box(),Vector3(0,0.00,0.15),Vector3(0.57,0.10,0.10),leather)
 _part("Belt clasp",torso,_unit_box(),Vector3(0,0,0.21),Vector3(0.11,0.10,0.025),trim)
 var head_ := _pivot("HeadPivot",torso,Vector3(0,0.61,0))
 _part("Knight helm",head_,_unit_sphere(),Vector3(0,0.10,0),Vector3(0.36,0.38,0.34),blue_iron)
 _part("Angular visor",head_,_taper(),Vector3(0,0.065,0.14),Vector3(0.31,0.24,0.11),steel)
 _part("Dark visor slit",head_,_unit_box(),Vector3(0,0.12,0.208),Vector3(0.25,0.035,0.02),shadow)
 _part("Central nose guard",head_,_unit_box(),Vector3(0,0.08,0.225),Vector3(0.03,0.19,0.02),trim)
 for side in [-1.0,1.0]:
  _part("Spectral eye",head_,_unit_box(),Vector3(side*0.068,0.12,0.226),Vector3(0.045,0.014,0.012),pale)
  var fin := _part("Helm crown fin",head_,_taper(),Vector3(side*0.16,0.29,-0.015),Vector3(0.08,0.27,0.11),steel)
  fin.rotation.z = side*-0.35
  _part("Helm rim",head_,_unit_box(),Vector3(side*0.14,0.23,0.06),Vector3(0.055,0.035,0.22),trim)
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var arm := _pivot(label+"ArmPivot",torso,Vector3(side*0.29,0.42,0))
  var pauldron := _part(label+" layered pauldron",arm,_unit_sphere(),Vector3.ZERO,Vector3(0.35,0.22,0.32),steel)
  pauldron.rotation.z = side*0.15
  _part(label+" pauldron ridge",arm,_unit_box(),Vector3(0,0.08,0.04),Vector3(0.25,0.028,0.24),trim)
  _part(label+" upper arm",arm,_taper(),Vector3(0,-0.16,0),Vector3(0.16,0.31,0.17),blue_iron)
  _part(label+" vambrace",arm,_taper(),Vector3(0,-0.37,0),Vector3(0.18,0.21,0.19),steel)
  _part(label+" gauntlet",arm,_unit_sphere(),Vector3(0,-0.49,0.025),Vector3(0.16,0.16,0.17),black_iron)
  if side > 0:
   var hand := _pivot("WeaponPivot",arm,Vector3(0,-0.49,0.025))
   _part("Leather sword grip",hand,_taper(),Vector3(0,0.045,0),Vector3(0.075,0.32,0.075),leather)
   for j in 4:
    var wrap := _part("Grip binding",hand,_unit_box(),Vector3(0,-0.065+j*0.055,0),Vector3(0.08,0.017,0.08),trim)
    wrap.rotation.y = float(j)*0.2
   _part("Faceted pommel",hand,_unit_sphere(),Vector3(0,-0.13,0),Vector3(0.13,0.13,0.13),trim)
   _part("Quillon",hand,_unit_box(),Vector3(0,0.22,0),Vector3(0.43,0.06,0.09),trim)
   for s in [-1.0,1.0]:
    var end := _part("Guard swept end",hand,_unit_box(),Vector3(s*0.22,0.24,0),Vector3(0.10,0.06,0.09),steel)
    end.rotation.z = s*0.45
   _part("Guard jewel",hand,_unit_sphere(),Vector3(0,0.23,0.06),Vector3(0.10,0.10,0.055),pale)
   _part("Greatsword blade",hand,_sword_blade(),Vector3(0,0.25,0),Vector3.ONE,steel)
   _part("Forged double bevel",hand,_sword_bevels(),Vector3(0,0.25,0),Vector3.ONE,light_steel)
   # The fine dark fuller and three rivet-like marks are geometry, not an aura.
   _part("Greatsword fuller",hand,_unit_box(),Vector3(0,0.83,0.041),Vector3(0.032,0.81,0.012),black_iron)
   for mark in 3:
    _part("Etched crossguard mark",hand,_unit_box(),Vector3(0,0.46+float(mark)*0.07,0.050),Vector3(0.085,0.014,0.009),trim)
  else:
   _pivot("KnightOffhand",arm,Vector3(0,-0.49,0.025))
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var leg := _pivot(label+"LegPivot",root,Vector3(side*0.13,0.48,0))
  _part(label+" plated thigh",leg,_taper(),Vector3(0,-0.08,0),Vector3(0.17,0.19,0.17),black_iron)
  var knee := _pivot(label+"KneePivot",leg,Vector3(0,-0.18,0))
  _part(label+" knee guard",knee,_unit_sphere(),Vector3(0,0,0.04),Vector3(0.16,0.12,0.18),steel)
  _part(label+" shin",knee,_taper(),Vector3(0,-0.10,0),Vector3(0.15,0.22,0.16),blue_iron)
  _part(label+" armored boot",knee,_boot_mesh(),Vector3(0,-0.23,0.025),Vector3(1.05,1.05,1.10),black_iron)
 for side in [-1.0,1.0]:
  var crack := _part("Phase two mirror fissure",torso,_unit_box(),Vector3(side*0.15,0.31,0.285),Vector3(0.025,0.29,0.018),pale)
  crack.rotation.z = side*0.38
  phase_two_marks.append(crack)
  var back := _part("Phase two back reflection",torso,_unit_box(),Vector3(side*0.14,0.56,-0.25),Vector3(0.04,0.15,0.025),pale)
  phase_two_marks.append(back)
  var crest := _part("Phase three spectral crest",head_,_taper(),Vector3(side*0.13,0.37,0),Vector3(0.07,0.32,0.08),red)
  crest.rotation.z = side*-0.22
  phase_three_marks.append(crest)
 return wrapper

func _ready() -> void:
 super._ready()
 model.scale = Vector3.ONE*1.48
 sword_grip = model.find_child("WeaponPivot",true,false)
 bar.position.y = 2.38
 for child in get_children():
  if child.get_script() == preload("res://scripts/experimental/ground_shadow_25d.gd"): child.scale = Vector3(0.70,1,0.51)
 _set_phase(1)
func _set_phase(p: int) -> void:
 visible_phase = clampi(p,1,3)
 for mark in phase_two_marks: mark.visible = visible_phase >= 2
 for mark in phase_three_marks: mark.visible = visible_phase >= 3
func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
 super.sync(source,pos,dt,camera)
 if not is_instance_valid(source): return
 _set_phase(source.phase)
 if source.dead: return
 sword_grip.rotation = Vector3(-0.22,0,-0.18)
 # Charge remains the inherited locked-direction motion; other attack poses
 # are separate and do not modify the authoritative fighter.
 if source.chosen_pattern == "charge": return
 if source.chosen_pattern in ["melee","counter"]:
  var distance: float = (source.attack_point-source.global_position).length()
  var contact_arm := clampf(0.58+(distance-40.0)*0.012,0.45,1.35)
  var contact_z := 0.24
  var contact_grip_z := clampf(0.15+(60.0-distance)*0.004,-0.02,0.25)
  if source.state == "windup":
   var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
   var gather := smoothstep(0.0,0.52,t)
   var strike := smoothstep(0.52,1.0,t)
   right_arm.rotation.x = lerpf(lerpf(-0.28,-1.45,gather),contact_arm,strike)
   right_arm.rotation.z = lerpf(lerpf(-0.10,-0.50,gather),contact_z,strike)
   body.rotation.y = lerpf(-0.30*gather,0.0,strike)
   sword_grip.rotation.x = lerpf(lerpf(-0.22,-0.50,gather),0.12,strike)
   sword_grip.rotation.z = lerpf(lerpf(-0.18,-0.40,gather),contact_grip_z,strike)
  elif source.state == "recover":
   var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
   var ease := smoothstep(0.0,1.0,t)
   right_arm.rotation.x = lerpf(contact_arm,-0.28,ease)
   right_arm.rotation.z = lerpf(contact_z,-0.10,ease)
   sword_grip.rotation.x = lerpf(0.12,-0.22,ease)
   sword_grip.rotation.z = lerpf(contact_grip_z,-0.18,ease)
  return
 if source.chosen_pattern == "volley" and source.state in ["windup","recover"]:
  var phase_time: float = 1.0-clampf(source.timer/maxf(source.windup_total if source.state == "windup" else source.recover,0.001),0.0,1.0)
  var lift: float = smoothstep(0.0,0.5,phase_time) if source.state == "windup" else 1.0-smoothstep(0.0,1.0,phase_time)
  left_arm.rotation.x = lerpf(0.12,-1.65,lift)
  right_arm.rotation.x = lerpf(-0.28,-0.95,lift)
  sword_grip.rotation.z = lerpf(-0.18,-0.75,lift)
