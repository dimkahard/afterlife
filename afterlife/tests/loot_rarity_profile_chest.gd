extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 var balance = load("res://scripts/loot/loot_balance.gd")
 root.get_node("SaveSys").reset_all()
 settings.loot_rarity_profile = 2
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for enemy in get_nodes_in_group("enemies"):
  enemy.set_physics_process(false)
  enemy.take_damage(enemy.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.free()
 var selected := -1
 for seed_value in 10000:
  var standard: Dictionary = loot.chest_reward(seed_value,0,balance.profile(1))
  var generous: Dictionary = loot.chest_reward(seed_value,0,balance.profile(2))
  if standard.v == 1 and standard.rarity != generous.rarity:
   selected = seed_value
   break
 assert(selected >= 0)
 state.run_seed = selected
 game.write_checkpoint()
 settings.loot_rarity_profile = 0
 game.player.global_position = game.treasure_chest.global_position+Vector2(-40,0)
 assert(game.open_treasure_chest() == "ok")
 var desired: Dictionary = loot.chest_reward(selected,0,balance.profile(2))
 assert(root.get_node("SaveSys").data.run.ground_loot.size() == 1)
 assert(root.get_node("SaveSys").data.run.ground_loot[0].item == desired)
 assert(root.get_node("SaveSys").data.run.loot_rarity_profile == 2)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS opened chest honors locked preset even after settings change")
 quit()
