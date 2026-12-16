extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.take_damage(10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 assert(game.room_cleared)
 var loot = load("res://scripts/loot/loot_data.gd")
 var armor: Dictionary = {}
 for i in 1000:
  armor = loot.monster_armor(i,0,0,"brute")
  if not armor.is_empty(): break
 state.loot_bag = [{"v":1,"base":"ring","rarity":"rare","affix":"vigor"},loot.weapon_reward("executioner"),armor]
 game.show_inventory()
 game.equip_loot(0)
 game.equip_loot(1)
 game.equip_loot(2)
 game.close_inventory()
 assert(save.data.run.equipped_loot == 0 and save.data.run.equipped_weapon == 1 and save.data.run.equipped_armor == 2)
 # Simulate an older/corrupt extra item. Filtering must remap all three indices.
 save.data.run.loot_bag.push_front({"v":3,"base":"armor","rarity":"rare","armor":"invalid"})
 save.data.run.equipped_loot += 1
 save.data.run.equipped_weapon += 1
 save.data.run.equipped_armor += 1
 save.save_game()
 print("PASS armor checkpoint writer with three equipped slots and invalid prefix")
 game.queue_free()
 await process_frame
 quit(0)
