extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var gs = root.get_node("GameState")
 save.data = save._default_data()
 save.writes_suspended = true
 save.data.meta.shards = 1000
 assert(not gs.ability_available("ashen_nova") and not gs.can_learn_skill("ashen_nova"))
 assert(gs.learn_skill("iron_root") and gs.learn_skill("iron_will"))
 assert(not gs.can_learn_skill("ashen_nova"))
 assert(gs.learn_skill("blood_pact"))
 assert(gs.learn_skill("ashen_nova") and gs.ability_available("ashen_nova"))
 assert(save.data.meta.shards == 635 and not gs.learn_skill("ashen_nova"))
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 assert(main._next_available_skill(4,1) == 5)
 main.choice_e = 5
 main.start_game()
 assert(gs.abilities.e == "ashen_nova")
 main.write_checkpoint()
 assert(save.data.run.abilities.e == "ashen_nova")
 save.data = save._default_data()
 save.data.meta.shards = 200
 save.data.meta.legacy_skill_abilities = ["blood_pact", "abyssal_wave", "soul_drain"]
 assert(not gs.can_learn_skill("blood_pact") and gs.skill_requirement_met("blood_pact"))
 assert(gs.can_learn_skill("ashen_nova") and gs.learn_skill("ashen_nova"))
 print("PASS Nova prerequisites, costs, equip, checkpoint and old-save branch access")
 main.queue_free()
 await process_frame
 quit(0)
