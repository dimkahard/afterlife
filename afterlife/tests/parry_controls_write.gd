extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var s = root.get_node("Settings")
 s.reset_bindings()
 assert(s.rebind_key("parry",KEY_Z) == "")
 var button := InputEventJoypadButton.new()
 button.button_index = JOY_BUTTON_LEFT_SHOULDER
 button.pressed = true
 assert(s.rebind_pad("parry",button) == "")
 assert(s.rebind_key("attack",KEY_Z) != "")
 print("PASS parry bindings saved and conflicts rejected")
 quit()
