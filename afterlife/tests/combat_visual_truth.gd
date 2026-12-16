extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 var enemy = get_nodes_in_group("enemies")[0]
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(500,360)
 enemy.attack_point = Vector2(700,360)
 enemy.chosen_pattern = "melee"
 var dummy = load("res://tests/support/combat_dummy.gd").new()
 game.world.add_child(dummy)
 # The outline's outer radius is exactly the same +12 used by real hits.
 dummy.global_position = enemy.global_position + Vector2(enemy.reach + 11.0,0)
 enemy._resolve_windup([dummy])
 assert(dummy.received > 0)
 dummy.received = 0
 dummy.global_position = enemy.global_position + Vector2(enemy.reach + 13.0,0)
 enemy._resolve_windup([dummy])
 assert(dummy.received == 0)
 dummy.global_position = enemy.global_position + Vector2.from_angle(enemy.melee_warning_arc() + 0.1)*10
 enemy._resolve_windup([dummy])
 assert(dummy.received == 0)
 # Warning and actual dash resolution use the same speeds and duration.
 enemy.kind = "hunter"
 enemy.chosen_pattern = "charge"
 assert(is_equal_approx(enemy.dash_speed(),740.0) and is_equal_approx(enemy.dash_duration(),0.22))
 enemy._resolve_windup([])
 assert(is_equal_approx(enemy.dash_time,enemy.dash_duration()))
 # Warning lines match the projectile directions spawned by the actual volley.
 enemy.kind = "hollow_king"
 enemy.phase = 3
 enemy.chosen_pattern = "volley"
 var angles = enemy.projectile_angles()
 assert(angles.size() == 5)
 var before = game.world.get_child_count()
 enemy._resolve_windup([])
 var actual := []
 for child in game.world.get_children().slice(before):
  if child.get_script() == load("res://scripts/player/soul_bolt.gd"): actual.append(child.dir.angle())
 assert(actual.size() == angles.size())
 for i in angles.size(): assert(is_equal_approx(actual[i],angles[i]))
 print("PASS displayed melee, charge and volley geometry follows combat values")
 # Impact feedback appears on the target, is bounded and does not consume RNG.
 enemy.kind = "lost"
 enemy.chosen_pattern = "melee"
 enemy.dead = false
 enemy.hp = 100
 root.get_node("Settings").blood_enabled = false
 enemy.take_damage(1,game.player,{"echo":true})
 var fx = get_nodes_in_group("impact_feedback").back()
 assert(fx.global_position.distance_to(enemy.global_position) < 0.01)
 assert(fx.tint.b > fx.tint.r)
 for i in 35: enemy.take_damage(0.1,game.player,{})
 assert(get_nodes_in_group("impact_feedback").filter(func(n): return not n.is_queued_for_deletion()).size() <= 24)
 seed(3241)
 var expected := randi()
 seed(3241)
 var f = load("res://scripts/vfx/impact_feedback.gd").new()
 game.world.add_child(f)
 assert(randi() == expected)
 print("PASS hit feedback position, Echo tint, cap and visual RNG isolation")
 game.queue_free()
 await process_frame
 quit(0)
