extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var gs = root.get_node("GameState")
 save.data = save._default_data()
 save.data.meta.shards = 500
 assert(gs.learn_skill("iron_root") and gs.learn_skill("iron_will") and gs.learn_skill("blood_pact"))
 assert(save.data.meta.shards == 295)
 print("PASS skill tree saved to disk")
 quit(0)
