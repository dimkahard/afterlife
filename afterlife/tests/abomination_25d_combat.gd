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
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "abomination"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(650,350)
 enemy.target = player
 var hp: float = enemy.hp
 var initial_pos: Vector2 = enemy.global_position
 var recording := JSON.stringify(game.recorder.to_dict())
 seed(81317)
 var expected := randi()
 seed(81317)
 exp._sync_actors(0.01)
 assert(randi() == expected and enemy.hp == hp and enemy.global_position == initial_pos)
 assert(JSON.stringify(game.recorder.to_dict()) == recording)
 var model = exp.proxies[enemy.get_instance_id()].enemy_model
 assert(model.get_script() == load("res://scripts/experimental/abomination_25d.gd"))
 assert(model.model.find_child("Hunched back",true,false) and model.model.find_child("Left hooked talon",true,false))
 var second = load("res://scripts/enemies/fighter.gd").new()
 second.kind = "abomination"
 game.world.add_child(second)
 second.set_physics_process(false)
 second.global_position = Vector2(100,100)
 exp._sync_actors(0.01)
 var other = exp.proxies[second.get_instance_id()].enemy_model
 var a = model.model.find_child("Exposed ribcage",true,false)
 var b = other.model.find_child("Exposed ribcage",true,false)
 assert(a.mesh == b.mesh and a.material_override == b.material_override)
 enemy._start_windup("charge")
 enemy.timer = 0.05
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.body.rotation.x < -0.3 and model.left_knee.rotation.x > 0.5 and absf(model.last_angle+PI/2) < 0.01)
 enemy._resolve_windup([player])
 assert(enemy.state == "dash" and enemy.dash_direction.x < -0.99)
 player.global_position = Vector2(650,200)
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.animation_state == "dash" and absf(model.last_angle+PI/2) < 0.01 and model.body.rotation.x > 0.4)
 # move_and_slide uses the engine's physics delta, not the argument passed
 # to _execute_dash. Enter a physics frame and start in actual hit range.
 await physics_frame
 player.global_position = Vector2(500,350)
 enemy.global_position = Vector2(510,350)
 player.hit_invuln = 0
 player.invuln = 0
 var player_hp: float = player.hp
 enemy._execute_dash(0.03,[player])
 assert(player.hp < player_hp and player in enemy.dash_hits)
 var after_dash: float = player.hp
 player.hit_invuln = 0
 enemy._execute_dash(0.0,[player])
 assert(player.hp == after_dash)
 enemy.global_position = Vector2(650,350)
 player.global_position = Vector2(500,350)
 enemy.target = player
 enemy._start_windup("rupture")
 enemy.timer = 0.05
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.left_arm.rotation.x < -1.5 and model.right_arm.rotation.x < -1.2)
 var zones: Array = []
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/enemies/danger_zone.gd") and n.source == enemy:
   n.set_physics_process(false)
   zones.append(n)
 assert(zones.size() == 2 and zones[0].radius == 48.0 and zones[1].radius == 48.0)
 assert(is_equal_approx(zones[1].delay-zones[0].delay,0.28))
 exp._draw_telegraphs()
 assert(exp.marker_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() >= 192)
 player.global_position = zones[0].global_position
 player.hit_invuln = 0
 player_hp = player.hp
 zones[0]._physics_process(zones[0].delay-0.01)
 assert(player.hp == player_hp and not zones[0].exploded)
 zones[0]._physics_process(0.02)
 assert(zones[0].exploded and player.hp < player_hp)
 player.global_position = zones[1].global_position
 player.hit_invuln = 0
 player_hp = player.hp
 zones[1]._physics_process(zones[1].delay+0.01)
 assert(zones[1].exploded and player.hp < player_hp)
 enemy.hp = enemy.max_hp/2.0
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 assert(model.bar.visible and is_equal_approx(model.bar_fill.scale.x,0.5))
 enemy.dead = true
 model.sync(enemy,exp.to_3d(enemy.global_position),0.01,exp.camera)
 model.sync(enemy,exp.to_3d(enemy.global_position),0.4,exp.camera)
 assert(not model.bar.visible and model.stance.rotation.x > 1.0)
 var id: int = enemy.get_instance_id()
 enemy.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 print("PASS Abomination model, charge and dual delayed ruptures, health, RNG isolation and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
