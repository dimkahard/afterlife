extends SceneTree
func _initialize(): call_deferred("run")
func key(name_: String) -> InputEventAction:
 var e := InputEventAction.new()
 e.action = name_
 e.pressed = true
 return e
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 save.data.meta.shards = 612
 save.save_game()
 var before: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var player = game.player
 player.set_physics_process(false)
 assert(not game.skip_reward_choice)
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp+10000,player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and game.pending_rewards.size() == 3)
 assert(game.world.process_mode == Node.PROCESS_MODE_DISABLED)
 assert(game.reward_layer.get_parent() == exp and game.reward_prompt.get_parent() == game.reward_layer)
 var choices: Array = game.pending_rewards.duplicate()
 assert(save.data.run.pending_rewards == choices and save.data.run.cleared)
 var initial_stamina: float = player.stamina
 var current = player
 exp._input(key("interact"))
 exp._input(key("inventory"))
 exp._input(key("attack"))
 assert(game.player == current and game.room_index == 0 and game.mode == "game" and player.stamina == initial_stamina)
 assert(game.pending_rewards == choices and not player.attacking)
 # Choose the SECOND offered upgrade via the actual UI button callback.
 var id: String = choices[1]
 var card = game.reward_prompt.get_node("Reward_"+id)
 card.pressed.emit()
 assert(game.pending_rewards.is_empty() and state.run_upgrades.has(id))
 assert(game.world.process_mode == Node.PROCESS_MODE_PAUSABLE)
 assert(game.reward_layer == null and save.data.run.pending_rewards.is_empty())
 assert(save.data.run.upgrades.has(id))
 player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 await process_frame
 assert(game.room_id() == "fixed_room_01" and state.run_upgrades.has(id) and save.data.run.room_index == 1)
 main.close_experimental_25d()
 await process_frame
 assert(save.data == before and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS 2.5D real choice modal, blocked combat, selected upgrade, checkpoint and save isolation")
 quit()
