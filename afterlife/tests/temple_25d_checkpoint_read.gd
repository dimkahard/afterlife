extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 assert(save.data.run.room_index == 3)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.continue_from_menu()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 assert(exp.persistent_run and exp.resume_checkpoint and game.room_index == 3)
 assert(exp.temple_architecture.visible and not exp.catacomb_architecture.visible)
 assert(game.room_id() == "fixed_room_03" and game.GEOMETRY == "arena_1280x720_v1")
 # All room-03 actors have real 3D models and no new physics in the scenery.
 for actor in get_nodes_in_group("enemies"): actor.set_physics_process(false)
 seed(2913)
 var expected := randi()
 seed(2913)
 exp._sync_actors(0.01)
 assert(randi() == expected)
 for actor in get_nodes_in_group("enemies"):
  assert(exp.proxies.has(actor.get_instance_id()))
  assert(exp.proxies[actor.get_instance_id()].has("enemy_model"))
 for child in exp.temple_architecture.get_children(): assert(not child is CollisionObject3D)
 # A death/retry from temple must restore the catacomb presentation.
 game.player._die()
 await create_timer(1.8).timeout
 assert(game.mode == "death" and save.data.run == null)
 var ev := InputEventAction.new()
 ev.action = "interact"
 ev.pressed = true
 exp._input(ev)
 await process_frame
 assert(game.room_index == 0 and exp.visual_area == 0 and exp.catacomb_architecture.visible and not exp.temple_architecture.visible)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS temple fresh-process continue, enemy projections, geometry, RNG and retry visuals")
 quit()
