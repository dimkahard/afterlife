extends SceneTree
## Real room-08 boss, its actual delayed warning and game damage.
func _initialize(): call_deferred("run")
func last_zone(game, boss):
 var zones: Array = game.world.get_children().filter(func(n): return n.get_script() == load("res://scripts/enemies/danger_zone.gd") and n.source == boss and not n.is_queued_for_deletion())
 return zones.back()
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_beast()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var p = game.player
 p.set_physics_process(false)
 var b = get_nodes_in_group("bosses")[0]
 b.set_physics_process(false)
 b.global_position = Vector2(550,360)
 p.global_position = Vector2(850,360)
 b.target = p
 b._start_windup("leap")
 var zone = last_zone(game,b)
 zone.set_physics_process(false)
 assert(zone.global_position == p.global_position and zone.radius == 105.0 and is_equal_approx(zone.delay,b.windup_total))
 var hp: float = p.hp
 zone._physics_process(zone.delay-0.01)
 assert(not zone.exploded and p.hp == hp)
 # Warning is a snapshot; getting outside it avoids the damage.
 p.global_position = Vector2(1050,360)
 zone._physics_process(0.02)
 assert(zone.exploded and p.hp == hp)
 b._resolve_windup([p])
 assert(b.global_position.distance_to(Vector2(850,360)) < 0.01)
 zone.free()
 b.global_position = Vector2(550,360)
 p.global_position = Vector2(850,360)
 p.invuln = 0
 p.hit_invuln = 0
 b.target = p
 b._start_windup("leap")
 zone = last_zone(game,b)
 zone.set_physics_process(false)
 var before: float = p.hp
 zone._physics_process(zone.delay+0.01)
 assert(zone.exploded and p.hp < before)
 b._resolve_windup([p])
 assert(b.global_position.distance_to(Vector2(850,360)) < 0.01)
 zone.free()
 # Death/stagger handling stays with the real zone implementation.
 b.global_position = Vector2(550,360)
 b.target = p
 b._start_windup("leap")
 zone = last_zone(game,b)
 zone.set_physics_process(false)
 b.dead = true
 zone._physics_process(0.01)
 assert(zone.is_queued_for_deletion())
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS Beast leap fixed warning, safe escape, actual damage, destination and death cancellation")
 quit()
