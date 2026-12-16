extends SceneTree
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
 var paths := []
 for room in [9,10,11]:
  game.room_index = room
  game.make_room()
  seed(78901)
  var expected = randi()
  seed(78901)
  exp._sync_area_visuals()
  assert(randi() == expected and game.GEOMETRY == geometry and game.recorder.geometry_id == geometry)
  var mat = exp.floor_3d.material_override
  var path: String = mat.albedo_texture.resource_path
  assert(path.ends_with("citadel_floor_%02d.png" % room) and path not in paths)
  paths.append(path)
  assert(mat.uv1_scale == Vector3.ONE and exp.citadel_interior.visible and exp.citadel_interior.room_index == room)
  assert(not exp.citadel_architecture.has_node("Processional carpet"))
  if room < 11:
   var landmark = exp.citadel_interior.find_child("Royal memorial",false,false)
   assert(is_instance_valid(landmark) and absf(landmark.position.z) >= 3.5)
   for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
    e.global_position = Vector2(640,360)
    e.set_physics_process(false)
   game.player.global_position = Vector2(640,360)
   exp._sync_interior_visibility()
   assert(landmark.visible)
   game.player.global_position = Vector2(landmark.position.x*exp.UNIT+640,landmark.position.z*exp.UNIT+360)
   exp._sync_interior_visibility()
   assert(not landmark.visible)
  exp._sync_area_visuals()
  assert(exp.floor_3d.material_override == mat)
 game.room_index = 0
 game.make_room()
 exp._sync_area_visuals()
 assert(exp.floor_3d.material_override.albedo_texture.resource_path.ends_with("catacomb_floor_00.png"))
 assert(exp.floor_3d.material_override.uv1_scale == Vector3.ONE)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS unique Citadel floor maps, safe memorials, biome restoration, fixed Echo geometry and RNG")
 quit()
