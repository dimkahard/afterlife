extends SceneTree
## Diagnostic only. This intentionally reports alignment, it does not assert
## that the candidate hits or that fingers grip the sword.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var p = arena.game.player
 p.set_physics_process(false)
 p.weapon_id = "grave_sabre"
 p.attacking = true
 p.attack_phase = "active"
 var proxy = load("res://tests/skinned_hero_proxy_study.gd").new()
 arena.add_child(proxy)
 var min_dot := 1.0
 var max_dot := -1.0
 var pointing_back := 0
 var samples := 0
 var hit_min := 1.0
 var finger_max := 0.0
 for direction in 8:
  p.aim_angle = direction*TAU/8
  for i in 9:
   p.attack_timer = float(p._wpn().active)*(1.0-float(i)/8.0)
   proxy.sync(p,arena.to_3d(p.global_position),.016)
   await process_frame
   var hilt: Vector3 = proxy.sword.to_global(Vector3.ZERO)
   var tip: Vector3 = proxy.sword.to_global(Vector3(0,1.29,0))
   var v := Vector2(tip.x-hilt.x,tip.z-hilt.z)
   if v.length() < .0001: continue
   var dot := v.normalized().dot(Vector2.from_angle(p.aim_angle))
   if i == 0:
    var aim := Vector2.from_angle(p.aim_angle)
    var destination := Vector2(proxy.global_position.x,proxy.global_position.z)+aim*(45.0/64.0)
    var actual_from_hand := destination-Vector2(hilt.x,hilt.z)
    var aligned := v.normalized().dot(actual_from_hand.normalized())
    hit_min = minf(hit_min,aligned)
    var a: Vector3 = proxy.sword.to_global(Vector3(0,-.08,0))
    var b: Vector3 = proxy.sword.to_global(Vector3(0,.13,0))
    for finger_name in ["index_upper_R","middle_upper_R","ring_upper_R","pinky_upper_R","thumb_upper_R"]:
     var bone: int = proxy.skeleton.find_bone(finger_name)
     var finger: Vector3 = proxy.skeleton.to_global(proxy.skeleton.get_bone_global_pose(bone).origin)
     var t: float = clampf((finger-a).dot(b-a)/(b-a).length_squared(),0.0,1.0)
     finger_max = maxf(finger_max,finger.distance_to(a+(b-a)*t))
   min_dot = minf(min_dot,dot)
   max_dot = maxf(max_dot,dot)
   if dot < 0.0: pointing_back += 1
   samples += 1
 print("DIAGNOSTIC candidate 72 poses: hit-min=",hit_min," max finger-anchor distance=",finger_max," late backwards=",pointing_back," min=",min_dot," max=",max_dot)
 assert(samples == 72 and hit_min > .995)
 proxy.queue_free()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
