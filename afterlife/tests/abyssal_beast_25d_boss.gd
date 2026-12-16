extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 157
 save.save_game()
 var disk_before := FileAccess.get_file_as_string("user://save.json")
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
 var boss = load("res://scripts/enemies/fighter.gd").new()
 boss.kind = "abyssal_beast"
 boss.boss = true
 game.world.add_child(boss)
 boss.set_physics_process(false)
 boss.global_position = Vector2(650,350)
 boss.target = player
 var hp: float = boss.hp
 var pos: Vector2 = boss.global_position
 var recording := JSON.stringify(game.recorder.to_dict())
 seed(35619)
 var expected := randi()
 seed(35619)
 exp._sync_actors(0.01)
 assert(randi() == expected and boss.hp == hp and boss.global_position == pos)
 assert(JSON.stringify(game.recorder.to_dict()) == recording)
 var proxy: Dictionary = exp.proxies[boss.get_instance_id()]
 assert(proxy.has("enemy_model") and not proxy.has("body"))
 var model = proxy.enemy_model
 assert(model.get_script() == load("res://scripts/experimental/abyssal_beast_25d.gd"))
 assert(model.model.scale.x > 2.0 and model.tail and model.model.find_child("Long beast skull",true,false))
 assert(model.model.find_child("Swept skull horn",true,false) and model.model.find_child("Tail blade",true,false))
 assert(model.visible_phase == 1 and not model.phase_two_marks[0].visible and not model.phase_three_marks[0].visible)
 assert(is_equal_approx(model.bar_fill.scale.x,1.0))
 # Hit the actual thresholds through Fighter.take_damage, not phase assignment.
 boss.take_damage(300,player,{})
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(boss.phase == 2 and model.visible_phase == 2 and model.phase_two_marks[0].visible and not model.phase_three_marks[0].visible)
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_08","geometry":"arena_1280x720_v1","t":3.0,"s":[[0,800,350,0,"idle"]],"e":[]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 echo.global_position = Vector2(800,350)
 boss.attack_count = 0
 assert(boss._choose_pattern(150.0) == "rift")
 boss._start_windup("rift")
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 boss.timer = boss.windup_total*0.1
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.left_arm.rotation.x < -0.8)
 var zones: Array = game.world.get_children().filter(func(n): return n.get_script() == load("res://scripts/enemies/danger_zone.gd") and n.source == boss and not n.is_queued_for_deletion())
 assert(zones.size() == 1 and zones[0].global_position == echo.global_position)
 zones[0].set_physics_process(false)
 var echo_hp: float = echo.hp
 zones[0]._physics_process(zones[0].delay + 0.01)
 assert(zones[0].exploded and echo.hp < echo_hp and echo.dispersed)
 boss.take_damage(250,player,{})
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(boss.phase == 3 and model.visible_phase == 3 and model.phase_three_marks[0].visible)
 assert(is_equal_approx(model.bar_fill.scale.x,boss.hp/boss.max_hp))
 boss.target = player
 boss._start_windup("leap")
 boss.timer = boss.windup_total*0.1
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.left_knee.rotation.x > 0.5 and model.body.rotation.x < -0.2)
 boss._resolve_windup([player])
 assert(boss.global_position.distance_to(player.global_position) < 0.01 and boss.state == "recover")
 boss.dead = true
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 model.sync(boss,exp.to_3d(boss.global_position),0.5,exp.camera)
 assert(not model.bar.visible and model.stance.rotation.x > 1.2)
 var id: int = boss.get_instance_id()
 boss.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(id) and model.is_queued_for_deletion())
 main.close_experimental_25d()
 await process_frame
 assert(FileAccess.get_file_as_string("user://save.json") == disk_before and not save.writes_suspended)
 print("PASS large Beast 3D model, real three phases, Echo-targeted rift, leap, death, RNG and save isolation")
 main.queue_free()
 await process_frame
 quit()
