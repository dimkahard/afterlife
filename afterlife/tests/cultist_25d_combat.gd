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
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(500,350)
 var cult = load("res://scripts/enemies/fighter.gd").new()
 cult.kind = "cultist"
 game.world.add_child(cult)
 cult.set_physics_process(false)
 cult.global_position = Vector2(600,350)
 cult.target = player
 var hp: float = cult.hp
 var before: Vector2 = cult.global_position
 var recording := JSON.stringify(game.recorder.to_dict())
 seed(5341)
 var expected := randi()
 seed(5341)
 exp._sync_actors(0.01)
 assert(randi() == expected and cult.hp == hp and cult.global_position == before)
 assert(JSON.stringify(game.recorder.to_dict()) == recording)
 var model = exp.proxies[cult.get_instance_id()].enemy_model
 assert(model.get_script() == load("res://scripts/experimental/cultist_25d.gd"))
 assert(model.model.find_child("Cinder crystal",true,false) and model.left_arm and model.right_knee)
 var second = load("res://scripts/enemies/fighter.gd").new()
 second.kind = "cultist"
 game.world.add_child(second)
 second.set_physics_process(false)
 second.global_position = Vector2(150,150)
 exp._sync_actors(0.01)
 var other = exp.proxies[second.get_instance_id()].enemy_model
 var crystal = model.model.find_child("Cinder crystal",true,false)
 var crystal2 = other.model.find_child("Cinder crystal",true,false)
 assert(crystal.mesh == crystal2.mesh and crystal.material_override == crystal2.material_override)
 cult._start_windup("shot")
 cult.timer = 0.1
 model.sync(cult,exp.to_3d(cult.global_position),0.02,exp.camera)
 assert(model.animation_state == "windup" and model.left_arm.rotation.x < -0.9 and absf(model.last_angle+PI/2) < 0.01)
 player.global_position = Vector2(500,380)
 model.sync(cult,exp.to_3d(cult.global_position),0.01,exp.camera)
 assert(absf(model.last_angle+PI/2) < 0.01)
 player.global_position = Vector2(500,350)
 cult._resolve_windup([player])
 var projectile = null
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/player/soul_bolt.gd"): projectile = n
 assert(projectile != null and not projectile.from_player and projectile.dir.x < -0.99)
 projectile.set_physics_process(false)
 exp._sync_projectiles()
 assert(exp.effect_proxies.has(projectile.get_instance_id()))
 var old_hp: float = player.hp
 projectile._physics_process(0.2)
 assert(player.hp < old_hp and projectile.is_queued_for_deletion())
 cult._start_windup("impact")
 cult.timer = 0.1
 model.sync(cult,exp.to_3d(cult.global_position),0.01,exp.camera)
 assert(model.left_arm.rotation.x < -1.5 and model.right_arm.rotation.x < -1.0)
 var zone = null
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/enemies/danger_zone.gd"): zone = n
 assert(zone != null and zone.source == cult and zone.radius == 62.0)
 cult.hp = cult.max_hp/2.0
 model.sync(cult,exp.to_3d(cult.global_position),0.01,exp.camera)
 assert(is_equal_approx(model.bar_fill.scale.x,0.5) and model.bar.visible)
 cult.dead = true
 model.sync(cult,exp.to_3d(cult.global_position),0.01,exp.camera)
 model.sync(cult,exp.to_3d(cult.global_position),0.4,exp.camera)
 assert(not model.bar.visible and model.stance.rotation.x > 1.0)
 var id: int = cult.get_instance_id()
 cult.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 print("PASS Cultist 3D projection, real shot, zone, RNG isolation, shared resources and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
