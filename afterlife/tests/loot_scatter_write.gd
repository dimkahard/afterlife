extends SceneTree
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 for enemy in get_nodes_in_group("enemies"): enemy.take_damage(10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 assert(game.room_cleared)
 for child in game.world.get_children():
  if child.get_script() == load("res://scripts/loot/loot_drop.gd"): child.free()
 game.spawn_enemy("hunter",Vector2(1225,55),false)
 var hunter = get_nodes_in_group("enemies").back()
 hunter.set_physics_process(false)
 var found := false
 for i in 20000:
  if not loot.roll(i,game.room_index,hunter.loot_ticket*4,false).is_empty() and not loot.monster_weapon(i,game.room_index,hunter.loot_ticket,"hunter").is_empty() and not loot.monster_armor(i,game.room_index,hunter.loot_ticket,"hunter").is_empty():
   state.run_seed = i
   found = true
   break
 assert(found)
 hunter.take_damage(10000,game.player,{})
 assert(game.serialize_ground_loot().size() == 3)
 game.write_checkpoint()
 assert(root.get_node("SaveSys").data.run.ground_loot.size() == 3)
 print("PASS three edge drops serialized from real enemy defeat")
 game.queue_free()
 await process_frame
 quit(0)
