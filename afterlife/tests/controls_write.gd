extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var s = root.get_node("Settings")
 s.reset_bindings()
 assert(s.rebind_key("attack",KEY_G) == "")
 var old_mouse := InputEventMouseButton.new()
 old_mouse.button_index = MOUSE_BUTTON_LEFT
 old_mouse.pressed = true
 assert(not old_mouse.is_action_pressed("attack"))
 var key := InputEventKey.new()
 key.physical_keycode = KEY_G
 key.pressed = true
 assert(key.is_action_pressed("attack"))
 assert(s.rebind_mouse("interact",MOUSE_BUTTON_LEFT) == "")
 assert(old_mouse.is_action_pressed("interact"))
 assert(s.rebind_mouse("dodge",MOUSE_BUTTON_RIGHT) != "")
 assert(s.rebind_key("pause",KEY_P) == "")
 assert(s.rebind_key("curse_altar",KEY_V) == "")
 assert(s.rebind_key("move_up",KEY_ESCAPE) != "")
 var pad := InputEventJoypadButton.new()
 pad.button_index = JOY_BUTTON_LEFT_SHOULDER
 pad.pressed = true
 assert(s.rebind_pad("dodge",pad) == "")
 assert(pad.is_action_pressed("dodge"))
 assert(s.rebind_pad("attack",pad) != "")
 var trigger := InputEventJoypadMotion.new()
 trigger.axis = JOY_AXIS_TRIGGER_RIGHT
 trigger.axis_value = 1.0
 assert(trigger.is_action_pressed("attack")) # unchanged gamepad attack
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 key.pressed = true
 game.player._unhandled_input(key)
 assert(game.player.attacking)
 print("PASS keyboard/mouse/controller rebind, actual attack action, conflicts, protected Escape")
 game.queue_free()
 await process_frame
 quit(0)
