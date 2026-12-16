extends SceneTree
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 root.get_node("Settings").reset_bindings()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.selected_weapon = "abyssal_staff"
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 var p = game.player
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 assert(p.uses_mana() and p.mana == 75 and p.stamina == 100)
 print("READY_MANA_CAST")
 var deadline := Time.get_ticks_msec()+10000
 while not p.cooldowns.has("soul_strike") and Time.get_ticks_msec() < deadline: await process_frame
 if not p.cooldowns.has("soul_strike") or p.mana > 50.1 or p.stamina != 100:
  print("FAIL_MANA_INPUT mana=",p.mana," stamina=",p.stamina)
  main.close_experimental_25d()
  quit(1)
  return
 var recorded := false
 for event in game.recorder.events:
  if event[1] == "ability" and event[2].get("id","") == "soul_strike": recorded = true
 if not recorded:
  print("FAIL_MANA_RECORDING")
  main.close_experimental_25d()
  quit(1)
  return
 print("PASS_MANA_PHYSICAL key cast spent real mana, not stamina, and recorded ability")
 main.close_experimental_25d()
 await process_frame
 quit()
