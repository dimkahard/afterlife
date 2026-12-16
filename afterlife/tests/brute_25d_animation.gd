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
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 var brute = load("res://scripts/enemies/fighter.gd").new()
 brute.kind = "brute"
 game.world.add_child(brute)
 brute.set_physics_process(false)
 brute.global_position = Vector2(450,350)
 brute.target = game.player
 brute.state = "chase"
 var hp: float = brute.hp
 var position_before: Vector2 = brute.global_position
 var rec := JSON.stringify(game.recorder.to_dict())
 seed(98321)
 var expected := randi()
 seed(98321)
 exp._sync_actors(0.01)
 var actual := randi()
 assert(actual == expected and brute.hp == hp and brute.global_position == position_before)
 assert(JSON.stringify(game.recorder.to_dict()) == rec)
 var proxy: Dictionary = exp.proxies[brute.get_instance_id()]
 assert(proxy.has("enemy_model") and not proxy.has("body"))
 var model = proxy.enemy_model
 assert(model.get_script() == load("res://scripts/experimental/brute_25d.gd"))
 assert(model.model.find_child("Hammer head",true,false) and model.left_knee and model.right_knee)
 assert(model.bar.visible and is_equal_approx(model.bar_fill.scale.x,1.0))
 brute.hp *= 0.5
 brute.state = "windup"
 brute.chosen_pattern = "impact"
 brute.attack_point = brute.global_position + Vector2(100,0)
 brute.windup_total = 0.75
 brute.timer = 0.1
 model.sync(brute,exp.to_3d(brute.global_position),0.01,exp.camera)
 assert(is_equal_approx(model.bar_fill.scale.x,0.5) and model.right_arm.rotation.x < -1.5)
 assert(absf(model.last_angle-PI/2) < 0.01)
 brute.state = "recover"
 brute.timer = brute.recover
 model.sync(brute,exp.to_3d(brute.global_position),0.01,exp.camera)
 assert(model.right_arm.rotation.x > 1.0)
 var second = load("res://scripts/enemies/fighter.gd").new()
 second.kind = "brute"
 game.world.add_child(second)
 second.set_physics_process(false)
 exp._sync_actors(0.01)
 var other = exp.proxies[second.get_instance_id()].enemy_model
 var a = model.model.find_child("Hammer head",true,false)
 var b = other.model.find_child("Hammer head",true,false)
 assert(a.mesh == b.mesh and a.material_override == b.material_override)
 brute.dead = true
 model.sync(brute,exp.to_3d(brute.global_position),0.01,exp.camera)
 model.sync(brute,exp.to_3d(brute.global_position),0.3,exp.camera)
 assert(model.animation_state == "death" and not model.bar.visible and model.stance.rotation.x > 0.5)
 var id: int = brute.get_instance_id()
 brute.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 print("PASS Brute 3D projection, RNG and recording isolation, attack, health, shared resources, death and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
