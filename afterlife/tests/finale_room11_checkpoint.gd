extends SceneTree
## Three processes; room 11 is explicitly staged, independent of the route test.
func _initialize(): call_deferred("run")
func run():
 var args := OS.get_cmdline_user_args()
 assert(args.size() == 1)
 var phase: String = args[0]
 var save = root.get_node("SaveSys")
 if phase == "write":
  save.reset_all()
  for i in 5:
   save.add_echo("fixed_room_11",{"v":1,"room":"fixed_room_11","geometry":"arena_1280x720_v1","t":1.0,"s":[[0,550,360,0,"idle"],[1,550,360,0,"idle"]],"e":[]})
  var main = load("res://scenes/main.tscn").instantiate()
  root.add_child(main)
  await process_frame
  main.confirm_new_game()
  var arena = main.experiment_25d
  arena.set_process(false)
  var game = arena.game
  game.room_index = 11
  game.make_room()
  assert(save.data.run.room_index == 11 and not save.data.run.cleared and save.data.run.presentation == "2.5d")
  main.close_experimental_25d()
  main.queue_free()
  await process_frame
  print("PASS staged room-11 2.5D checkpoint saved before victory")
 elif phase == "clear":
  var main = load("res://scenes/main.tscn").instantiate()
  root.add_child(main)
  await process_frame
  assert(main.mode == "menu" and main._is_25d_checkpoint())
  main.continue_from_menu()
  await process_frame
  var arena = main.experiment_25d
  assert(main.mode == "main_25d" and arena.persistent_run and arena.game.room_index == 11)
  arena.set_process(false)
  var game = arena.game
  game.player.set_physics_process(false)
  assert(get_nodes_in_group("bosses").size() == 1 and get_nodes_in_group("echoes").size() == 5)
  var boss = get_nodes_in_group("bosses")[0]
  boss.set_physics_process(false)
  boss.take_damage(boss.hp+10000,game.player,{})
  await process_frame
  await process_frame
  assert(game.room_cleared and not game.pending_rewards.is_empty())
  game.choose_room_reward(game.pending_rewards[0])
  assert(save.data.run.cleared and save.data.run.pending_rewards.is_empty() and save.data.run.presentation == "2.5d")
  main.close_experimental_25d()
  main.queue_free()
  await process_frame
  print("PASS fresh process resumes room-11 2.5D with five Echo and saves scripted victory")
 elif phase == "finish":
  var main = load("res://scenes/main.tscn").instantiate()
  root.add_child(main)
  await process_frame
  assert(main.mode == "menu" and main._is_25d_checkpoint())
  main.continue_from_menu()
  await process_frame
  var arena = main.experiment_25d
  arena.set_process(false)
  var game = arena.game
  game.player.set_physics_process(false)
  assert(game.room_index == 11 and game.room_cleared and game.pending_rewards.is_empty())
  assert(get_nodes_in_group("bosses").is_empty() and get_nodes_in_group("echoes").size() == 5)
  game.player.global_position = Vector2(300,100)
  var ev := InputEventAction.new()
  ev.action = "interact"
  ev.pressed = true
  arena._input(ev)
  await process_frame
  await process_frame
  assert(main.mode == "finale_25d" and save.data.finale.phase == "choice")
  assert(save.data.run.current_recording.room == "fixed_room_11" and save.get_echoes("fixed_room_11").size() == 5)
  main.queue_free()
  await process_frame
  print("PASS fresh process resumes cleared room-11 2.5D and enters pending finale")
 else: assert(false)
 quit()
