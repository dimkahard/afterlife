extends SceneTree
## Staged screenshot of an actual room-08 boss and its real warning zone.
func _initialize(): call_deferred("run")
func run():
 root.get_node("SaveSys").reset_all()
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_beast()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var boss = get_nodes_in_group("bosses")[0]
 var player = game.player
 boss.set_physics_process(false)
 player.set_physics_process(false)
 player.global_position = Vector2(520,360)
 boss.global_position = Vector2(735,360)
 boss.target = player
 boss.take_damage(300,player,{})
 boss._start_windup("leap")
 # Advance the real Fighter trajectory to an airborne physics sample.
 boss._physics_process(boss.windup_total*0.72)
 exp._process(0.01)
 for i in 6: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://beast_airborne_25d_preview.png")
 main.close_experimental_25d()
 await process_frame
 print("PASS staged Beast airborne physics preview")
 quit()
