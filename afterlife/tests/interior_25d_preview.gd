extends SceneTree
## Staged: room loaded directly and enemy AI disabled for visual inspection.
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
 for room in [0,4]:
  if room != 0:
   game.room_index = room
   game.make_room()
   game.player.external_aim_enabled = true
   for node in exp.hud.get_children():
    if node.get_script() == load("res://scripts/ui/combat_hud.gd"): node.player = game.player
   exp._sync_area_visuals()
  for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
  for i in 10: await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://interior_25d_room_%02d.png" % room)
 print("PASS staged catacomb and temple interiors")
 main.close_experimental_25d()
 await process_frame
 quit()
