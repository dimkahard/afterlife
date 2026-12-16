extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var rec := {"v":1,"room":"fixed_room_05","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,300,360,0,"idle"],[10,300,360,0,"idle"]],"e":[[0.1,"attack",{"weapon":"broken_blade","aim":0.0,"windup":0.1,"resolved":true,"resolved_damage":20.0}]]}
 save.add_echo("fixed_room_05",rec)
 var snapshot := JSON.stringify(save.data)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,5)
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var player = game.player
 player.set_physics_process(false)
 var boss = get_nodes_in_group("bosses")[0]
 boss.set_physics_process(false)
 var echoes = get_nodes_in_group("echoes")
 assert(game.room_id() == "fixed_room_05" and boss.kind == "hollow_knight" and echoes.size() == 1)
 echoes[0].set_physics_process(false)
 boss.global_position = Vector2(640,360)
 seed(19392)
 var expected := randi()
 seed(19392)
 exp._sync_actors(0.01)
 assert(randi() == expected)
 var projection: Dictionary = exp.proxies[boss.get_instance_id()]
 assert(projection.has("enemy_model") and not projection.has("body"))
 var model = projection.enemy_model
 assert(model.get_script() == load("res://scripts/experimental/hollow_knight_25d.gd"))
 assert(model.model.scale.x > 1.4 and model.model.find_child("Greatsword blade",true,false))
 assert(model.visible_phase == 1 and not model.phase_two_marks[0].visible and not model.phase_three_marks[0].visible)
 var blade = model.model.find_child("Greatsword blade",true,false)
 var grip = model.model.find_child("WeaponPivot",true,false)
 assert(blade.get_parent() == grip)
 for step in 32:
  var direction := Vector2.from_angle(TAU*float(step%8)/8.0)
  var distance: float = [40.0,60.0,80.0,95.0][step/8]
  player.global_position = boss.global_position+direction*distance
  player.hp = player.max_hp
  player.invuln = 0.0
  player.hit_invuln = 0.0
  boss.target = player
  boss._start_windup("melee")
  boss.timer = 0.000001
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  var start: Vector3 = blade.to_global(Vector3(0,0,0))
  var tip: Vector3 = blade.to_global(Vector3(0,1.23,0))
  var target: Vector3 = exp.to_3d(player.global_position)
  var base2: Vector2 = Vector2(start.x,start.z)*exp.UNIT
  var tip2: Vector2 = Vector2(tip.x,tip.z)*exp.UNIT
  var target2: Vector2 = Vector2(target.x,target.z)*exp.UNIT
  var segment: Vector2 = tip2-base2
  var t := clampf((target2-base2).dot(segment)/segment.length_squared(),0,1)
  # Cosmetic projection only: verify the blade, not the grip, reaches contact.
  assert(t > 0.4 and t < 1.0 and (base2+segment*t).distance_to(target2) < 8.0)
  assert(target2.distance_to(Vector2(grip.global_position.x,grip.global_position.z)*exp.UNIT) > 20.0)
  var previous_tip: Vector3 = tip
  var hp: float = player.hp
  boss._resolve_windup([player])
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  assert(player.hp < hp and blade.to_global(Vector3(0,1.23,0)).distance_to(previous_tip) < 0.01)
 # No tracking after warning; leaving sector escapes the real hit.
 player.global_position = boss.global_position+Vector2(80,0)
 boss.target = player
 boss._start_windup("melee")
 boss.timer = 0.000001
 model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
 var committed: Vector3 = blade.to_global(Vector3(0,1.23,0))
 player.global_position = boss.global_position+Vector2(0,150)
 player.invuln = 0
 player.hit_invuln = 0
 var safe_hp: float = player.hp
 model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
 assert(committed.distance_to(blade.to_global(Vector3(0,1.23,0))) < 0.001)
 boss._resolve_windup([player])
 assert(player.hp == safe_hp)
 # Actual threshold spawns a hostile projection of this room's real recording.
 boss.take_damage(250,player,{})
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(boss.phase == 2 and model.visible_phase == 2 and model.phase_two_marks[0].visible)
 var mirror = get_nodes_in_group("hostile_echoes")[0]
 mirror.set_physics_process(false)
 assert(mirror.recording == echoes[0].recording and mirror.recording.room_id == "fixed_room_05")
 exp._sync_actors(0.01)
 var mirror_projection: Dictionary = exp.proxies[mirror.get_instance_id()]
 assert(mirror_projection.has("echo_model") and mirror_projection.echo_model.spectral_tint.r > 0.9)
 player.global_position = Vector2(345,360)
 player.invuln = 0
 player.hit_invuln = 0
 var mirror_hp: float = player.hp
 mirror._physics_process(0.16)
 assert(player.hp < mirror_hp)
 # Third phase, repeated attack detection and actual projectile volley.
 boss.take_damage(200,player,{})
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(boss.phase == 3 and model.visible_phase == 3 and model.phase_three_marks[0].visible)
 for i in 3: player.attacked.emit(0,0.0,false)
 assert(boss.counter_ready and boss._choose_pattern(90.0) == "counter")
 boss.target = player
 boss._start_windup("volley")
 boss.timer = boss.windup_total*0.1
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 assert(model.left_arm.rotation.x < -1.0)
 var count_before: int = game.world.get_child_count()
 boss._resolve_windup([player])
 var bolts := 0
 for node in game.world.get_children():
  if node.get_script() == load("res://scripts/player/soul_bolt.gd") and not node.from_player: bolts += 1
 assert(bolts == 5 and game.world.get_child_count() >= count_before+5)
 # A stationary target outside actual reach must not trigger the counter.
 boss.state = "chase"
 boss.stagger = 0
 boss.counter_ready = true
 boss.global_position = Vector2(640,360)
 player.global_position = Vector2(750,360)
 boss._physics_process(0.001)
 assert(boss.state == "chase" and boss.counter_ready)
 # Real lethal hit clears the boss-created mirror and its hostile projectiles.
 boss.take_damage(boss.hp+100,player,{})
 assert(boss.dead and mirror.dead and get_nodes_in_group("hostile_echoes").is_empty())
 for node in game.world.get_children():
  if node.get_script() == load("res://scripts/player/soul_bolt.gd") and not node.from_player: assert(node.is_queued_for_deletion())
 model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
 model.sync(boss,exp.to_3d(boss.global_position),0.5,exp.camera)
 assert(not model.bar.visible and model.stance.rotation.x > 1.2)
 main.close_experimental_25d()
 await process_frame
 assert(JSON.stringify(save.data) == snapshot and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS 3D Hollow Knight, 32 sword contacts, locked hit, three phases, real Mirror Echo, counter and volley")
 quit()
