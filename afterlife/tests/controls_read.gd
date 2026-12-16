extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var s = root.get_node("Settings")
 assert(s.key_bindings.attack == KEY_G and s.key_bindings.pause == KEY_P)
 assert(s.key_bindings.interact.type == "mouse")
 var mouse := InputEventMouseButton.new()
 mouse.button_index = MOUSE_BUTTON_LEFT
 mouse.pressed = true
 assert(mouse.is_action_pressed("interact") and not mouse.is_action_pressed("attack"))
 var pad := InputEventJoypadButton.new()
 pad.button_index = JOY_BUTTON_LEFT_SHOULDER
 pad.pressed = true
 assert(pad.is_action_pressed("dodge"))
 assert(s.pad_bindings.dodge.button == JOY_BUTTON_LEFT_SHOULDER)
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.show_settings()
 await process_frame
 var screen = game.ui.get_node("SettingsScreen")
 screen.show_bindings()
 await process_frame
 assert(screen.get_node("Bind_attack").text.contains("G"))
 screen.show_gamepad_bindings()
 await process_frame
 assert(screen.get_node("PadBind_dodge").text.contains(s.pad_name("dodge")))
 s.reset_bindings()
 assert(s.key_bindings.is_empty() and s.pad_bindings.is_empty())
 assert(mouse.is_action_pressed("attack") and not mouse.is_action_pressed("interact"))
 var escape := InputEventKey.new()
 escape.physical_keycode = KEY_ESCAPE
 escape.pressed = true
 assert(escape.is_action_pressed("pause"))
 print("PASS separate-process reload, visible bindings, reset restores defaults")
 game.queue_free()
 await process_frame
 quit(0)
