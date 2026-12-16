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
 assert(state.weapon_id == "hunter_fang" and game.player.weapon_id == "hunter_fang")
 assert(state.equipped_weapon_index >= 0 and state.loot_bag[state.equipped_weapon_index].weapon == "hunter_fang")
 assert(is_equal_approx(float(game.player._wpn().finisher_knockback),600.0))
 game.show_inventory()
 game.equip_loot(state.equipped_weapon_index)
 assert(state.weapon_id == state.base_weapon_id)
 game.close_inventory()
 print("PASS Hunter weapon checkpoint reader and starting weapon restoration")
 game.queue_free()
 await process_frame
 quit(0)
