extends SceneTree
# Deliberately staged at the real windup and camera, not a full playthrough.
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1280,720)
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_boss()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 var player = game.player
 var boss = get_nodes_in_group("bosses")[0]
 player.set_physics_process(false)
 boss.set_physics_process(false)
 player.global_position = Vector2(610,370)
 boss.global_position = Vector2(780,350)
 boss.target = player
 boss._start_windup("sentence")
 for zone in game.world.get_children():
  if zone.get_script() == load("res://scripts/enemies/danger_zone.gd"):
   zone.set_physics_process(false)
   zone.elapsed = zone.delay*0.56
 for i in 30: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://boss_warning_25d_preview.png")
 main.close_experimental_25d()
 await process_frame
 quit()
