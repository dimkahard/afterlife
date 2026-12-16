extends SceneTree
## Source states are staged; this is not a weapon-grip or combat balance test.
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
 var proxy = load("res://tests/skinned_hero_proxy_study.gd").new()
 arena.add_child(proxy)
 p.weapon_id = "grave_sabre"
 for direction in 8:
  p.aim_angle = TAU * direction/8.0
  for phase in ["windup","active","recover"]:
   p.attacking = true
   p.attack_phase = phase
   p.attack_timer = float(p._wpn()[phase])*.5
   proxy.sync(p,arena.to_3d(p.global_position),.016)
   await process_frame
   assert(proxy.animation_state == "attack_"+phase)
   assert(proxy.sword.visible and proxy.sword.global_position.is_finite())
   assert(proxy.sword.global_position.distance_to(proxy.hand_attachment.global_position) < .001)
   assert(absf(angle_difference(proxy.rotation.y,atan2(cos(p.aim_angle),sin(p.aim_angle)))) < .0001)
 p.attacking = false
 p.velocity = Vector2(100,0)
 proxy.sync(p,arena.to_3d(p.global_position),.1)
 assert(proxy.animation_state == "run")
 p.weapon_id = "reaper"
 proxy.sync(p,arena.to_3d(p.global_position),.1)
 assert(not proxy.sword.visible)
 p.dodging = true
 p.dodge_dir = Vector2.RIGHT
 proxy.sync(p,arena.to_3d(p.global_position),.1)
 assert(proxy.animation_state == "unsupported_dodge")
 p.dodging = false
 p.dead = true
 proxy.sync(p,arena.to_3d(p.global_position),.1)
 assert(proxy.animation_state == "death" and not proxy.sword.visible)
 assert(proxy.animator.assigned_animation == "human_male_death")
 proxy.queue_free()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS isolated CC0 proxy: real source-state mapping, 8 directions, 3 attack phases and socket; no grip audit")
 quit()
