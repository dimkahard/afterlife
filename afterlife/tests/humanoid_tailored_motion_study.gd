extends SceneTree
## Structural motion sanity test only; it does not test skinned contact or art.
func _initialize(): call_deferred("run")
func run():
 var study = load("res://assets/models/humanoid_tailored_study.glb").instantiate()
 root.add_child(study)
 var sk: Skeleton3D = study.find_child("Skeleton3D", true, false)
 assert(sk != null and sk.get_bone_count() == 15)
 var upper = sk.find_bone("upper_arm.R")
 var lower = sk.find_bone("forearm.R")
 var hand = sk.find_bone("hand.R")
 assert(upper >= 0 and lower >= 0 and hand >= 0)
 var upper_rest = sk.get_bone_pose_rotation(upper)
 var lower_rest = sk.get_bone_pose_rotation(lower)
 var attachment := BoneAttachment3D.new()
 attachment.bone_name = "hand.R"
 sk.add_child(attachment)
 var mount := Node3D.new()
 attachment.add_child(mount)
 var hand_basis: Basis = sk.get_bone_global_rest(hand).basis
 mount.basis = hand_basis.inverse()
 mount.position = hand_basis.inverse() * Vector3(.025, -.045, 0)
 var blade = load("res://scripts/experimental/rare_weapon_25d.gd").build("grave_sabre")
 mount.add_child(blade)
 await process_frame
 var initial = sk.get_bone_global_pose(hand).origin
 var max_movement = 0.0
 for n in range(33):
  var t: float = float(n)/32.0
  sk.set_bone_pose_rotation(upper, upper_rest * Quaternion(Vector3.FORWARD, -.8*sin(PI*t)))
  sk.set_bone_pose_rotation(lower, lower_rest * Quaternion(Vector3.RIGHT, .6*sin(PI*t)))
  sk.force_update_all_bone_transforms()
  await process_frame
  var pos: Vector3 = sk.get_bone_global_pose(hand).origin
  assert(pos.is_finite() and blade.global_position.is_finite())
  assert(attachment.position.distance_to(pos) < .001)
  assert(absf(blade.global_position.distance_to(attachment.global_position) - Vector3(.025,-.045,0).length()) < .001)
  max_movement = maxf(max_movement, pos.distance_to(initial))
 assert(max_movement > .05)
 assert(sk.get_bone_global_pose(hand).origin.distance_to(initial) < .001)
 study.queue_free()
 await process_frame
 print("PASS 33 staged arm poses: finite bone transforms and rigid sword mount (no hand-contact audit)")
 quit()
