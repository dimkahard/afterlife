extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var save = root.get_node("SaveSys")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 state.loot_bag.append({"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"})
 game.show_inventory()
 game.equip_loot(0)
 game.close_inventory()
 for e in get_nodes_in_group("enemies"): e.take_damage(10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 assert(game.room_cleared)
 assert(save.data.run.current_recording.e.any(func(e): return e[1] == "armor" and e[2].id == "hunter_mantle"))
 assert(save.data.run.equipped_armor == 0)
 print("PASS Hunter mantle visual timeline checkpoint writer")
 game.queue_free()
 await process_frame
 quit(0)
