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
 enemy.kind = "hunter"
 exp.game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(450,350)
 enemy.target = exp.game.player
 var hp: float = enemy.hp
 var before: Vector2 = enemy.global_position
 exp._sync_actors(0.01)
 var proxy: Dictionary = exp.proxies[enemy.get_instance_id()]
 assert(proxy.has("enemy_model") and not proxy.has("body"))
 var model = proxy.enemy_model
 assert(model.get_script() == load("res://scripts/experimental/hunter_25d.gd"))
 assert(model.model and model.body and model.head and model.left_knee and model.right_knee)
 var right_blade = model.model.find_child("Right hooked blade",true,false)
 assert(right_blade != null and right_blade.mesh.get_surface_count() == 1)
 assert(right_blade.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() >= 18)
 assert(model.model.find_child("Left hooked blade",true,false) != null)
 var hood = model.model.find_child("Faceted hood",true,false)
 var cape = model.model.find_child("Torn hunter cloak",true,false)
 var boot = model.model.find_child("Right boot",true,false)
 assert(hood != null and cape != null and boot != null)
 assert(hood.mesh.get_surface_count() == 1 and cape.mesh.get_surface_count() == 1)
 assert(cape.material_override.cull_mode == BaseMaterial3D.CULL_DISABLED)
 assert(model.model.find_child("Right blade ridge",true,false) != null)
 assert(model.model.find_child("Hunter satchel",true,false) != null)
 var another = load("res://scripts/enemies/fighter.gd").new()
 another.kind = "hunter"
 exp.game.world.add_child(another)
 another.set_physics_process(false)
 exp._sync_actors(0.01)
 var other_model = exp.proxies[another.get_instance_id()].enemy_model
 var other_blade = other_model.model.find_child("Right hooked blade",true,false)
 assert(other_model != model and other_blade.mesh == right_blade.mesh and other_blade.material_override == right_blade.material_override)
 assert(enemy.hp == hp and enemy.global_position == before)
 # The Hunter's charge must visually flow through both real state changes.
 var player = exp.game.player
 player.set_physics_process(false)
 player.global_position = enemy.global_position + Vector2(100,0)
 enemy.target = player
 enemy._start_windup("charge")
 enemy.timer = enemy.windup_total * 0.45
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.animation_state == "windup" and absf(model.last_angle-PI/2) < 0.01)
 assert(model.left_knee.rotation.x > 0.5 and model.body.rotation.x < -0.3)
 enemy.timer = 0.000001
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 var before_launch := [model.body.rotation.x,model.left_arm.rotation.x,model.right_arm.rotation.x,model.left_leg.rotation.x,model.left_knee.rotation.x]
 enemy._resolve_windup([player])
 assert(enemy.state == "dash")
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 var at_launch := [model.body.rotation.x,model.left_arm.rotation.x,model.right_arm.rotation.x,model.left_leg.rotation.x,model.left_knee.rotation.x]
 for i in before_launch.size(): assert(absf(before_launch[i]-at_launch[i]) < 0.01)
 # Confirm the true dash hits; move_and_slide uses the engine physics delta.
 await physics_frame
 enemy.global_position = Vector2(450,350)
 player.global_position = Vector2(460,350)
 player.invuln = 0.0
 player.hit_invuln = 0.0
 var hp_before: float = player.hp
 enemy._execute_dash(0.01,[player])
 assert(player.hp < hp_before and player in enemy.dash_hits)
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.animation_state == "dash" and absf(model.last_angle-PI/2) < 0.01)
 var before_recover := [model.body.rotation.x,model.left_arm.rotation.x,model.right_arm.rotation.x,model.left_leg.rotation.x,model.left_knee.rotation.x]
 enemy.dash_time = 0.001
 enemy.attack_point = enemy.global_position - Vector2(30,0) # overshot: no instant visual reversal
 enemy._execute_dash(0.01,[])
 assert(enemy.state == "recover")
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(absf(model.last_angle-PI/2) < 0.01)
 var at_recover := [model.body.rotation.x,model.left_arm.rotation.x,model.right_arm.rotation.x,model.left_leg.rotation.x,model.left_knee.rotation.x]
 for i in before_recover.size(): assert(absf(before_recover[i]-at_recover[i]) < 0.01)
 enemy.timer = 0.0
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(absf(model.body.rotation.x) < 0.01 and absf(model.right_arm.rotation.x + 0.28) < 0.01)
 enemy.hp = enemy.max_hp/2.0
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(is_equal_approx(model.bar_fill.scale.x,0.5) and model.bar.visible)
 enemy.state = "chase"
 enemy.velocity = Vector2(100,0)
 model.sync(enemy,exp.to_3d(enemy.global_position),0.12,exp.camera)
 assert(absf(model.left_leg.rotation.x) > 0.01)
 enemy.dead = true
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 model.sync(enemy,exp.to_3d(enemy.global_position),0.5,exp.camera)
 assert(model.stance.rotation.x > 1.2 and not model.bar.visible)
 var id: int = enemy.get_instance_id()
 enemy.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 print("PASS Hunter 3D geometry, combat-facing charge, dash, movement, health, death and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
