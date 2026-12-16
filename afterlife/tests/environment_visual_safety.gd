extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 var arena
 var details
 for node in game.world.get_children():
  if node.get_script() == load("res://scripts/world/arena.gd"): arena = node
  if node.get_script() == load("res://scripts/world/environment_details.gd"): details = node
 assert(arena != null and details != null and details.art.size() == 3)
 for tex in details.art: assert(tex != null)
 assert(details.get_child_count() == 0 and details.z_index < 0)
 var boundaries := []
 for wall in arena.get_children():
  if wall is StaticBody2D:
   var shape: CollisionShape2D = wall.get_child(0)
   boundaries.append([shape.position,shape.shape.size])
 assert(boundaries.size() == 4)
 assert(boundaries[0][0] == Vector2(640,16) and boundaries[0][1] == Vector2(1280,32))
 assert(boundaries[1][0] == Vector2(640,704) and boundaries[1][1] == Vector2(1280,32))
 assert(boundaries[2][0] == Vector2(16,360) and boundaries[2][1] == Vector2(32,720))
 assert(boundaries[3][0] == Vector2(1264,360) and boundaries[3][1] == Vector2(32,720))
 assert(game.room_id() == "fixed_room_00" and game.recorder.geometry_id == "arena_1280x720_v1")
 var dec = load("res://scripts/world/environment_details.gd")
 for theme in ["catacombs","temple","abyss","citadel"]:
  for name in dec.ART[theme]: assert(ResourceLoader.exists("res://assets/environment/%s.png" % name))
 # Construction does not advance the gameplay global RNG.
 seed(19991)
 var expected := randi()
 seed(19991)
 var extra = dec.new()
 extra.theme = "abyss"
 game.world.add_child(extra)
 assert(randi() == expected)
 extra.queue_free()
 print("PASS themed art loaded; decorative layer has no bodies; boundaries, Echo IDs and RNG unchanged")
 game.queue_free()
 await process_frame
 quit(0)
