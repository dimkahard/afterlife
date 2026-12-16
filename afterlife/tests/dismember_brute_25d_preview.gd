extends SceneTree
## Staged lethal cut for visual inspection, not a completed combat encounter.
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.language = "ru"
 settings.blood_enabled = true
 settings.dismemberment_enabled = true
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(560,360)
 player.aim_angle = 0.0
 player.weapon_id = "broken_blade"
 player.stats.crit = 0.0
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "brute"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(595,360)
 enemy.hp = 1.0
 exp._sync_actors(0.01)
 var model = exp.proxies[enemy.get_instance_id()].enemy_model
 player._try_heavy()
 player.attack_timer = 0.0001
 player._update_timers(0.001)
 assert(enemy.dead and enemy.dismembered)
 exp._sync_actors(0.02)
 assert(model.detached_limbs.size() == 4)
 for part in model.detached_limbs:
  part.set_process(false)
  part._process(0.22)
 exp._sync_actors(0.05)
 exp.combat_vfx_3d.rebuild(exp,exp.camera)
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://dismember_brute_25d_preview.png")
 print("PASS staged Brute lethal cut visual")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
