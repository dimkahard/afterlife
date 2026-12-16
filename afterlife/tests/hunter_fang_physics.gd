extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 root.get_node("SaveSys").reset_all()
 main.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.global_position = Vector2(1150,600)
 var p = main.player
 p.set_physics_process(false)
 p.global_position = Vector2(450,360)
 p.aim_angle = 0.0
 p.weapon_id = "hunter_fang"
 p.stats.crit = 0.0
 p.combo_index = 2
 p.heavy_pending = false
 main.spawn_enemy("hunter",Vector2(480,360),false)
 var enemy = get_nodes_in_group("enemies").back()
 enemy.set_physics_process(false)
 main.spawn_enemy("executioner",Vector2(480,380),true)
 var boss = get_nodes_in_group("bosses").back()
 boss.set_physics_process(false)
 var start: Vector2 = enemy.global_position
 var boss_start: Vector2 = boss.global_position
 await physics_frame
 p._hit_done = false
 p._do_hit()
 assert(enemy.hp < enemy.max_hp and enemy.global_position.x > start.x + 1.0)
 assert(boss.hp < boss.max_hp and boss.global_position == boss_start)
 print("PASS real physics push moves lesser enemy; boss takes damage but is not displaced")
 main.queue_free()
 await process_frame
 quit(0)
