extends SceneTree
## Real AI and physics; only the player's controls are left untouched.
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 # Let actual physics and AI choose and approach the real player.
 for i in 26: await physics_frame
 await process_frame
 var count := 0
 for e in get_nodes_in_group("enemies"):
  if not exp.simulation.is_ancestor_of(e) or not is_instance_valid(e.target): continue
  var visual = exp.proxies[e.get_instance_id()].enemy_model
  var direction: Vector2 = e.target.global_position - e.global_position
  var angle: float = visual.figure.rotation.y if e.kind == "wraith" else visual.model.rotation.y
  var forward := Vector2(sin(angle),cos(angle))
  if e.state == "chase" and direction.length_squared() > 0.01:
   assert(forward.dot(direction.normalized()) > 0.995)
   count += 1
 assert(count >= 1)
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://enemy_facing_live_25d.png")
 print("PASS live physics preview enemies targeting actual player count=",count)
 main.close_experimental_25d()
 await process_frame
 quit()
