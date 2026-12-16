extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 root.get_node("SaveSys").reset_all()
 game.start_game()
 game.room_index = 2
 game.make_room()
 await process_frame
 var boss = get_nodes_in_group("bosses")[0]
 var p: Vector2 = boss.global_position
 boss.take_damage(100000,game.player,{})
 await process_frame
 await process_frame
 var ground = game.serialize_ground_loot()
 assert(ground.size() >= 2 and ground.size() <= 3)
 var found_spread = false
 for entry in ground:
  if Vector2(entry.pos[0],entry.pos[1]).distance_to(p) > 20: found_spread = true
 assert(found_spread)
 assert(root.get_node("SaveSys").data.run.ground_loot.size() == ground.size())
 print("PASS boss emits 2–3 actual drops with scatter and checkpoint positions")
 game.queue_free()
 await process_frame
 quit(0)
