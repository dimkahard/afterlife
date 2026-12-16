extends "res://tests/skinned_hero_proxy_study.gd"
## Research-only CCD finger posing for one CC0 skeleton and one sword.
## No claim of hand-mesh contact, no use by the shipping player.
const FINGERS = {
 "index": .110, "middle": .133, "ring": .126, "pinky": .084, "thumb": .069,
}
var targets: Dictionary = {}
var raw_distances: Dictionary = {}

func sync(source, pos: Vector3, dt: float) -> void:
 skeleton.clear_bones_global_pose_override()
 super.sync(source,pos,dt)
 targets.clear()
 raw_distances.clear()
 if source.dead or source.weapon_id != "grave_sabre": return
 skeleton.force_update_all_bone_transforms()
 var socket_transform: Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose(_socket)
 var blade_transform := socket_transform * Transform3D(sword.basis,Vector3.ZERO)
 var a: Vector3 = blade_transform * Vector3(0,-.075,0)
 var b: Vector3 = blade_transform * Vector3(0,.115,0)
 for name_ in FINGERS:
  var upper := skeleton.find_bone(name_+"_upper_R")
  var lower := skeleton.find_bone(name_+"_lower_R")
  if upper < 0 or lower < 0: continue
  var upper_global: Vector3 = skeleton.to_global(skeleton.get_bone_global_pose(upper).origin)
  var t := clampf((upper_global-a).dot(b-a)/(b-a).length_squared(),0.04,.96)
  var center := a+(b-a)*t
  var radial := upper_global-center
  radial -= (b-a).normalized()*radial.dot((b-a).normalized())
  if radial.length_squared() < .000001: radial = blade_transform.basis.x.normalized()
  # Keep the tentative target outside the near side of the handle: a
  # centre-crossing target visibly drove fingertips through the grip.
  var target_world := center+radial.normalized()*.045
  var target: Vector3 = skeleton.to_local(target_world)
  targets[name_] = target
  var tip := _tip(lower,float(FINGERS[name_]))
  raw_distances[name_] = tip.distance_to(target)*skeleton.global_basis.get_scale().x
  for iteration in 5:
   _ccd_step(lower,lower,float(FINGERS[name_]),target,.38)
   _ccd_step(upper,lower,float(FINGERS[name_]),target,.38)

func _tip(lower: int, length: float) -> Vector3:
 return skeleton.get_bone_global_pose(lower) * Vector3(0,length,0)

func _ccd_step(joint: int, lower: int, length: float, target: Vector3, max_angle: float) -> void:
 var pose := skeleton.get_bone_global_pose(joint)
 var u := _tip(lower,length)-pose.origin
 var v := target-pose.origin
 if u.length_squared() < .0000001 or v.length_squared() < .0000001: return
 var turn := Quaternion(u.normalized(),v.normalized())
 var angle := turn.get_angle()
 if angle > max_angle: turn = Quaternion.IDENTITY.slerp(turn,max_angle/angle)
 pose.basis = Basis(turn)*pose.basis
 skeleton.set_bone_global_pose_override(joint,pose,1.0,true)
 skeleton.force_update_all_bone_transforms()
