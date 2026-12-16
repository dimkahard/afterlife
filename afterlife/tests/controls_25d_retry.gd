extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var s = root.get_node("Settings")
 s.reset_bindings()
 assert(s.rebind_key("interact", KEY_Z) == "")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.game.room_cleared = true
 exp.game.player.global_position = Vector2(120, 150)
 exp._process(0.01)
 assert(exp.instructions.text.contains("[Z]"))
 exp._process(0.01)
 assert(exp.instructions.text.count("[Z]") == 1)
 var old_player = exp.game.player
 var key := InputEventKey.new()
 key.physical_keycode = KEY_Z
 key.pressed = true
 exp._input(key)
 assert(exp.game.player != old_player and exp.game.room_index == 1)
 print("PASS 2.5D room transition follows remapped interaction")
 main.close_experimental_25d()
 s.reset_bindings()
 main.queue_free()
 await process_frame
 quit(0)
