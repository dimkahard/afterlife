extends "res://scripts/experimental/hunter_25d.gd"
var hammer_grip: Node3D
## Visual-only brute. Movement, attacks, collision and rewards belong to fighter.gd.
func _create_model() -> Node3D:
 var flesh := _mat("brute_flesh",Color("80645c"))
 var dark := _mat("brute_dark",Color("302e31"))
 var iron := _mat("brute_iron",Color("53545a"),0.55)
 var rust := _mat("brute_rust",Color("8a5541"),0.35)
 var straps := _mat("brute_straps",Color("49392f"))
 var bone := _mat("brute_bone",Color("bca88b"))
 var glow := _mat("brute_eyes",Color("e07f49"))
 glow.emission_enabled = true
 glow.emission = Color("e07f49")
 glow.emission_energy_multiplier = 0.45
 var wrapper := Node3D.new()
 wrapper.name = "BruteModel"
 var root := _pivot("LostRoot",wrapper,Vector3.ZERO)
 var torso := _pivot("BodyPivot",root,Vector3(0,0.58,0))
 _part("Massive torso",torso,_unit_sphere(),Vector3(0,0.25,0),Vector3(0.83,0.77,0.55),flesh)
 _part("Iron chest plate",torso,_taper(),Vector3(0,0.29,0.19),Vector3(0.66,0.51,0.20),iron)
 var belt := _part("Leather belt",torso,_unit_box(),Vector3(0,-0.02,0.23),Vector3(0.71,0.13,0.12),straps)
 belt.rotation.z = 0.04
 _part("Belt buckle",torso,_unit_box(),Vector3(0,-0.02,0.30),Vector3(0.16,0.14,0.04),rust)
 for side in [-1,1]:
  var strip := _part("Apron plate",torso,_taper(),Vector3(side*0.16,-0.25,0.18),Vector3(0.25,0.46,0.11),iron)
  strip.rotation.z = side*0.12
  var band := _part("Chest harness",torso,_unit_box(),Vector3(side*0.17,0.30,0.31),Vector3(0.09,0.58,0.04),straps)
  band.rotation.z = side*0.40
 var head_ := _pivot("HeadPivot",torso,Vector3(0,0.66,0.01))
 _part("Broad head",head_,_unit_sphere(),Vector3(0,0.08,0),Vector3(0.43,0.42,0.37),flesh)
 _part("Iron brow",head_,_unit_box(),Vector3(0,0.16,0.16),Vector3(0.43,0.13,0.11),iron)
 _part("Face guard",head_,_unit_box(),Vector3(0,-0.01,0.19),Vector3(0.29,0.15,0.07),iron)
 for x in [-0.105,0.105]:
  _part("Ember eye",head_,_unit_box(),Vector3(x,0.09,0.202),Vector3(0.065,0.025,0.02),glow)
  var horn := _part("Broken horn",head_,_taper(),Vector3(x*1.9,0.26,0),Vector3(0.11,0.25,0.11),bone)
  horn.rotation.x = PI
  horn.rotation.z = signf(x)*-0.35
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var arm := _pivot(label+"ArmPivot",torso,Vector3(side*0.42,0.43,0))
  _part(label+" shoulder",arm,_unit_sphere(),Vector3.ZERO,Vector3(0.38,0.30,0.39),iron if side > 0 else flesh)
  _part(label+" upper arm",arm,_taper(),Vector3(0,-0.18,0),Vector3(0.25,0.40,0.25),flesh)
  _part(label+" bracer",arm,_taper(),Vector3(0,-0.43,0),Vector3(0.28,0.29,0.29),iron)
  _part(label+" fist",arm,_unit_sphere(),Vector3(0,-0.62,0.01),Vector3(0.25,0.23,0.25),flesh)
  var hand := _pivot("WeaponPivot" if side > 0 else "BruteOffhand",arm,Vector3(0,-0.63,0.02))
  if side > 0:
   _part("Club grip",hand,_taper(),Vector3(0,-0.19,0),Vector3(0.085,0.55,0.085),straps)
   _part("Hammer head",hand,_unit_sphere(),Vector3(0,-0.48,0),Vector3(0.39,0.36,0.37),iron)
   for x in [-0.12,0.12]:
    var spike := _part("Hammer spike",hand,_taper(),Vector3(x,-0.49,0.16),Vector3(0.08,0.16,0.08),rust)
    spike.rotation.x = PI/2
 for side in [-1,1]:
  var label := "Left" if side < 0 else "Right"
  var leg := _pivot(label+"LegPivot",root,Vector3(side*0.20,0.48,0))
  _part(label+" thigh",leg,_taper(),Vector3(0,-0.08,0),Vector3(0.27,0.22,0.28),dark)
  var knee := _pivot(label+"KneePivot",leg,Vector3(0,-0.18,0))
  _part(label+" greave",knee,_taper(),Vector3(0,-0.10,0),Vector3(0.24,0.24,0.23),iron)
  _part(label+" boot",knee,_boot_mesh(),Vector3(0,-0.24,0.02),Vector3(1.5,1.2,1.45),dark)
 return wrapper

func _ready() -> void:
 super._ready()
 hammer_grip = model.find_child("WeaponPivot",true,false)
 bar.position.y = 1.76

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
 super.sync(source,pos,dt,camera)
 if not is_instance_valid(source): return
 hammer_grip.rotation = Vector3.ZERO
 if source.dead: return
 # The separate area-impact attack has its own warning and real DangerZone.
 # Reach its old downward-smash pose before the zone resolves, rather than
 # snapping from the backswing to contact after damage.
 if source.chosen_pattern == "impact":
  if source.state == "windup":
   var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
   var gather := smoothstep(0.0,0.55,t)
   var strike := smoothstep(0.88,1.0,t)
   body.rotation.x = lerpf(-0.28*gather,0.35,strike)
   right_arm.rotation.x = lerpf(lerpf(-0.28,-2.25,gather),1.45,strike)
   left_arm.rotation.x = lerpf(0.12,-0.65,gather)
  elif source.state == "recover":
   var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
   var ease := smoothstep(0.0,1.0,t)
   body.rotation.x = lerpf(0.35,0.0,ease)
   right_arm.rotation.x = lerpf(1.45,-0.28,ease)
   left_arm.rotation.x = lerpf(-0.65,0.12,ease)
  return
 if source.chosen_pattern != "melee": return
 # Reach the real hit pose at the end of the warning, then recover from that
 # exact pose. The hammer head stays at body height rather than above the hero.
 var weight := 0.0
 if source.state == "windup":
  var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
  var gather := smoothstep(0.0,0.50,t)
  weight = smoothstep(0.50,1.0,t)
  body.rotation.x = lerpf(-0.28*gather,-0.28,weight)
  right_arm.rotation.x = lerpf(lerpf(-0.28,-2.25,gather),-0.902926,weight)
  right_arm.rotation.z = lerpf(-0.10,0.011491,weight)
  left_arm.rotation.x = lerpf(0.12,-0.65,gather)
 elif source.state == "recover":
  var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
  var ease := smoothstep(0.0,1.0,t)
  weight = 1.0-ease
  body.rotation.x = lerpf(-0.28,0.0,ease)
  right_arm.rotation.x = lerpf(-0.902926,-0.28,ease)
  right_arm.rotation.z = lerpf(0.011491,-0.10,ease)
  left_arm.rotation.x = lerpf(-0.65,0.12,ease)
 else:
  return
 hammer_grip.rotation = Vector3(0.138403,0,-1.050336)*weight
