extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 assert(not settings.camera_25d_close and settings.language == "ru")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 assert(is_equal_approx(main.experiment_25d.camera.size,13.8))
 print("PASS saved wide-camera preference restored in separate process")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
