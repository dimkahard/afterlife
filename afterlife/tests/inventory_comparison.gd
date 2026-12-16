extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 state.loot_bag = [{"v":1,"base":"ring","rarity":"rare","affix":"might"},{"v":1,"base":"seal","rarity":"magic","affix":"vigor"}]
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 screen.selected = 0
 screen.rebuild()
 await process_frame
 assert(screen.get_node("Comparison").text.contains("Empty"))
 game.equip_loot(0)
 screen.selected = 1
 screen.rebuild()
 await process_frame
 var compare: String = screen.get_node("Comparison").text
 assert(compare.contains("Replaces:") and compare.contains("Weapon damage −10%") and compare.contains("Max health +12"))
 print("PASS inventory compares selected item with equipped relic")
 game.close_inventory()
 game.queue_free()
 await process_frame
 quit(0)
