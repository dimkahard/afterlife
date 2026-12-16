extends SceneTree
## The new sanctuary mosaics and effigies are presentation, not collision.
func _initialize(): call_deferred("run")
func assert_visual_tree(n: Node) -> void:
 assert(not n is CollisionObject3D and not n is CollisionShape3D and not n is Area3D)
 for child in n.get_children(): assert_visual_tree(child)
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
 var seen := []
 for room in [3,4,5]:
  game.room_index = room
  game.make_room()
  seed(61731)
  var expected := randi()
  seed(61731)
  exp._sync_area_visuals()
  assert(randi() == expected and game.GEOMETRY == geometry and game.recorder.geometry_id == geometry)
  var mat = exp.floor_3d.material_override
  var path: String = mat.albedo_texture.resource_path
  assert(path.ends_with("temple_mosaic_%02d.png" % room) and path not in seen)
  seen.append(path)
  assert(mat.uv1_scale == Vector3.ONE and exp.temple_interior.visible)
  var effigy = exp.temple_interior.find_child("Weathered sanctuary effigy",false,false)
  assert(is_instance_valid(effigy))
  assert_visual_tree(effigy)
  assert(absf(effigy.position.z) >= 3.5)
  exp._sync_area_visuals()
  assert(exp.floor_3d.material_override == mat)
  # Groups hide when actor or real warning approaches the edge landmark.
  for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
   e.global_position = Vector2(640,360)
   e.set_physics_process(false)
  game.player.global_position = Vector2(640,360)
  exp._sync_interior_visibility()
  assert(effigy.visible)
  game.player.global_position = Vector2(effigy.position.x*exp.UNIT+640,effigy.position.z*exp.UNIT+360)
  exp._sync_interior_visibility()
  assert(not effigy.visible)
 game.room_index = 6
 game.make_room()
 exp._sync_area_visuals()
 assert(exp.floor_3d.material_override.albedo_texture.resource_path.ends_with("abyss_bedrock_06.png"))
 assert(exp.floor_3d.material_override.uv1_scale == Vector3.ONE)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS three non-repeating temple mosaics and safe edge effigies, fixed Echo geometry and Abyss transition")
 quit()
