extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.selected_weapon = "reaper"
 game.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.take_damage(10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 assert(game.room_cleared)
 var sword = load("res://scripts/loot/loot_data.gd").weapon_reward("executioner")
 game.spawn_loot(sword,game.player.global_position+Vector2(20,0))
 assert(game.pickup_loot(game.nearest_loot()))
 game.show_inventory()
 game.equip_loot(0)
 game.close_inventory()
 assert(save.data.run.weapon == "grave_sabre" and save.data.run.base_weapon == "reaper" and save.data.run.equipped_weapon == 0)
 print("PASS weapon checkpoint writer")
 game.queue_free()
 await process_frame
 quit(0)
