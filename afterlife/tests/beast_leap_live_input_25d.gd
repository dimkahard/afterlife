extends SceneTree
## Initial positions and next attack are staged, then real AI, physics and
## keyboard dodge run without disabling either character's processing.
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").reset_bindings()
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_beast()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 var p = game.player
 var boss = get_nodes_in_group("bosses")[0]
 p.global_position = Vector2(550,360)
 boss.global_position = Vector2(800,360)
 boss.attack_count = 1 # next eligible AI pattern at this range is leap
 var deadline := Time.get_ticks_msec()+8000
 while not (boss.state == "windup" and boss.chosen_pattern == "leap") and not p.dead and Time.get_ticks_msec() < deadline:
  await process_frame
 if p.dead or boss.chosen_pattern != "leap" or boss.state != "windup":
  print("FAIL_LIVE_LEAP_START state=",boss.state," pattern=",boss.chosen_pattern)
  quit(1)
  return
 var landing: Vector2 = boss.attack_point
 var origin: Vector2 = boss.global_position
 print("READY_LIVE_LEAP")
 var did_dodge := false
 var moved_steps := 0
 var previous: Vector2 = origin
 var peak := 0.0
 deadline = Time.get_ticks_msec()+8000
 while boss.state == "windup" and not p.dead and Time.get_ticks_msec() < deadline:
  await physics_frame
  if p.dodging: did_dodge = true
  if previous.distance_to(boss.global_position) > 0.05: moved_steps += 1
  previous = boss.global_position
  peak = maxf(peak,boss.leap_progress)
 if p.dead or boss.state != "recover" or boss.global_position.distance_to(landing) > 0.5 or moved_steps < 3 or peak < 0.15 or not did_dodge:
  print("FAIL_LIVE_LEAP state=",boss.state," hp=",p.hp," steps=",moved_steps," progress=",peak," dodge=",did_dodge," landing_error=",boss.global_position.distance_to(landing))
  quit(1)
  return
 if not game.recorder.events.any(func(e): return e[1] == "dodge"):
  print("FAIL_LIVE_LEAP_RECORD")
  quit(1)
  return
 print("PASS_LIVE_LEAP real boss AI flight and keyboard dodge, trajectory ticks=",moved_steps)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit()
