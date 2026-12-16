extends SceneTree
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
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var geom: String = game.GEOMETRY
 var previous_instance := 0
 for room in range(12):
  # Staging the room is deliberate: test layout, not combat completion.
  game.room_index = room
  game.make_room()
  seed(81919)
  var expected := randi()
  seed(81919)
  exp._sync_area_visuals()
  assert(randi() == expected and game.GEOMETRY == geom and game.recorder.geometry_id == geom)
  var interior = exp.catacomb_interior if room < 3 else (exp.temple_interior if room < 6 else (exp.abyss_interior if room < 9 else exp.citadel_interior))
  assert(interior.visible and interior.room_index == room and interior.get_child_count() >= 4)
  assert_visual_tree(interior)
  for n in interior.get_children():
   # All significant arrangements remain at the edge, not on the central combat ring.
   assert(absf(n.position.z) >= 3.5)
   assert(n.global_position.distance_to(exp.to_3d(game.player.global_position)) > 1.25)
   if is_instance_valid(game.hearth): assert(n.global_position.distance_to(exp.to_3d(game.hearth.global_position)) > 1.10)
   if is_instance_valid(game.altar_sprite): assert(n.global_position.distance_to(exp.to_3d(game.altar_sprite.global_position)) > 1.10)
  var first = interior.get_child(0)
  assert(first.get_instance_id() != previous_instance)
  previous_instance = first.get_instance_id()
  exp._sync_area_visuals()
  assert(interior.get_child(0) == first) # no rebuilding every frame
  # Props must never obscure an actual actor or a real area warning.
  for enemy in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
   enemy.global_position = Vector2(640,360)
   enemy.set_physics_process(false)
  game.player.global_position = Vector2(640,360)
  seed(542)
  var expected_draw := randi()
  seed(542)
  exp._sync_interior_visibility()
  assert(randi() == expected_draw and first.visible)
  game.player.global_position = Vector2(first.position.x*exp.UNIT+640,first.position.z*exp.UNIT+360)
  exp._sync_interior_visibility()
  assert(not first.visible)
  game.player.global_position = Vector2(640,360)
  var hazard = load("res://scripts/enemies/danger_zone.gd").new()
  hazard.radius = 45
  game.world.add_child(hazard)
  hazard.set_physics_process(false)
  hazard.global_position = Vector2(first.position.x*exp.UNIT+640,first.position.z*exp.UNIT+360)
  exp._sync_interior_visibility()
  assert(not first.visible)
  hazard.exploded = true
  exp._sync_interior_visibility()
  assert(first.visible)
  hazard.free()
 # A sandbox restart after 02 must restore room-00 dressing too.
 main.close_experimental_25d()
 await process_frame
 main.open_experimental_25d()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 exp.game.room_index = 2
 exp.game.make_room()
 exp._sync_area_visuals()
 assert(exp.catacomb_interior.room_index == 2)
 exp._restart()
 assert(exp.game.room_index == 0 and exp.catacomb_interior.room_index == 0)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS twelve room-specific interior layouts, no physics or RNG, safe placement and retry reset")
 quit()
