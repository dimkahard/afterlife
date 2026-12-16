extends SceneTree
## Staged pose of the actual 2.5D proxy. Not a natural fight or balance test.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,5)
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 var boss = get_nodes_in_group("bosses")[0]
 var p = game.player
 exp.set_process(false)
 boss.set_physics_process(false)
 p.set_physics_process(false)
 p.global_position = Vector2(490,360)
 boss.global_position = Vector2(610,360)
 boss.target = p
 boss.take_damage(250,p,{})
 boss._start_windup("melee")
 boss.timer = boss.windup_total*0.38
 exp._sync_actors(0.01)
 exp._draw_telegraphs()
 exp._process(0.01)
 for i in 8: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://hollow_knight_25d_preview.png")
 print("PASS staged Hollow Knight 2.5D pose")
 main.close_experimental_25d()
 await process_frame
 quit()
