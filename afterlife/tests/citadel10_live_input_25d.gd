extends SceneTree
## Physical keyboard/mouse via Xvfb; boss and player physics are never disabled.
## Initial positions are staged; all damage, AI, dodge and recording are real.
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.reset_bindings()
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 387
 save.save_game()
 var before: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 var p = game.player
 # Stage the real room-10 wave, then leave all actors and input live.
 game.room_index = 10
 game.make_room()
 p = game.player
 exp._sync_area_visuals()
 await process_frame
 var wave = get_nodes_in_group("enemies")
 assert(wave.size() == 5 and exp.visual_area == 3)
 var boss = wave[1] # Brute, rather than the evasive ranged Cultist.
 p.global_position = Vector2(620,360)
 boss.global_position = Vector2(675,360)
 var initial_hp: float = boss.hp
 # Real aim goes through screen projection; wait for camera to update.
 await process_frame
 var aim: Vector2 = exp.camera.unproject_position(exp.to_3d(boss.global_position))
 print("READY_LIVE_ATTACK ",int(aim.x)," ",int(aim.y))
 var deadline := Time.get_ticks_msec()+12000
 while boss.hp >= initial_hp and not p.dead and Time.get_ticks_msec() < deadline: await process_frame
 if boss.hp >= initial_hp or p.dead:
  print("FAIL_LIVE_ATTACK player_hp=",p.hp," boss_hp=",boss.hp," aim=",p.aim_angle," attack_events=",game.recorder.events)
  quit(1)
  return
 if not game.recorder.events.any(func(e): return e[1] == "attack" and e[2].get("resolved",false)):
  print("FAIL_LIVE_RECORDING")
  quit(1)
  return
 deadline = Time.get_ticks_msec()+10000
 while (p.attacking or p.state in [p.S.HURT,p.S.CAST,p.S.PARRY] or p.dodging) and not p.dead and Time.get_ticks_msec() < deadline: await process_frame
 if p.dead:
  print("FAIL_LIVE_BEFORE_DODGE")
  quit(1)
  return
 print("READY_LIVE_DODGE boss_hp=",boss.hp," player_hp=",p.hp)
 deadline = Time.get_ticks_msec()+10000
 var observed := false
 while Time.get_ticks_msec() < deadline and not p.dead:
  if p.dodging and game.recorder.events.any(func(e): return e[1] == "dodge"):
   observed = true
   break
  await process_frame
 if not observed:
  print("FAIL_LIVE_DODGE hp=",p.hp," state=",p.state," attacks=",boss.attack_count)
  quit(1)
  return
 if boss.attack_count < 1:
  deadline = Time.get_ticks_msec()+5000
  while boss.attack_count < 1 and not p.dead and Time.get_ticks_msec() < deadline: await process_frame
 if boss.attack_count < 1:
  print("FAIL_LIVE_AI attacks=",boss.attack_count)
  quit(1)
  return
 print("PASS_LIVE_CITADEL10 real mouse attack, damage, boss AI and keyboard dodge; attacks=",boss.attack_count)
 main.close_experimental_25d()
 await process_frame
 if save.data != before or FileAccess.get_file_as_string("user://save.json") != disk or save.writes_suspended:
  print("FAIL_LIVE_ISOLATION")
  quit(1)
  return
 print("PASS_LIVE_ISOLATION")
 main.queue_free()
 await process_frame
 quit(0)
