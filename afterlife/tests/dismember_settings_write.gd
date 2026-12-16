extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.blood_enabled = true
 settings.dismemberment_enabled = false
 settings.save_settings()
 assert(not settings.gore_visible())
 print("PASS independent dismemberment option saved")
 quit()
