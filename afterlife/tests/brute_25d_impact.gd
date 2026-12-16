extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var brute = load("res://scripts/enemies/fighter.gd").new()
 brute.kind = "brute"
 game.world.add_child(brute)
 brute.set_physics_process(false)
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(600,350)
 brute.global_position = Vector2(665,350)
 brute.target = player
 brute._start_windup("impact")
 var zones: Array = []
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/enemies/danger_zone.gd"): zones.append(n)
 assert(zones.size() == 1)
 var zone = zones[0]
 zone.set_physics_process(false)
 assert(zone.source == brute and zone.global_position == player.global_position and zone.radius == 62.0)
 exp._sync_actors(0.01)
 var model = exp.proxies[brute.get_instance_id()].enemy_model
 model.sync(brute,exp.to_3d(brute.global_position),0.1,exp.camera)
 assert(model.animation_state == "windup" and zone.delay == brute.windup_total)
 exp._draw_telegraphs()
 var hp: float = player.hp
 zone._physics_process(zone.delay-0.01)
 assert(not zone.exploded and player.hp == hp)
 brute.timer = 0.000001
 model.sync(brute,exp.to_3d(brute.global_position),0.0,exp.camera)
 var hammer = model.model.find_child("Hammer head",true,false)
 var contact: Vector3 = hammer.global_position
 zone._physics_process(0.02)
 assert(zone.exploded and player.hp < hp)
 brute._resolve_windup([player])
 model.sync(brute,exp.to_3d(brute.global_position),0.0,exp.camera)
 assert(model.animation_state == "recover" and model.right_arm.rotation.x > 1.0)
 assert(contact.distance_to(hammer.global_position) < 0.001)
 print("PASS real Brute impact warning, delayed area damage and 3D attack phases")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
