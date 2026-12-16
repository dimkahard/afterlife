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
 assert(state.weapon_id == "grave_sabre" and state.base_weapon_id == "reaper" and state.equipped_weapon_index == 0)
 assert(state.loot_bag.size() == 1 and state.loot_bag[0].weapon == "grave_sabre")
 assert(game.player.weapon_id == "grave_sabre" and is_equal_approx(state.stats.damage,13.0))
 game.show_inventory()
 game.equip_loot(0)
 assert(state.weapon_id == "reaper" and state.equipped_weapon_index == -1)
 game.close_inventory()
 print("PASS weapon checkpoint reader and original loadout restoration")
 game.queue_free()
 await process_frame
 quit(0)
