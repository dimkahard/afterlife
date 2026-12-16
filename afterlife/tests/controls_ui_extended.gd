extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var s = root.get_node("Settings")
 s.reset_bindings()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.show_settings()
 await process_frame
 var screen = game.ui.get_node("SettingsScreen")
 screen.show_bindings()
 await process_frame
 assert(screen.get_node("Bind_attack") and screen.get_node("Bind_curse_altar") and screen.get_node("Bind_pause"))
 # Mouse 4 is free; capture it for light attack, preserving the controller.
 screen.pending_action = "attack"
 var mouse := InputEventMouseButton.new()
 mouse.button_index = MOUSE_BUTTON_XBUTTON1
 mouse.pressed = true
 screen._input(mouse)
 assert(mouse.is_action_pressed("attack"))
 assert(s.key_name("attack") != "—")
 screen.show_gamepad_bindings()
 await process_frame
 screen.pending_action = "dodge"
 var pad := InputEventJoypadButton.new()
 pad.button_index = JOY_BUTTON_LEFT_SHOULDER
 pad.pressed = true
 screen._input(pad)
 assert(pad.is_action_pressed("dodge") and screen.page == "gamepad")
 # Reserved/conflicting inputs do not silently change another action.
 screen.pending_action = "attack"
 screen._input(pad)
 assert(screen.pending_action == "attack")
 var cancel := InputEventKey.new()
 cancel.keycode = KEY_ESCAPE
 cancel.pressed = true
 screen._input(cancel)
 assert(screen.pending_action == "")
 s.reset_bindings()
 game.show_menu()
 await process_frame
 game.start_game()
 await process_frame
 await physics_frame
 assert(game.tip_label.text == "")
 game.spawn_loot({"v":1,"base":"ring","rarity":"rare","affix":"might"},game.player.global_position + Vector2(20,0))
 await physics_frame
 assert(not game.tip_label.text.contains("F:") and not game.tip_label.text.contains("Tab"))
 print("PASS mouse/gamepad UI capture, conflict/cancel, no gameplay control legend")
 game.queue_free()
 await process_frame
 quit(0)
