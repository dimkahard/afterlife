extends SceneTree
## Fault injection against a staged isolated XDG_DATA_HOME. Requires prepare step.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 assert(main.mode == "finale_25d" and save.data.finale.phase == "choice")
 var controller = main.finale_controller
 var disk_run = save.data.run.duplicate(true)
 assert(FileAccess.file_exists(save.BAK_PATH))
 assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(save.SAVE_PATH)) == OK)
 controller.screen._choose("throne")
 assert(controller.uncertain and controller.screen.chosen == "")
 assert(save.data.run == disk_run and save.data.meta.stats.wins == 0)
 controller.screen._choose("release")
 assert(controller.screen.chosen == "" and not FileAccess.file_exists(save.SAVE_PATH))
 assert(is_instance_valid(controller.screen._content.get_node_or_null("SaveError")))
 print("PASS uncertain missing main locks choice and avoids additional writes")
 main.queue_free()
 await process_frame
 quit()
