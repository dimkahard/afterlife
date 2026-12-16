extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 root.get_node("SaveSys").reset_all()
 game.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 var p = game.player
 p.global_position = Vector2(640,360)
 p.velocity = Vector2.ZERO
 Input.action_press("move_left")
 for i in 24: await physics_frame
 var baseline: float = p.velocity.length()
 Input.action_release("move_left")
 var item: Dictionary = {}
 for i in 1000:
  item = loot.monster_armor(i,0,0,"brute")
  if not item.is_empty(): break
 state.loot_bag.append(item)
 game.show_inventory()
 game.equip_loot(0)
 game.close_inventory()
 p.global_position = Vector2(640,360)
 p.velocity = Vector2.ZERO
 Input.action_press("move_left")
 for i in 24: await physics_frame
 var armored: float = p.velocity.length()
 Input.action_release("move_left")
 assert(absf(baseline-175.0) < 0.1 and absf(armored-157.5) < 0.1)
 print("PASS armor affects actual movement velocity at physics ticks: ",baseline," → ",armored)
 game.queue_free()
 await process_frame
 quit(0)
