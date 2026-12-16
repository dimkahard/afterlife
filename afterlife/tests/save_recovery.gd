extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var save = root.get_node("SaveSys")
	save.reset_all()
	save.data["meta"]["shards"] = 41
	save.save_game()
	save.data["meta"]["shards"] = 82
	save.save_game()
	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string("{not valid json")
	file.close()
	save.data = save._default_data()
	save.load_game()
	assert(save.meta()["shards"] == 41)
	print("PASS corrupted main loads last valid backup")
	save.data["meta"]["shards"] = 43
	save.save_game()
	file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	save.data = save._default_data()
	save.load_game()
	assert(save.meta()["shards"] == 41)
	print("PASS saving after recovery does not overwrite backup with corrupted main")
	quit(0)
