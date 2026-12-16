extends SceneTree
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 game.room_index = 11
 game.make_room()
 await process_frame
 var king = get_nodes_in_group("bosses")[0]
 king.set_physics_process(false)
 game.player.set_physics_process(false)
 assert(king.kind == "hollow_king" and king.phase == 1 and get_nodes_in_group("enemies").is_empty())
 king.take_damage(king.max_hp*0.83,game.player,{})
 var guards = get_nodes_in_group("enemies")
 assert(king.phase == 4 and king.summons == 2 and guards.size() == 2)
 assert(guards[0].kind == "lost" and guards[1].kind == "lost" and guards[0].position != guards[1].position)
 for guard in guards: guard.set_physics_process(false)
 king.take_damage(1,game.player,{})
 assert(king.summons == 2 and get_nodes_in_group("enemies").size() == 2)
 print("PASS King multi-threshold hit creates the two owed guards exactly once")
 game.queue_free()
 await process_frame
 quit()
