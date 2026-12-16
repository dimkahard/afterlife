extends SceneTree
## Visual changes only: fixed simulation, checkpoints and Echo geometry stay intact.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var geometry: String = game.GEOMETRY
 var old_texture := ""
 for room in [6,7,8]:
  game.room_index = room
  game.make_room()
  seed(345987)
  var expected := randi()
  seed(345987)
  exp._sync_area_visuals()
  assert(randi() == expected and game.GEOMETRY == geometry and game.recorder.geometry_id == geometry)
  var mat = exp.floor_3d.material_override
  var path: String = mat.albedo_texture.resource_path
  assert(path.ends_with("abyss_bedrock_%02d.png" % room) and path != old_texture)
  assert(mat.uv1_scale == Vector3.ONE)
  assert(exp.abyss_interior.room_index == room and exp.abyss_interior.visible)
  assert(not exp.abyss_architecture.has_node("Broken ritual circle"))
  assert(game.world is Node2D and save.data.run.room_index == room)
  old_texture = path
  exp._sync_area_visuals()
  assert(exp.floor_3d.material_override == mat)
 # Returning to the other biome restores its full-arena material.
 game.room_index = 9
 game.make_room()
 exp._sync_area_visuals()
 assert(exp.floor_3d.material_override.albedo_texture.resource_path.ends_with("citadel_floor_09.png"))
 assert(exp.floor_3d.material_override.uv1_scale == Vector3.ONE)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS three unique non-repeating Abyss surfaces, deterministic visuals, unchanged fixed Echo geometry and biome restoration")
 quit()
