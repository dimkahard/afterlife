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
 player.global_position = Vector2(450,350)
 var boss = load("res://scripts/enemies/fighter.gd").new()
 boss.boss = true
 boss.kind = "executioner"
 game.world.add_child(boss)
 boss.set_physics_process(false)
 boss.global_position = Vector2(650,350)
 boss.target = player
 var hp: float = boss.hp
 var pos: Vector2 = boss.global_position
 var rec := JSON.stringify(game.recorder.to_dict())
 seed(29171)
 var expected := randi()
 seed(29171)
 exp._sync_actors(0.01)
 assert(randi() == expected and boss.hp == hp and boss.global_position == pos)
 assert(JSON.stringify(game.recorder.to_dict()) == rec)
 var proxy: Dictionary = exp.proxies[boss.get_instance_id()]
 assert(proxy.has("enemy_model") and not proxy.has("body"))
 var model = proxy.enemy_model
 assert(model.get_script() == load("res://scripts/experimental/executioner_25d.gd"))
 var axe = model.model.find_child("Executioner's axe blade",true,false)
 assert(axe != null and axe.mesh.get_surface_count() == 1)
 assert(axe.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() >= 42)
 assert(model.model.scale.x > 1.4 and model.visible_phase == 1 and not model.phase_two_marks[0].visible)
 assert(model.position.distance_to(exp.to_3d(pos)) < 0.001)
 var other_boss = load("res://scripts/enemies/fighter.gd").new()
 other_boss.boss = true
 other_boss.kind = "executioner"
 game.world.add_child(other_boss)
 other_boss.set_physics_process(false)
 other_boss.global_position = Vector2(100,100)
 exp._sync_actors(0.01)
 var other = exp.proxies[other_boss.get_instance_id()].enemy_model
 var other_axe = other.model.find_child("Executioner's axe blade",true,false)
 assert(axe.mesh == other_axe.mesh and axe.material_override == other_axe.material_override)
 boss.take_damage(170,player,{})
 assert(boss.phase == 2)
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.visible_phase == 2 and model.phase_two_marks[0].visible and not model.phase_three_marks[0].visible)
 assert(other.visible_phase == 1 and not other.phase_two_marks[0].visible)
 assert(is_equal_approx(model.bar_fill.scale.x,boss.hp/boss.max_hp))
 boss._start_windup("charge")
 boss.timer = boss.windup_total*0.45
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.body.rotation.x < -0.25 and model.left_knee.rotation.x > 0.4)
 boss._resolve_windup([player])
 assert(boss.state == "dash" and boss.dash_direction.x < -0.99)
 player.global_position = Vector2(650,200)
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.animation_state == "dash" and absf(model.last_angle+PI/2) < 0.001)
 # Keep the target inside hit range even if move_and_slide is called before
 # the first physics tick (its implicit physics delta can then be zero).
 boss.global_position = Vector2(490,350)
 player.global_position = Vector2(480,350)
 player.hit_invuln = 0
 var old_hp: float = player.hp
 boss._execute_dash(0.03,[player])
 assert(player.hp < old_hp and player in boss.dash_hits)
 var recording = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":3.0,"s":[[0,820,350,0,"idle"]],"e":[]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(recording,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(echo)
 echo.global_position = Vector2(820,350)
 echo.set_physics_process(false)
 var echo_hp: float = echo.hp
 boss.global_position = Vector2(650,350)
 boss.target = player
 boss._start_windup("sentence")
 boss.timer = boss.windup_total*0.38
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.right_arm.rotation.x < -1.7 and model.visible_phase == 2)
 var zones: Array = []
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/enemies/danger_zone.gd") and n.source == boss:
   n.set_physics_process(false)
   zones.append(n)
 assert(zones.size() == 2)
 var echo_zone = zones[0] if zones[0].global_position.distance_to(echo.global_position) < 0.1 else zones[1]
 assert(echo_zone.global_position.distance_to(echo.global_position) < 0.1)
 echo_zone._physics_process(echo_zone.delay+0.01)
 assert(echo.hp < echo_hp and echo.dispersed and echo._dispersed_timer >= 3.0)
 boss.take_damage(170,player,{})
 assert(boss.phase == 3)
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.visible_phase == 3 and model.phase_two_marks[0].visible and model.phase_three_marks[0].visible)
 boss.take_damage(boss.hp+1,player,{})
 assert(boss.dead)
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 model.sync(boss,exp.to_3d(boss.global_position),0.4,exp.camera)
 assert(not model.bar.visible and model.stance.rotation.x > 1.0)
 var id: int = boss.get_instance_id()
 boss.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 print("PASS Executioner axe, actual phases, charge, Sentence vs Echo, RNG isolation and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
