extends SceneTree
func _initialize(): call_deferred("run")
func key(action_name: String) -> InputEventAction:
 var ev := InputEventAction.new()
 ev.action = action_name
 ev.pressed = true
 return ev
func run():
 var save = root.get_node("SaveSys")
 var settings = root.get_node("Settings")
 save.reset_all()
 settings.reset_bindings()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 var enemy = get_nodes_in_group("enemies")[0]
 var player = game.player
 # World processes and the recorder must freeze, without creating a checkpoint.
 var disk := FileAccess.get_file_as_string("user://save.json")
 exp._input(key("pause"))
 assert(paused and game.mode == "paused" and game.pause_ui.get_parent() == exp and game.pause_ui.layer > exp.hud.layer)
 var initial_position: Vector2 = enemy.global_position
 var initial_age: float = enemy.age
 var record_count: int = game.recorder.samples.size()
 await create_timer(0.4,true).timeout
 assert(enemy.global_position == initial_position and enemy.age == initial_age and game.recorder.samples.size() == record_count)
 assert(FileAccess.get_file_as_string("user://save.json") == disk)
 # Open actual settings page, rebind attack, return while still paused.
 game.pause_ui.get_node("SettingsButton").pressed.emit()
 await process_frame
 assert(paused and game.mode == "settings_paused" and game.settings_overlay.get_parent() == exp)
 var screen = game.settings_overlay.get_node("SettingsScreen")
 screen.show_bindings()
 screen.get_node("Bind_attack").pressed.emit()
 assert(screen.pending_action == "attack")
 var ev := InputEventKey.new()
 ev.physical_keycode = KEY_K
 ev.pressed = true
 screen._input(ev)
 assert(screen.pending_action == "" and settings.key_name("attack") == "K")
 screen.on_back.call()
 await process_frame
 assert(paused and game.mode == "paused" and game.pause_ui.get_parent() == exp)
 exp._input(key("pause"))
 assert(not paused and game.mode == "game")
 var t: float = enemy.age
 await create_timer(0.2).timeout
 assert(enemy.age > t)
 # Pausing over a pending reward must preserve the modal and its disabled world.
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp + 10000,player,{})
 await process_frame
 await process_frame
 assert(game.pending_rewards.size() == 3 and game.world.process_mode == Node.PROCESS_MODE_DISABLED)
 var choice: String = game.pending_rewards[1]
 exp._input(key("pause"))
 assert(paused and game.pause_ui.layer > game.reward_layer.layer)
 exp._input(key("pause"))
 assert(not paused and game.world.process_mode == Node.PROCESS_MODE_DISABLED and game.pending_rewards.has(choice))
 game.reward_prompt.get_node("Reward_"+choice).pressed.emit()
 assert(game.world.process_mode == Node.PROCESS_MODE_PAUSABLE and game.pending_rewards.is_empty())
 # Return through actual pause button: persist chosen upgrade, release shared tree pause.
 exp._input(key("pause"))
 game.pause_ui.get_node("TitleButton").pressed.emit()
 await process_frame
 assert(not paused and main.mode == "menu" and not is_instance_valid(main.experiment_25d))
 assert(save.data.run.upgrades.has(choice) and FileAccess.get_file_as_string("user://save.json") != disk)
 main.continue_from_menu()
 await process_frame
 assert(main.experiment_25d.game.room_cleared and root.get_node("GameState").run_upgrades.has(choice))
 # Forced host removal while settings are open must not leave the tree paused.
 exp = main.experiment_25d
 game = exp.game
 exp._input(key("pause"))
 game.show_paused_settings()
 assert(paused)
 main.close_experimental_25d()
 await process_frame
 assert(not paused and main.mode == "menu")
 settings.reset_bindings()
 main.queue_free()
 await process_frame
 print("PASS 2.5D pause freeze, settings/rebinding, reward modal, checkpoint exit and forced cleanup")
 quit()
