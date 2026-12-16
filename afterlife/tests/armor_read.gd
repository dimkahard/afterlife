extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 assert(game.has_checkpoint())
 game.continue_game()
 await process_frame
 assert(state.loot_bag.size() == 3)
 assert(state.equipped_loot_index == 0 and state.equipped_weapon_index == 1 and state.equipped_armor_index == 2)
 assert(state.loot_bag[2].armor == "brute_plate" and state.weapon_id == "grave_sabre")
 assert(is_equal_approx(state.stats.defense,3.0) and is_equal_approx(state.stats.speed_mult,0.9))
 game.show_inventory()
 game.equip_loot(2)
 assert(state.equipped_armor_index == -1 and is_equal_approx(state.stats.defense,0.0) and is_equal_approx(state.stats.speed_mult,1.0))
 assert(state.equipped_loot_index == 0 and state.equipped_weapon_index == 1)
 game.close_inventory()
 print("PASS armor checkpoint reader filters invalid item and remaps all three equipped slots")
 game.queue_free()
 await process_frame
 quit(0)
