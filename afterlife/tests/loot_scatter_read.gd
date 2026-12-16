extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 assert(game.has_checkpoint())
 game.continue_game()
 await process_frame
 var drops = game.serialize_ground_loot()
 assert(drops.size() == 3)
 var types := []
 for a in drops:
  types.append(str(a.item.base))
  for b in drops:
   if a != b: assert(Vector2(a.pos[0],a.pos[1]).distance_to(Vector2(b.pos[0],b.pos[1])) >= 40.0)
 assert(types.has("weapon") and types.has("armor"))
 assert(drops.any(func(e): return e.item.get("armor","") == "hunter_mantle"))
 print("PASS all three separated ground pickups restored from checkpoint")
 game.queue_free()
 await process_frame
 quit(0)
