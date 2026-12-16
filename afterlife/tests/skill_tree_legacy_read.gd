extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var gs = root.get_node("GameState")
 assert(save.data.meta.shards == 71 and save.data.echoes.fixed_room_00[0].example == "keep")
 assert(gs.ability_available("blood_pact") and gs.ability_available("abyssal_wave") and gs.ability_available("soul_drain"))
 assert(not gs.can_learn_skill("blood_pact"))
 assert(not gs.skill_learned("iron_root") and gs.stats.max_hp == 100)
 save.save_game()
 save.load_game()
 assert(gs.ability_available("abyssal_wave") and save.data.echoes.fixed_room_00[0].example == "keep")
 print("PASS old save migrated without losing abilities, shards or echoes")
 quit(0)
