extends SceneTree
## Numerical fingertip-target feasibility, not proof of skin/sword contact.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var player = arena.game.player
 player.set_physics_process(false)
 player.weapon_id = "grave_sabre"
 var proxy = load("res://tests/skinned_hero_grip_proxy_study.gd").new()
 arena.add_child(proxy)
 var raw_sum := 0.0
 var final_sum := 0.0
 var worst := 0.0
 var count := 0
 for direction in 8:
  player.aim_angle = direction*TAU/8.0
  for phase in ["windup","active","recover"]:
   player.attacking = true
   player.attack_phase = phase
   player.attack_timer = float(player._wpn()[phase])*.5
   proxy.sync(player,arena.to_3d(player.global_position),.016)
   for finger in proxy.FINGERS:
    var lower: int = proxy.skeleton.find_bone(finger+"_lower_R")
    var tip: Vector3 = proxy._tip(lower,float(proxy.FINGERS[finger]))
    var distance: float = tip.distance_to(proxy.targets[finger])*proxy.skeleton.global_basis.get_scale().x
    assert(is_finite(distance))
    raw_sum += float(proxy.raw_distances[finger])
    final_sum += distance
    worst = maxf(worst,distance)
    count += 1
 assert(count == 120 and final_sum < raw_sum)
 print("PASS exploratory finger CCD 120 targets: avg before=",raw_sum/count," avg after=",final_sum/count," worst=",worst," m; mesh contact not tested")
 proxy.queue_free()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
