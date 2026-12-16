extends SceneTree
## CC0 source animation feasibility: checks socket and skeleton movement only.
## It does not prove grip contact or a real fight.
func _initialize(): call_deferred("run")
func run():
 var study = load("res://assets/models/cc0_modular_hero_study.glb").instantiate()
 root.add_child(study)
 var sk: Skeleton3D = study.find_child("Skeleton3D",true,false)
 var anim: AnimationPlayer = study.find_child("AnimationPlayer",true,false)
 assert(sk != null and sk.get_bone_count() == 43 and anim != null)
 for name_ in ["human_male_idle_combat_main_hand_melee","human_male_run","human_male_cast_main_hand_melee"]:
  assert(anim.has_animation(name_))
 var socket: int = sk.find_bone("wep_pos_R")
 var finger: int = sk.find_bone("index_lower_R")
 assert(socket >= 0 and finger >= 0)
 var mount := BoneAttachment3D.new()
 mount.bone_name = "wep_pos_R"
 sk.add_child(mount)
 var blade = load("res://scripts/experimental/rare_weapon_25d.gd").build("grave_sabre")
 mount.add_child(blade)
 var max_socket_travel = 0.0
 var max_finger_travel = 0.0
 for clip in ["human_male_idle_combat_main_hand_melee","human_male_run","human_male_cast_main_hand_melee"]:
  anim.play(clip)
  anim.seek(0,true)
  await process_frame
  var first: Vector3 = sk.get_bone_global_pose(socket).origin
  var first_finger: Vector3 = sk.get_bone_global_pose(finger).origin
  var duration = anim.get_animation(clip).length
  assert(duration > .05)
  for i in 21:
   anim.seek(duration * float(i)/20.0, true)
   await process_frame
   var socket_pos: Vector3 = sk.get_bone_global_pose(socket).origin
   var finger_pos: Vector3 = sk.get_bone_global_pose(finger).origin
   assert(socket_pos.is_finite() and finger_pos.is_finite())
   assert(mount.position.distance_to(socket_pos) < .001)
   assert(blade.global_position.distance_to(mount.global_position) < .001)
   max_socket_travel = maxf(max_socket_travel, socket_pos.distance_to(first))
   max_finger_travel = maxf(max_finger_travel, finger_pos.distance_to(first_finger))
 assert(max_socket_travel > .1 and max_finger_travel > .1)
 study.queue_free()
 await process_frame
 print("PASS source CC0 clips: 63 sampled poses, finger/socket bones and rigid mount; contact not tested")
 quit()
