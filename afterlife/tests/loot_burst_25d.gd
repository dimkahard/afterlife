extends SceneTree
## Actual gameplay drop and visual projection, with deterministic fixed steps.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var item := {"v":1,"base":"ring","rarity":"rare","affix":"vigor"}
 var drop = game.spawn_loot(item,Vector2(640,360),Vector2(48,24))
 var target: Vector2 = drop.global_position
 seed(6123)
 var expected = randi()
 seed(6123)
 exp._sync_loot(0.0)
 assert(randi() == expected)
 var visual = exp.loot_proxies[drop.get_instance_id()]
 assert(visual.position.distance_to(exp.to_3d(target)) < 0.0001)
 assert(visual.icon.position.distance_to(Vector3(-48.0/64.0,0.42,-24.0/64.0)) < .001)
 assert(not visual.beam.visible and not visual.ring.visible and visual.sparks.size() == 8)
 var prev_x: float = visual.icon.position.x
 var max_y := 0.0
 for i in 18:
  exp._sync_loot(.04)
  assert(visual.icon.position.x >= prev_x-.00001 and drop.global_position == target)
  prev_x = visual.icon.position.x
  max_y = maxf(max_y,visual.icon.position.y)
 assert(max_y > 1.5 and absf(visual.icon.position.x) < .001 and absf(visual.icon.position.z) < .001)
 assert(visual.beam.visible and visual.ring.visible and is_equal_approx(visual.beam.mesh.size.x,.035))
 for spark in visual.sparks: assert(not spark.visible)
 # Saved/continued ground loot is already settled, no repeated fanfare.
 var loaded = game.spawn_loot(item,Vector2(400,360),Vector2.ZERO,true)
 exp._sync_loot(0.0)
 var loaded_visual = exp.loot_proxies[loaded.get_instance_id()]
 assert(loaded_visual.settled_on_load and loaded_visual.ring.visible and loaded_visual.beam.visible)
 for spark in loaded_visual.sparks: assert(not spark.visible)
 # The independent reward calculation and FX must not modify Echo geometry.
 assert(game.recorder.geometry_id == game.GEOMETRY)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS bounded 3D arc, deterministic sparks, unchanged pickup coordinates, restored loot settled")
 quit()
