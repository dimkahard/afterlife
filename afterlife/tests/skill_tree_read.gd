extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var gs = root.get_node("GameState")
 assert(save.data.meta.shards == 295 and gs.skill_learned("iron_root") and gs.skill_learned("iron_will") and gs.skill_learned("blood_pact"))
 assert(gs.ability_available("blood_pact") and not gs.ability_available("abyssal_wave"))
 gs.recompute_stats()
 assert(gs.stats.max_hp == 112 and gs.stats.defense == 1)
 print("PASS skill tree restored in new process")
 quit(0)
