extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var gs = root.get_node("GameState")
 assert(save.data.meta.shards == 0 and gs.skill_learned("ashen_nova") and gs.ability_available("ashen_nova"))
 print("PASS Nova restored from disk in new process")
 quit(0)
