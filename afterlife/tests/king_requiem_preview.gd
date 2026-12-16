extends SceneTree
## Prepared 2D scene showing the real pending zones; not a live playthrough.
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1280,720)
 root.get_node("Settings").language = "ru"
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 game.room_index = 11
 game.make_room()
 await process_frame
 var king = get_nodes_in_group("bosses")[0]
 var p = game.player
 king.set_physics_process(false)
 p.set_physics_process(false)
 king.global_position = Vector2(860,360)
 p.global_position = Vector2(640,360)
 king.take_damage(king.max_hp*0.83,p,{})
 for guard in get_nodes_in_group("enemies"): guard.set_physics_process(false)
 king.target = p
 king._start_windup("requiem")
 for zone in game.world.get_children():
  if zone.get_script() == load("res://scripts/enemies/danger_zone.gd"):
   zone.set_physics_process(false)
   zone.elapsed = king.windup_total * 0.30
   zone.queue_redraw()
 for i in 8: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://king_requiem_2d_preview.png")
 game.queue_free()
 await process_frame
 quit()
