extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 137
 save.save_game()
 var disk_before := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 var player = game.player
 player.set_physics_process(false)
 player.aim_angle = 0.0
 game.recorder.tick(0.1,player.global_position,player.aim_angle,"idle",Vector2.ZERO)
 player._try_parry()
 assert(game.recorder.events.any(func(ev): return ev[1] == "parry"))
 var recorded_pos: Vector2 = player.global_position
 game.recorder.tick(0.08,player.global_position,player.aim_angle,"idle",Vector2.ZERO)
 player._die()
 await create_timer(1.8).timeout
 assert(game.mode == "death")
 var saved = save.get_echoes("fixed_room_00")
 assert(not saved.is_empty() and saved.back().e.any(func(ev): return ev[1] == "parry"))
 exp._restart()
 await process_frame
 var echoes = get_nodes_in_group("echoes").filter(func(e): return not e.is_queued_for_deletion())
 assert(echoes.size() >= 1)
 var echo = echoes[0]
 echo.set_physics_process(false)
 # The automatically-spawned Echo runs the recorded event on its own timeline.
 if echo._event_idx == 0:
  var event_time: float = float(echo.recording.events[0][0])
  echo._physics_process(maxf(0.001,(event_time-float(echo._time))/float(echo.replay_speed)+0.01))
 assert(echo._parry_timer > echo.ParryRules.DURATION-echo.ParryRules.WINDOW)
 var enemy = get_nodes_in_group("enemies").filter(func(e): return not e.is_queued_for_deletion())[0]
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 echo.global_position = recorded_pos
 enemy.global_position = recorded_pos + Vector2(35,0)
 enemy.target = echo
 enemy._start_windup("melee")
 var hp: float = echo.hp
 enemy._resolve_windup([echo])
 assert(echo.hp == hp and echo._parry_consumed)
 main.close_experimental_25d()
 await process_frame
 assert(FileAccess.get_file_as_string("user://save.json") == disk_before)
 print("PASS sandbox parry recording, death, retry, spawned Echo blocks a real melee, disk save isolated")
 main.queue_free()
 await process_frame
 quit()
