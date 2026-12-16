extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 assert(settings.blood_enabled and not settings.dismemberment_enabled and not settings.gore_visible())
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.show_settings()
 await process_frame
 var screen = game.ui.get_node("SettingsScreen")
 var option = screen.get_node("DismembermentOption")
 assert(option and (option.text.contains("OFF") or option.text.contains("ВЫКЛ")))
 option.pressed.emit()
 await process_frame
 assert(settings.dismemberment_enabled and settings.gore_visible())
 settings.blood_enabled = false
 assert(not settings.gore_visible())
 settings.blood_enabled = true
 settings.dismemberment_enabled = true
 settings.save_settings()
 game.queue_free()
 await process_frame
 print("PASS independent option restored and visible; disabling blood also disables gore")
 quit()
