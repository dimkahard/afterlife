extends SceneTree
## Stages the persistent arena directly in room 11; this is NOT a normal route.
## The boss victory is scripted; UI/exit/recording/saves are real game systems.
func _initialize(): call_deferred("run")
func interact():
 var e := InputEventAction.new()
 e.action = "interact"
 e.pressed = true
 return e
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 for i in 5:
  var rec := {"v":1,"room":"fixed_room_11","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,550,360,0,"idle"],[10,550,360,0,"idle"]],"e":[[0.1,"attack",{"weapon":"broken_blade","aim":0.0,"windup":0.1,"resolved":true,"resolved_damage":20.0}]]}
  save.add_echo("fixed_room_11",rec)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 game.room_index = 11
 game.make_room()
 game.player.set_physics_process(false)
 var king = get_nodes_in_group("bosses")[0]
 king.set_physics_process(false)
 king.global_position = Vector2(595,360)
 var ghosts = get_nodes_in_group("echoes")
 assert(ghosts.size() == 5 and root.get_node("GameState").active_echo_count == 5)
 arena._begin_finale()
 assert(not save.data.has("finale") and main.mode == "main_25d")
 for ghost in ghosts:
  ghost.set_physics_process(false)
  ghost.global_position = Vector2(550,360)
  var hp: float = king.hp
  ghost._fire_event(0,ghost.recording.events[0])
  ghost._swing_timer = .05
  ghost._update_swing_hit()
  assert(king.hp < hp)
 game.recorder.tick(.2,game.player.global_position,0.0,"idle",Vector2.ZERO)
 king.take_damage(king.hp-king.max_hp*.16,game.player,{})
 assert(king.phase == 4 and king.summons == 2)
 var guards = get_nodes_in_group("enemies")
 assert(guards.size() == 2)
 for guard in guards: guard.set_physics_process(false)
 king.take_damage(king.hp+10000,game.player,{})
 await process_frame
 await process_frame
 assert(not game.room_cleared and game.pending_rewards.is_empty())
 arena._begin_finale()
 assert(not save.data.has("finale"))
 for guard in guards: guard.take_damage(guard.hp+10000,game.player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and not game.pending_rewards.is_empty())
 arena._begin_finale()
 assert(not save.data.has("finale"))
 game.choose_room_reward(game.pending_rewards[0])
 assert(save.data.run.room_index == 11 and save.data.run.cleared and save.data.run.pending_rewards.is_empty())
 var checkpoint: Dictionary = save.data.run.duplicate(true)
 assert(checkpoint.current_recording.room == "fixed_room_11" and checkpoint.current_recording.s.size() >= 2)
 assert(save.get_echoes("fixed_room_11").size() == 5)
 if "uncertain" in OS.get_cmdline_user_args():
  assert(FileAccess.file_exists(save.BAK_PATH))
  assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(save.SAVE_PATH)) == OK)
  game.player.global_position = Vector2(300,100)
  arena._input(interact())
  assert(arena.finale_uncertain and save.writes_suspended and game.process_mode == Node.PROCESS_MODE_DISABLED)
  assert(main.mode == "main_25d" and not save.data.has("finale"))
  arena._input(interact())
  assert(not FileAccess.file_exists(save.SAVE_PATH))
  print("PASS uncertain arena save blocks simulation, input and future writes")
  main.queue_free()
  await process_frame
  quit()
  return
 # Deliberately block the temporary save file and verify safe retry.
 var tmp: String = ProjectSettings.globalize_path(save.TMP_PATH)
 if FileAccess.file_exists(save.TMP_PATH): DirAccess.remove_absolute(tmp)
 assert(DirAccess.make_dir_absolute(tmp) == OK)
 game.player.global_position = Vector2(300,100) # away from dropped loot
 arena._input(interact())
 assert(arena.finale_error == "retry" and not arena.finale_uncertain)
 assert(main.mode == "main_25d" and save.data.run == checkpoint and not save.data.has("finale"))
 assert(DirAccess.remove_absolute(tmp) == OK)
 arena._input(interact())
 await process_frame
 await process_frame
 assert(main.mode == "finale_25d" and not is_instance_valid(main.experiment_25d))
 assert(save.data.finale.phase == "choice" and save.data.run == checkpoint)
 assert(save._read_json(save.SAVE_PATH).finale.phase == "choice")
 assert(save.get_echoes("fixed_room_11").size() == 5)
 print("PASS staged persistent King arena: five Echo, guards, reward, failed save retry and real finale transition")
 main.queue_free()
 await process_frame
 quit()
