extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "lost"
 exp.game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(450,350)
 enemy.target = exp.game.player
 var hp: float = enemy.hp
 var before: Vector2 = enemy.global_position
 exp._sync_actors(0.01)
 var model = exp.proxies[enemy.get_instance_id()].enemy_model
 assert(model and model.body and model.right_arm and model.left_leg)
 assert(enemy.hp == hp and enemy.global_position == before)
 # Drive a real Lost attack against the player: visual contact must coincide
 # with the simulation's windup -> recover damage boundary.
 var player = exp.game.player
 player.set_physics_process(false)
 player.global_position = enemy.global_position + Vector2(35,0)
 player.invuln = 0.0
 enemy.target = player
 enemy._start_windup("melee")
 var full_windup: float = enemy.windup_total
 enemy.timer = full_windup * 0.52
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.right_arm.rotation.x < -1.40)
 enemy.timer = 0.00001
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 var pre: float = model.right_arm.rotation.x
 var pre_lean: float = model.body.rotation.x
 var player_hp: float = player.hp
 assert(model.animation_state == "windup" and absf(model.last_angle-PI/2.0) < 0.01)
 enemy._resolve_windup([player])
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(player.hp < player_hp and model.animation_state == "recover")
 assert(absf(model.right_arm.rotation.x-pre) < 0.01 and absf(model.body.rotation.x-pre_lean) < 0.01)
 enemy.timer = enemy.recover * 0.75
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.right_arm.rotation.x > pre + 0.2)
 enemy.timer = 0.0
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(absf(model.right_arm.rotation.x+0.28) < 0.01)
 enemy.hp = enemy.max_hp / 2.0
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(is_equal_approx(model.bar_fill.scale.x,0.5) and model.bar.visible)
 enemy.state = "chase"
 enemy.velocity = Vector2(90,0)
 model.sync(enemy,exp.to_3d(enemy.global_position),0.11,exp.camera)
 assert(absf(model.left_leg.rotation.x) > 0.01)
 enemy.dead = true
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 model.sync(enemy,exp.to_3d(enemy.global_position),0.5,exp.camera)
 assert(model.animation_state == "death" and model.stance.rotation.x > 1.2 and not model.bar.visible)
 var id: int = enemy.get_instance_id()
 enemy.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 print("PASS Lost model: movement, warning/strike, direction, health, death, cleanup and simulation isolation")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
