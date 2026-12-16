extends SceneTree
## Structural study only: not gameplay, full animation, or a clipping audit.
func _initialize(): call_deferred("run")
func run():
 var p = load("res://assets/models/humanoid_costume_study.glb").instantiate()
 root.add_child(p)
 var sk: Skeleton3D = p.find_child("Skeleton3D",true,false)
 assert(sk != null and sk.get_bone_count() == 15)
 for name_ in ["pelvis","spine","head","upper_arm.L","forearm.L","hand.L","upper_arm.R","forearm.R","hand.R","thigh.L","shin.L","foot.L","thigh.R","shin.R","foot.R"]:
  assert(sk.find_bone(name_) >= 0)
 var hand := sk.find_bone("hand.R")
 var upper := sk.find_bone("upper_arm.R")
 var grip := BoneAttachment3D.new()
 grip.bone_name = "hand.R"
 sk.add_child(grip)
 await process_frame
 var original: Vector3 = sk.get_bone_global_pose(hand).origin
 var rest_rotation: Quaternion = sk.get_bone_pose_rotation(upper)
 assert(grip.position.distance_to(original) < .001)
 sk.set_bone_pose_rotation(upper,rest_rotation * Quaternion(Vector3.FORWARD,.55))
 sk.force_update_all_bone_transforms()
 await process_frame
 var moved: Vector3 = sk.get_bone_global_pose(hand).origin
 assert(moved.distance_to(original) > .05)
 assert(grip.position.distance_to(moved) < .001)
 sk.set_bone_pose_rotation(upper,rest_rotation)
 sk.force_update_all_bone_transforms()
 await process_frame
 assert(sk.get_bone_global_pose(hand).origin.distance_to(original) < .001)
 var mesh = p.find_child("Ashen humanoid*",true,false)
 assert(mesh is MeshInstance3D and mesh.skin != null)
 p.queue_free()
 await process_frame
 print("PASS 15 study bones, skin, actual hand attachment follows arm pose and restores")
 quit()
