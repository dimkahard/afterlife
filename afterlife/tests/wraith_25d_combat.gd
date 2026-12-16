extends SceneTree
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").blood_enabled = true
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.dead = true
  e.queue_free()
 await process_frame
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "wraith"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 var player = game.player
 player.set_physics_process(false)
 enemy.global_position = player.global_position + Vector2(30,0)
 enemy.target = player
 enemy.state = "chase"
 enemy.age = 0.1
 player.aim_angle = 0.0
 player.hp = 50.0
 player.stats.lifesteal = 1.0
 player.stats.crit = 0.0
 exp._sync_actors(0.01)
 var model = exp.proxies[enemy.get_instance_id()].enemy_model
 assert(model.ethereal)
 var hp: float = enemy.hp
 player._hit_done = false
 player._do_hit()
 exp.combat_vfx_3d.rebuild(exp,exp.camera)
 assert(enemy.hp == hp and player.hp == 50 and exp.combat_vfx_3d.spark_quads == 0 and exp.combat_vfx_3d.blood_quads == 0)
 enemy.age = 1.5
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(not model.ethereal)
 player._hit_done = false
 player._do_hit()
 exp.combat_vfx_3d.rebuild(exp,exp.camera)
 assert(enemy.hp < hp and player.hp > 50 and exp.combat_vfx_3d.spark_quads == 7 and exp.combat_vfx_3d.blood_quads > 0)
 print("PASS real player hit: ethereal Wraith rejects damage/lifesteal/VFX; vulnerable state accepts all")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
