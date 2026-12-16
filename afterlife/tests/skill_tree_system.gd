extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var gs = root.get_node("GameState")
 var save = root.get_node("SaveSys")
 save.data = save._default_data()
 save.writes_suspended = true
 save.data.meta.shards = 500
 gs.in_run = false
 gs.weapon_id = "broken_blade"
 gs.run_upgrades = []
 gs.artifacts = []
 gs.curses = []
 gs.recompute_stats()
 var base_hp: float = gs.stats.max_hp
 var base_defense: float = gs.stats.defense
 var base_stamina: float = gs.stats.max_stamina
 assert(gs.ability_available("soul_strike") and gs.ability_available("phantom_blade"))
 assert(not gs.ability_available("blood_pact"))
 assert(not gs.learn_skill("iron_will") and not gs.learn_skill("invalid"))
 assert(gs.learn_skill("iron_root") and gs.stats.max_hp == base_hp + 12)
 assert(not gs.learn_skill("iron_root") and save.data.meta.shards == 465)
 assert(gs.learn_skill("iron_will") and gs.stats.defense == base_defense + 1)
 assert(gs.learn_skill("blood_pact") and gs.ability_available("blood_pact"))
 assert(save.data.meta.shards == 295)
 assert(gs.learn_skill("soul_root") and gs.stats.max_stamina == base_stamina+10)
 assert(gs.learn_skill("soul_flow") and is_equal_approx(gs.stats.ability_cost_mult,0.92))
 assert(gs.learn_skill("echo_root") and gs.learn_skill("echo_bond"))
 assert(gs.stats.echo_hp == 12 and is_equal_approx(gs.stats.echo_dmg,0.08))
 var before: Dictionary = gs.stats.duplicate(true)
 gs.recompute_stats()
 assert(gs.stats == before)
 save.data.meta.shards = 0
 assert(not gs.learn_skill("abyssal_wave") and not gs.ability_available("abyssal_wave"))
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.show_skill_tree()
 await process_frame
 var view = main.ui.get_node("SkillTreeScreen")
 assert(view.node_buttons.size() == 10 and view.detail_title.text != "")
 view._select("abyssal_wave")
 assert(view.buy.disabled)
 save.data.meta.shards = 200
 view._refresh()
 assert(not view.buy.disabled)
 view._buy_selected()
 assert(gs.ability_available("abyssal_wave") and view.buy.disabled)
 main.choice_e = 0
 main.choice_r = 1
 assert(main._next_available_skill(1,0) == 2)
 main.start_game()
 assert(gs.abilities.e == "soul_strike" and gs.abilities.r == "phantom_blade")
 assert(gs.stats.max_hp == base_hp+12 and gs.stats.max_stamina == base_stamina+10)
 print("PASS skill prerequisites, costs, passive recomputation, active learning, menu, loadout and run")
 main.queue_free()
 await process_frame
 quit(0)
