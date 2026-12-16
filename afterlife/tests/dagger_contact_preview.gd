extends SceneTree
## Posed close-up from the game's actual top-down camera; not a live combat recording.
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1280,720)
 root.get_node("SaveSys").reset_all()
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 var p = game.player
 p.set_physics_process(false)
 p.global_position = Vector2(595,360)
 p.weapon_id = "twin_daggers"
 p.combo_index = 1
 p.aim_angle = 0
 var hunter = load("res://scripts/enemies/fighter.gd").new()
 hunter.kind = "hunter"
 game.world.add_child(hunter)
 hunter.set_physics_process(false)
 hunter.global_position = Vector2(635,360)
 hunter.target = p
 hunter._start_windup("melee")
 hunter.timer = hunter.windup_total*0.35
 p.attacking = true
 p.attack_phase = "active"
 p.attack_timer = float(p._wpn().active)
 exp._process(0.01)
 exp.camera.size = 4.4
 for i in 6: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://dagger_contact_25d.png")
 main.close_experimental_25d()
 await process_frame
 quit()
