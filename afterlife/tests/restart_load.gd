extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var records = root.get_node("SaveSys").get_echoes("test_arena")
	assert(records.size() == 1)
	assert(records[0]["geometry"] == "v1" and records[0]["e"][0][1] == "attack")
	print("PASS loaded recording in separate Godot process")
	quit()
