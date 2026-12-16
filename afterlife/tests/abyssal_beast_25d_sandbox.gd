extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 save.data.meta.shards = 219
 save.save_game()
 var snapshot := JSON.stringify(save.data)
 var disk := FileAccess.get_file_as_string("user://save.json")
 state.souls = 91
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_beast()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 game.skip_reward_choice = true # this test focuses on another lifecycle
 assert(exp.boss_test and exp.boss_room_index == 8 and save.writes_suspended and game.mode == "game")
 assert(game.room_id() == "fixed_room_08" and game.recorder.geometry_id == "arena_1280x720_v1")
 var bosses = get_nodes_in_group("bosses")
 assert(bosses.size() == 1 and bosses[0].kind == "abyssal_beast" and bosses[0].hp == 750.0)
 var boss = bosses[0]
 boss.set_physics_process(false)
 exp._sync_actors(0.01)
 assert(exp.proxies[boss.get_instance_id()].enemy_model.get_script() == load("res://scripts/experimental/abyssal_beast_25d.gd"))
 var player = game.player
 boss.global_position = player.global_position + Vector2(45,0)
 exp.set_process(false)
 player.external_aim_point = boss.global_position
 player._read_aim()
 var hp: float = boss.hp
 var attack := InputEventAction.new()
 attack.action = "attack"
 attack.pressed = true
 player._unhandled_input(attack)
 await create_timer(0.35).timeout
 assert(boss.hp < hp and game.recorder.events.any(func(e): return e[1] == "attack" and e[2].get("resolved",false)))
 exp.set_process(true)
 player._die()
 await create_timer(1.8).timeout
 assert(game.mode == "death" and save.get_echoes("fixed_room_08").size() == 1)
 assert(save.get_echoes("fixed_room_00").is_empty() and save.get_echoes("fixed_room_02").is_empty())
 exp._restart()
 await process_frame
 assert(game.room_id() == "fixed_room_08" and state.active_echo_count == 1)
 assert(get_nodes_in_group("echoes").size() == 1 and get_nodes_in_group("bosses").size() == 1)
 # Forced victory checks only room lifecycle and isolation, not boss balance.
 var retry_boss = get_nodes_in_group("bosses")[0]
 retry_boss.set_physics_process(false)
 retry_boss.take_damage(retry_boss.hp+1,game.player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and game.pending_rewards.is_empty())
 exp._restart()
 await process_frame
 assert(game.room_id() == "fixed_room_08" and not game.room_cleared)
 assert(get_nodes_in_group("bosses").size() == 1 and get_nodes_in_group("bosses")[0].hp == 750.0)
 main.close_experimental_25d()
 await process_frame
 assert(JSON.stringify(save.data) == snapshot and not save.writes_suspended)
 assert(state.souls == 91 and FileAccess.get_file_as_string("user://save.json") == disk)
 print("PASS Beast sandbox entry, real recorded hit, death/retry room-specific Echo, forced victory/retry and save isolation")
 main.queue_free()
 await process_frame
 quit()
