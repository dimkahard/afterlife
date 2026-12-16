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
 assert(game.room_cleared and state.equipped_loot_index == 0 and state.loot_bag.size() == 1)
 assert(state.loot_bag[0].affix == "echo" and state.loot_bag[0].rarity == "legendary")
 assert(state.stats.echo_dmg >= 0.239)
 var found = false
 for entry in game.serialize_ground_loot():
  if entry.item.base == "seal" and entry.item.affix == "vigor": found = true
 assert(found)
 print("PASS loot reader: gear stats and uncollected ground loot restored")
 game.queue_free()
 await process_frame
 quit(0)
