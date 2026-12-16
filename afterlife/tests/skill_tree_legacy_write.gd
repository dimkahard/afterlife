extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.data = save._default_data()
 save.data.meta.erase("skills")
 save.data.meta.erase("legacy_skill_abilities")
 save.data.meta.shards = 71
 save.data.echoes = {"fixed_room_00":[{"example":"keep"}]}
 save.save_game()
 print("PASS old-format save written")
 quit(0)
