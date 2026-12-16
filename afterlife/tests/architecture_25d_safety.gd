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
 var before: int = exp.get_child_count()
 var player_position: Vector2 = exp.game.player.global_position
 var recorder_geometry: String = exp.game.recorder.geometry_id
 seed(1888)
 var expected := randi()
 seed(1888)
 exp._build_catacomb_architecture()
 assert(randi() == expected)
 assert(exp.get_child_count() > before)
 for i in range(before,exp.get_child_count()):
  var node = exp.get_child(i)
  assert(node is MeshInstance3D and node.get_child_count() == 0)
  assert(absf(node.position.z) > 5.0)
 assert(exp.game.player.global_position == player_position and exp.game.recorder.geometry_id == recorder_geometry)
 print("PASS visual 3D architecture stays at boundary and does not alter combat RNG or Echo geometry")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
