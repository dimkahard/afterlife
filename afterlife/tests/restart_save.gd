extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var saves = root.get_node("SaveSys")
	saves.reset_all()
	saves.add_echo("test_arena", {"v":1,"room":"test_arena","geometry":"v1","t":1.0,"s":[[0,5,6,0,"idle"],[1,10,6,0,"run"]],"e":[[0.5,"attack",{"aim":0}]]})
	print("PASS wrote persistent recording")
	quit()
