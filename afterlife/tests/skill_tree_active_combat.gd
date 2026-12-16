extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var gs = root.get_node("GameState")
 save.data = save._default_data()
 save.writes_suspended = true
 save.data.meta.shards = 500
 assert(gs.learn_skill("iron_root") and gs.learn_skill("iron_will") and gs.learn_skill("blood_pact"))
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 assert(main._next_available_skill(1,0) == 2)
 main.choice_e = 2
 main.choice_r = 1
 main.start_game()
 await process_frame
 var player = main.player
 player.set_physics_process(false)
 assert(gs.abilities.e == "blood_pact" and player.max_hp == 112.0)
 var hp: float = player.hp
 player._try_ability("e")
 assert(is_equal_approx(player.hp,hp-112.0*0.12))
 assert(player.dmg_bonus_mult == 2.0 and player.blood_pact_timer == 6.0)
 assert(player.cooldowns.blood_pact == 14.0)
 var found := false
 for event in main.recorder.events:
  if event[1] == "ability" and event[2].id == "blood_pact": found = true
 assert(found)
 print("PASS learned Blood Pact equipped, cast, paid health, cooldown and recorded Echo event")
 main.queue_free()
 await process_frame
 quit(0)
