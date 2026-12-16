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
 var p = exp.game.player
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 p.global_position = Vector2(640,360)
 var start: Vector2 = p.global_position
 Input.action_press("move_right")
 p._try_dodge()
 Input.action_release("move_right")
 assert(p.dodging and p.dodge_dir.x > 0.9)
 for i in 8: await physics_frame
 assert(p.dodging and p.global_position.x > start.x+15.0 and absf(p.global_position.y-start.y)<1.0)
 exp._sync_actors(0.0)
 var hero = exp.proxies[p.get_instance_id()].model
 assert(hero.animation_state == "dodge" and hero.roll_pivot.rotation.x > 0.0)
 assert(exp.game.recorder.events.any(func(ev): return ev[1] == "dodge"))
 for i in 24: await physics_frame
 exp._sync_actors(0.0)
 assert(not p.dodging and hero.roll_pivot.rotation.x == 0.0)
 print("PASS real dodge input moves simulation, records Echo event and drives 3D roll until completion")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
