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
 var game = exp.game
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 var p = game.player
 p.set_physics_process(false)
 p.global_position = Vector2(600,360)
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "brute"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(750,360)
 enemy.target = p
 var rec := JSON.stringify(game.recorder.to_dict())
 var rng = 73121
 seed(rng)
 var expected := randi()
 seed(rng)
 enemy._start_windup("impact")
 # Ignore the engine's real attack sound RNG; compare only visual rebuild.
 seed(rng)
 var zone = null
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/enemies/danger_zone.gd"): zone = n
 assert(is_instance_valid(zone))
 zone.set_physics_process(false)
 var original_radius: float = zone.radius
 var original_delay: float = zone.delay
 var projection = exp.danger_zones_3d
 projection.rebuild(exp)
 assert(randi() == expected and projection.visible_zones == 1)
 assert(zone.radius == original_radius and zone.delay == original_delay and zone.elapsed == 0.0)
 assert(JSON.stringify(game.recorder.to_dict()) == rec)
 var arrays: Array = projection.geometry.surface_get_arrays(0)
 var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
 var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
 assert(vertices.size() == 48*9 + 12*6 + 3)
 var origin: Vector3 = exp.to_3d(zone.global_position,projection.HEIGHT)
 for i in vertices.size()-3:
  var d: float = Vector2(vertices[i].x-origin.x,vertices[i].z-origin.z).length()*exp.UNIT
  assert(d <= original_radius+0.01)
 var initial_alpha := colors[0].a
 zone.elapsed = zone.delay*0.6
 projection.rebuild(exp)
 arrays = projection.geometry.surface_get_arrays(0)
 colors = arrays[Mesh.ARRAY_COLOR]
 assert(colors[0].a > initial_alpha and is_equal_approx(colors[0].r,zone.warning_color.r))
 # Paused/unchanged simulation time means an unchanged progress indicator.
 var a := colors[0].a
 projection.rebuild(exp)
 assert(is_equal_approx(projection.geometry.surface_get_arrays(0)[Mesh.ARRAY_COLOR][0].a,a))
 # Trigger actual hit, then the same source must disappear from presentation.
 p.hit_invuln = 0
 var hp: float = p.hp
 zone._physics_process(zone.delay)
 assert(zone.exploded and p.hp < hp)
 projection.rebuild(exp)
 assert(projection.visible_zones == 0 and projection.geometry.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() == 3)
 # A dead attacker immediately removes its warnings, even before deferred free.
 var canceled = load("res://scripts/enemies/danger_zone.gd").new()
 canceled.source = enemy
 game.world.add_child(canceled)
 canceled.set_physics_process(false)
 enemy.dead = true
 projection.rebuild(exp)
 assert(projection.visible_zones == 0)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS actual area attack, exact radius, progress, hit/cancel, pause and RNG isolation")
 quit()
