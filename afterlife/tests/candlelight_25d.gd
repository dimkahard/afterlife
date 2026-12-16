extends SceneTree
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for room in [0,1,2,3,4,5]:
  game.room_index = room
  game.make_room()
  seed(3526)
  var expected = randi()
  seed(3526)
  exp._sync_area_visuals()
  assert(randi() == expected and game.recorder.geometry_id == game.GEOMETRY)
  var interior = exp.catacomb_interior if room < 3 else exp.temple_interior
  var lights = interior.find_children("Candlelight","OmniLight3D",true,false)
  assert(lights.size() >= 1 and lights.size() <= 6)
  for light in lights:
   assert(not light.shadow_enabled and light.omni_range <= 1.71 and light.light_energy <= 0.56)
   assert(light.get_parent().get_parent() == interior)
  for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
   e.global_position = Vector2(640,360)
   e.set_physics_process(false)
  var arrangement: Node3D = lights[0].get_parent()
  game.player.global_position = Vector2(640,360)
  exp._sync_interior_visibility()
  assert(arrangement.visible and lights[0].is_visible_in_tree())
  game.player.global_position = Vector2(arrangement.position.x*exp.UNIT+640,arrangement.position.z*exp.UNIT+360)
  exp._sync_interior_visibility()
  assert(not arrangement.visible and not lights[0].is_visible_in_tree())
  if room >= 3:
   var cloths = interior.find_children("Frayed prayer cloth","MeshInstance3D",true,false)
   assert(not cloths.is_empty())
   assert(interior.find_children("woven border","MeshInstance3D",true,false).is_empty())
   assert(cloths[0].mesh.surface_get_array_len(0) == 16)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS bounded candlelights, room switching, actor visibility, frayed rugs and unchanged geometry/RNG")
 quit()
