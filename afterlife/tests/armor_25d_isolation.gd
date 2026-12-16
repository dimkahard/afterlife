extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var save = root.get_node("SaveSys")
 save.reset_all()
 var loot = load("res://scripts/loot/loot_data.gd")
 var item: Dictionary = {}
 for i in 1000:
  item = loot.monster_armor(i,0,0,"brute")
  if not item.is_empty(): break
 state.loot_bag = [item]
 state.equipped_armor_index = 0
 state.recompute_stats()
 var before: Dictionary = state.stats.duplicate(true)
 var before_bag: Array = state.loot_bag.duplicate(true)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 assert(main.experiment_25d.game.enable_loot and state.equipped_armor_index == -1)
 main.close_experimental_25d()
 await process_frame
 assert(state.equipped_armor_index == 0 and state.loot_bag == before_bag and state.stats == before)
 print("PASS experimental 2.5D restores armor, stats and bag; loot enabled in sandbox")
 main.queue_free()
 await process_frame
 quit(0)
