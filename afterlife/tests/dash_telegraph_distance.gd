extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 game.player.global_position = Vector2(100,600)
 game.player.set_physics_process(false)
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 for kind in ["hunter","abomination","lost"]:
  var foe = load("res://scripts/enemies/fighter.gd").new()
  foe.kind = kind
  foe.position = Vector2(400,360)
  game.world.add_child(foe)
  foe.dash_direction = Vector2.RIGHT
  foe.dash_time = foe.dash_duration()
  foe.state = "dash"
  var start: Vector2 = foe.global_position
  var limit: float = foe.dash_warning_distance()
  var frames := 0
  while foe.state == "dash" and frames < 120:
   await physics_frame
   frames += 1
  assert(frames < 120)
  var actual: float = foe.global_position.distance_to(start)
  assert(actual > 0 and actual <= limit + 0.1)
  foe.queue_free()
  await process_frame
 print("PASS real fixed-step dash travel stays inside conservative warning distance")
 game.queue_free()
 await process_frame
 quit(0)
