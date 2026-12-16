extends SceneTree
## Uses an isolated XDG_DATA_HOME. One error is intentionally induced.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 assert(save.save_game())
 var disk := FileAccess.get_file_as_string(save.SAVE_PATH)
 save.data.meta.shards = 77
 save.writes_suspended = true
 assert(not save.save_game() and FileAccess.get_file_as_string(save.SAVE_PATH) == disk)
 save.writes_suspended = false
 var tmp: String = ProjectSettings.globalize_path(save.TMP_PATH)
 if FileAccess.file_exists(save.TMP_PATH): DirAccess.remove_absolute(tmp)
 assert(DirAccess.make_dir_absolute(tmp) == OK)
 assert(not save.save_game()) # opening a directory as a temporary file must fail
 assert(FileAccess.get_file_as_string(save.SAVE_PATH) == disk)
 assert(DirAccess.remove_absolute(tmp) == OK)
 assert(save.save_game() and save._read_json(save.SAVE_PATH).meta.shards == 77)
 print("PASS save status reports suspension and temporary-file failure, then writes successfully")
 quit()
