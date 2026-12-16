extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 root.get_node("SaveSys").reset_all()
 game.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"):
  e.dead = true
  e.queue_free()
 await process_frame
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "wraith"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = game.player.global_position + Vector2(30,0)
 enemy.state = "chase"
 enemy.age = 0.1
 var player = game.player
 player.aim_angle = 0
 player.hp = 50
 player.stats.lifesteal = 1.0
 player.stats.crit = 0.0
 var old_hp: float = enemy.hp
 var recorded: float = root.get_node("SaveSys").stats().damage_dealt
 player._hit_done = false
 player._do_hit()
 assert(enemy.hp == old_hp and player.hp == 50)
 assert(root.get_node("SaveSys").stats().damage_dealt == recorded)
 assert(get_nodes_in_group("impact_feedback").is_empty())
 enemy.age = 1.5
 player._hit_done = false
 player._do_hit()
 assert(enemy.hp < old_hp and player.hp > 50)
 assert(root.get_node("SaveSys").stats().damage_dealt > recorded)
 assert(get_nodes_in_group("impact_feedback").size() == 1)
 print("PASS ethereal wraith is not falsely counted as hit or lifesteal; vulnerable hit still works")
 game.queue_free()
 await process_frame
 quit(0)
