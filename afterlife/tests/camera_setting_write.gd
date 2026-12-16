extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.language = "ru"
 settings.camera_25d_close = true
 var screen = load("res://scripts/ui/settings_screen.gd").new()
 root.add_child(screen)
 await process_frame
 var button = screen.get_node("Camera25DOption")
 assert(button.text.contains("БЛИЖЕ"))
 button.pressed.emit()
 assert(not settings.camera_25d_close and screen.get_node("Camera25DOption").text.contains("ОБЗОР"))
 var cf := ConfigFile.new()
 assert(cf.load("user://settings.cfg") == OK and not cf.get_value("video","camera_25d_close",true))
 print("PASS localized 2.5D camera setting updates UI and writes config")
 screen.queue_free()
 await process_frame
 quit(0)
