extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var player = exp.game.player
 player.set_physics_process(false)
 player.global_position = Vector2(500,350)
 player.aim_angle = 0.0
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "lost"
 exp.game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(535,350)
 enemy.target = player
 enemy.attack_point = player.global_position
 for pattern in ["melee","counter","charge","impact","shot","volley","rupture"]:
  enemy.chosen_pattern = pattern
  enemy.state = "windup"
  var expected: bool = pattern == "melee"
  assert(enemy.melee_is_parryable() == expected)
  exp._draw_telegraphs()
  assert(exp.parry_warning_count == (1 if expected else 0))
 enemy.chosen_pattern = "melee"
 enemy.state = "recover"
 exp._draw_telegraphs()
 assert(exp.parry_warning_count == 0)
 enemy.state = "windup"
 exp._draw_telegraphs()
 assert(exp.parry_warning_count == 1)
 # The real hit at the end of the marked warning is stopped by a real parry.
 player._try_parry()
 var hp: float = player.hp
 enemy._resolve_windup([player])
 assert(player.hp == hp and player.parry_consumed)
 exp._draw_telegraphs()
 assert(exp.parry_warning_count == 0)
 # A boss melee looks similar but has no diamond and cannot be parried.
 var boss = load("res://scripts/enemies/fighter.gd").new()
 boss.kind = "hollow_knight"
 boss.boss = true
 exp.game.world.add_child(boss)
 boss.set_physics_process(false)
 boss.global_position = Vector2(535,350)
 boss.target = player
 boss.attack_point = player.global_position
 boss.chosen_pattern = "melee"
 boss.state = "windup"
 exp._draw_telegraphs()
 assert(not boss.melee_is_parryable() and exp.parry_warning_count == 0)
 player.state = player.S.IDLE
 player.stamina = player.max_stamina
 player.hit_invuln = 0.0
 player._try_parry()
 boss._resolve_windup([player])
 assert(player.hp < hp and not player.parry_consumed)
 # A marker outside the 2.5D simulation must not bleed into its projection.
 var outside = load("res://scripts/enemies/fighter.gd").new()
 outside.kind = "lost"
 root.add_child(outside)
 outside.set_physics_process(false)
 outside.state = "windup"
 outside.chosen_pattern = "melee"
 exp._draw_telegraphs()
 assert(exp.parry_warning_count == 0)
 outside.queue_free()
 print("PASS parry warning glyph agrees with actual marked melee, boss damage, patterns, lifecycle and arena isolation")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit()
