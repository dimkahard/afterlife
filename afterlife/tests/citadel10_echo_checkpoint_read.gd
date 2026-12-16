extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 assert(save.data.run.room_index == 10 and save.get_echoes("fixed_room_10").size() == 1)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.continue_from_menu()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var echoes = get_nodes_in_group("echoes")
 assert(game.room_index == 10 and exp.visual_area == 3 and echoes.size() == 1)
 var echo = echoes[0]
 echo.set_physics_process(false)
 assert(echo.recording.room_id == "fixed_room_10" and echo.recording.geometry_id == "arena_1280x720_v1")
 var event: Array = []
 for ev in echo.recording.events:
  if ev[1] == "attack" and ev[2].get("resolved",false): event = ev
 assert(not event.is_empty())
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 var enemy = get_nodes_in_group("enemies")[0]
 enemy.age = 1.5
 echo.global_position = Vector2(550,360)
 enemy.global_position = Vector2(595,360)
 var hp: float = enemy.hp
 var idx: int = echo.recording.events.find(event)
 echo._fire_event(idx,event)
 echo._swing_timer = 0.05
 echo._update_swing_hit()
 assert(enemy.hp < hp)
 exp._sync_actors(0)
 assert(exp.proxies.has(echo.get_instance_id()) and exp.proxies[echo.get_instance_id()].has("echo_model"))
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS fresh-process Citadel checkpoint loads recorded Echo and its actual damaging replay")
 quit()
