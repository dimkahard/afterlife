extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.blood_enabled = true
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var enemy = get_nodes_in_group("enemies")[0]
 enemy.set_physics_process(false)
 var rec_before = JSON.stringify(game.recorder.to_dict())
 var hp: float = enemy.hp
 enemy.take_damage(3,game.player,{"echo":true})
 assert(is_equal_approx(enemy.hp,hp-3))
 var blood = null
 var impact = null
 for node in game.world.get_children():
  if node.get_script() == load("res://scripts/vfx/blood.gd"): blood = node
  if node.get_script() == load("res://scripts/vfx/impact_feedback.gd"): impact = node
 assert(blood != null and impact != null)
 assert(impact.tint.b > impact.tint.r)
 blood.age = 0.10
 impact.age = 0.05
 var fx = exp.combat_vfx_3d
 seed(937)
 var expected := randi()
 seed(937)
 fx.rebuild(exp,exp.camera)
 assert(randi() == expected)
 assert(fx.blood_quads == 24 and fx.spark_quads == 7)
 assert(fx.geometry.get_surface_count() == 1)
 var arrays = fx.geometry.surface_get_arrays(0)
 assert(arrays[Mesh.ARRAY_VERTEX].size() == (24+7)*6+3)
 assert(JSON.stringify(game.recorder.to_dict()) == rec_before)
 blood.age = 1.0
 impact.age = 0.2
 fx.rebuild(exp,exp.camera)
 assert(fx.blood_quads == 12 and fx.spark_quads == 7)
 settings.blood_enabled = false
 fx.rebuild(exp,exp.camera)
 assert(fx.blood_quads == 0 and fx.spark_quads == 7)
 blood.queue_free()
 impact.queue_free()
 fx.rebuild(exp,exp.camera)
 assert(fx.blood_quads == 0 and fx.spark_quads == 0)
 var wraith = load("res://scripts/enemies/fighter.gd").new()
 wraith.kind = "wraith"
 game.world.add_child(wraith)
 wraith.set_physics_process(false)
 wraith.age = 0.1
 wraith.state = "chase"
 var whp: float = wraith.hp
 wraith.take_damage(8,game.player,{})
 assert(wraith.hp == whp)
 fx.rebuild(exp,exp.camera)
 assert(fx.blood_quads == 0 and fx.spark_quads == 0)
 settings.blood_enabled = true
 print("PASS 2.5D blood and sparks project only real hit events, respect settings, expire, and do not use combat RNG")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
