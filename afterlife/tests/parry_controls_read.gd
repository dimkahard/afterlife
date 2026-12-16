extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var s = root.get_node("Settings")
 assert(s.key_bindings.parry == KEY_Z and s.pad_bindings.parry.button == JOY_BUTTON_LEFT_SHOULDER)
 var key := InputEventKey.new()
 key.physical_keycode = KEY_Z
 key.pressed = true
 assert(key.is_action_pressed("parry"))
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.show_settings()
 await process_frame
 var screen = game.ui.get_node("SettingsScreen")
 screen.show_bindings()
 await process_frame
 assert(screen.get_node("Bind_parry").text.contains("Z"))
 screen.show_gamepad_bindings()
 await process_frame
 assert(screen.get_node("PadBind_parry"))
 s.reset_bindings()
 game.queue_free()
 await process_frame
 print("PASS parry bindings loaded and shown in both control screens")
 quit()
