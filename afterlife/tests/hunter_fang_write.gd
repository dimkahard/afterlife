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
 var item: Dictionary = {}
 for i in 1000:
  item = loot.monster_weapon(i,0,0,"hunter")
  if not item.is_empty(): break
 state.loot_bag.append(item)
 game.show_inventory()
 game.equip_loot(state.loot_bag.size()-1)
 game.close_inventory()
 assert(save.data.run.weapon == "hunter_fang")
 print("PASS Hunter weapon checkpoint writer")
 game.queue_free()
 await process_frame
 quit(0)
