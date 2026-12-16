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
 var game = exp.game
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 var wraith = load("res://scripts/enemies/fighter.gd").new()
 wraith.kind = "wraith"
 game.world.add_child(wraith)
 wraith.set_physics_process(false)
 wraith.global_position = Vector2(450,350)
 wraith.target = game.player
 wraith.state = "chase"
 wraith.age = 0.2
 var hp: float = wraith.hp
 var old_pos: Vector2 = wraith.global_position
 var rec := JSON.stringify(game.recorder.to_dict())
 exp._sync_actors(0.01)
 var proxy: Dictionary = exp.proxies[wraith.get_instance_id()]
 assert(proxy.has("enemy_model") and not proxy.has("body"))
 var model = proxy.enemy_model
 assert(model.get_script() == load("res://scripts/experimental/wraith_25d.gd"))
 assert(model.figure and model.hood and model.left_arm and model.right_arm)
 assert(model.ethereal and is_equal_approx(model.pieces[0].node.material_override.albedo_color.a,0.25))
 assert(model.pieces[0].node.material_override.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
 assert(wraith.hp == hp and wraith.global_position == old_pos and JSON.stringify(game.recorder.to_dict()) == rec)
 wraith.take_damage(5,game.player,{})
 assert(wraith.hp == hp)
 assert(get_nodes_in_group("impact_feedback").is_empty())
 wraith.age = 1.2
 model.sync(wraith,exp.to_3d(wraith.global_position),0.01,exp.camera)
 assert(not model.ethereal and is_equal_approx(model.pieces[0].node.material_override.albedo_color.a,1.0))
 assert(model.pieces[0].node.material_override.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
 wraith.take_damage(5,game.player,{})
 assert(wraith.hp == hp-5 and not get_nodes_in_group("impact_feedback").is_empty())
 # Attack is always vulnerable even during the normally ethereal age range.
 wraith.age = 0.1
 wraith.state = "windup"
 wraith.attack_point = wraith.global_position + Vector2(100,0)
 wraith.timer = 0.1
 wraith.windup_total = 0.4
 model.sync(wraith,exp.to_3d(wraith.global_position),0.01,exp.camera)
 assert(not model.ethereal and absf(model.last_angle-PI/2) < 0.01 and model.right_arm.rotation.x < -0.4)
 assert(model.bar.visible and is_equal_approx(model.bar_fill.scale.x,wraith.hp/wraith.max_hp))
 var second = load("res://scripts/enemies/fighter.gd").new()
 second.kind = "wraith"
 game.world.add_child(second)
 second.set_physics_process(false)
 second.state = "chase"
 second.age = 0.3
 exp._sync_actors(0.01)
 var other = exp.proxies[second.get_instance_id()].enemy_model
 assert(other.ethereal and other.pieces[0].node.mesh == model.pieces[0].node.mesh)
 assert(not model.ethereal and model.pieces[0].node.material_override.albedo_color.a > other.pieces[0].node.material_override.albedo_color.a)
 wraith.dead = true
 model.sync(wraith,exp.to_3d(wraith.global_position),0.01,exp.camera)
 model.sync(wraith,exp.to_3d(wraith.global_position),0.4,exp.camera)
 assert(model.animation_state == "death" and not model.bar.visible and model.pieces[0].node.transparency > 0.6)
 var id: int = wraith.get_instance_id()
 wraith.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 print("PASS Wraith 3D model, exact damage immunity, material separation, attack, health, death and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
