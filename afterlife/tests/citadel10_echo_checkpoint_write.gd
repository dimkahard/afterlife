extends SceneTree
## Stage room 10; use a real damage event and real death to persist its Echo,
## then stage the room checkpoint for loading in the next process.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 game.room_index = 10
 game.make_room()
 exp._sync_area_visuals()
 var p = game.player
 p.set_physics_process(false)
 var victims = get_nodes_in_group("enemies")
 for e in victims: e.set_physics_process(false)
 var enemy = victims[0]
 p.global_position = Vector2(550,360)
 enemy.global_position = Vector2(595,360)
 enemy.age = 1.5
 p.aim_angle = 0.0
 game.recorder.tick(0.1,p.global_position,0,"idle",Vector2.ZERO)
 var hp: float = enemy.hp
 p._try_light()
 p.attack_timer = 0.000001
 p._update_timers(0.0001)
 assert(enemy.hp < hp and game.recorder.events.any(func(e): return e[1] == "attack" and e[2].get("resolved",false)))
 game.recorder.tick(0.1,p.global_position,0,"idle",Vector2.ZERO)
 p._die()
 await create_timer(1.8).timeout
 assert(game.mode == "death" and save.get_echoes("fixed_room_10").size() == 1)
 var ev := InputEventAction.new()
 ev.action = "interact"
 ev.pressed = true
 exp._input(ev)
 await process_frame
 assert(game.room_index == 0 and save.data.run.room_index == 0)
 game.room_index = 10
 game.make_room()
 exp._sync_area_visuals()
 assert(save.data.run.room_index == 10 and get_nodes_in_group("echoes").size() == 1)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS room-10 real hit and death committed a compatible Echo and checkpoint")
 quit()
