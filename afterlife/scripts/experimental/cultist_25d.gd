extends "res://scripts/experimental/hunter_25d.gd"
## Cultist is a visual proxy only: source fighter owns AI, projectiles and zones.
func _create_model() -> Node3D:
 var robe := _mat("cult_robe",Color("4d394a"))
 var hood := _mat("cult_hood",Color("604958"))
 var dark := _mat("cult_dark",Color("211e28"))
 var hem := _mat("cult_hem",Color("a07464"),0.15)
 var leather := _mat("cult_leather",Color("4d3430"))
 var iron := _mat("cult_iron",Color("777478"),0.45)
 var ember := _mat("cult_ember",Color("e6a075"))
 ember.emission_enabled = true
 ember.emission = Color("d76855")
 ember.emission_energy_multiplier = 0.65
 var cape_mat := _mat("cult_cape",Color("392b39"))
 cape_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
 var wrapper := Node3D.new()
 wrapper.name = "CultistModel"
 var root := _pivot("LostRoot",wrapper,Vector3.ZERO)
 var torso := _pivot("BodyPivot",root,Vector3(0,0.58,0))
 _part("Ritual cloak",torso,_cape_mesh(),Vector3(0,0.07,-0.035),Vector3(1.12,1.08,1.0),cape_mat)
 _part("Long robe",torso,_taper(),Vector3(0,-0.02,0),Vector3(0.58,0.81,0.44),robe)
 _part("Belt",torso,_unit_box(),Vector3(0,0.12,0.20),Vector3(0.43,0.07,0.055),leather)
 _part("Belt seal",torso,_unit_sphere(),Vector3(0,0.12,0.235),Vector3(0.11,0.11,0.045),hem)
 for side in [-1,1]:
  var panel := _part("Hanging ritual stole",torso,_taper(),Vector3(side*0.105,-0.16,0.20),Vector3(0.15,0.49,0.07),hood)
  panel.rotation.z = side*0.06
  _part("Stole hem",torso,_unit_box(),Vector3(side*0.105,-0.37,0.245),Vector3(0.13,0.035,0.02),hem)
  var seam := _part("Robe seam",torso,_unit_box(),Vector3(side*0.16,0.24,0.21),Vector3(0.025,0.24,0.02),hem)
  seam.rotation.z = side*0.45
 var head_ := _pivot("HeadPivot",torso,Vector3(0,0.51,0))
 _part("Tapered cowl",head_,_hood_mesh(),Vector3.ZERO,Vector3(1.23,1.26,1.17),hood)
 _part("Face in shadow",head_,_unit_sphere(),Vector3(0,0.055,0.08),Vector3(0.29,0.28,0.20),dark)
 _part("Ritual mask",head_,_taper(),Vector3(0,-0.005,0.175),Vector3(0.26,0.14,0.09),iron)
 for x in [-0.075,0.075]:
  _part("Cinder eye",head_,_unit_box(),Vector3(x,0.105,0.19),Vector3(0.052,0.025,0.02),ember)
  var brow := _part("Cowl brow",head_,_unit_box(),Vector3(x,0.17,0.15),Vector3(0.14,0.04,0.075),hood)
  brow.rotation.z = signf(x)*0.22
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var arm := _pivot(label+"ArmPivot",torso,Vector3(side*0.25,0.36,0))
  _part(label+" shoulder",arm,_unit_sphere(),Vector3.ZERO,Vector3(0.25,0.20,0.25),hood)
  _part(label+" wide sleeve",arm,_taper(),Vector3(0,-0.16,0),Vector3(0.20,0.34,0.20),robe)
  _part(label+" sleeve cuff",arm,_unit_box(),Vector3(0,-0.30,0),Vector3(0.21,0.04,0.21),hem)
  _part(label+" hand",arm,_unit_sphere(),Vector3(0,-0.36,0.01),Vector3(0.13,0.12,0.13),leather)
  var hand := _pivot("WeaponPivot" if side > 0 else "CultistOffhand",arm,Vector3(0,-0.37,0.035))
  if side > 0:
   _part("Ritual staff shaft",hand,_taper(),Vector3(0,0.22,0),Vector3(0.075,1.16,0.075),leather)
   _part("Staff lower ferrule",hand,_taper(),Vector3(0,-0.30,0),Vector3(0.10,0.15,0.10),iron)
   _part("Staff collar",hand,_unit_sphere(),Vector3(0,0.72,0),Vector3(0.18,0.11,0.18),hem)
   _part("Cinder crystal",hand,_unit_sphere(),Vector3(0,0.91,0),Vector3(0.18,0.25,0.18),ember)
   for x in [-0.11,0.11]:
    var prong := _part("Staff prong",hand,_taper(),Vector3(x,0.87,0),Vector3(0.065,0.35,0.065),iron)
    prong.rotation.x = PI
    prong.rotation.z = signf(x)*-0.25
   _part("Staff crosspiece",hand,_unit_box(),Vector3(0,0.76,0),Vector3(0.31,0.055,0.065),iron)
  else:
   _part("Casting ember",hand,_unit_sphere(),Vector3(0,-0.10,0.10),Vector3(0.12,0.12,0.12),ember)
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var leg := _pivot(label+"LegPivot",root,Vector3(side*0.09,0.48,0))
  _part(label+" trouser",leg,_taper(),Vector3(0,-0.09,0),Vector3(0.14,0.20,0.15),dark)
  var knee := _pivot(label+"KneePivot",leg,Vector3(0,-0.18,0))
  _part(label+" shin",knee,_taper(),Vector3(0,-0.10,0),Vector3(0.13,0.22,0.14),dark)
  _part(label+" pointed shoe",knee,_boot_mesh(),Vector3(0,-0.23,0.025),Vector3(0.9,0.9,1.08),leather)
 return wrapper

func _ready() -> void:
 super._ready()
 bar.position.y = 1.67

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
 super.sync(source,pos,dt,camera)
 if not is_instance_valid(source) or source.dead: return
 if source.state == "windup":
  var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
  if source.chosen_pattern == "shot":
   body.rotation.x = -0.12*t
   left_arm.rotation.x = -1.35*t
   right_arm.rotation.x = -0.75*t
  elif source.chosen_pattern == "impact":
   body.rotation.x = -0.18*t
   left_arm.rotation.x = -2.0*t
   right_arm.rotation.x = -1.50*t
 elif source.state == "recover":
  var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
  left_arm.rotation.x = -0.5*(1.0-t)
