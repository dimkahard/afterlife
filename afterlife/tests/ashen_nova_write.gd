extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var gs = root.get_node("GameState")
 save.data = save._default_data()
 save.data.meta.shards = 365
 for id in ["iron_root","iron_will","blood_pact","ashen_nova"]: assert(gs.learn_skill(id))
 assert(save.data.meta.shards == 0)
 print("PASS Nova purchase persisted")
 quit(0)
