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
 state.loot_bag = [{"v":1,"base":"ring","rarity":"rare","affix":"vigor"}]
 game.show_inventory()
 game.equip_loot(0)
 game.close_inventory()
 game.write_checkpoint()
 save.data.run.erase("equipped_armor")
 save.save_game()
 game.show_menu()
 await process_frame
 save.load_game()
 game.continue_game()
 await process_frame
 assert(state.equipped_loot_index == 0 and state.equipped_armor_index == -1 and state.stats.max_hp == 116.0)
 # A saved armor index pointing to a relic must never double-apply its stats.
 save.data.run.equipped_armor = 0
 save.save_game()
 game.show_menu()
 await process_frame
 save.load_game()
 game.continue_game()
 await process_frame
 assert(state.equipped_armor_index == -1 and state.equipped_loot_index == 0 and state.stats.max_hp == 116.0)
 print("PASS legacy checkpoint and wrong-slot item cannot create phantom armor or double stats")
 game.queue_free()
 await process_frame
 quit(0)
