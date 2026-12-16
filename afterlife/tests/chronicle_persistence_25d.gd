extends SceneTree
## Two processes: first real start plus staged region advance; second reload.
func _initialize(): call_deferred("run")
func pause_event():
 var e := InputEventAction.new()
 e.action = "pause"
 e.pressed = true
 return e
func run():
 var args = OS.get_cmdline_user_args()
 assert(args.size() == 1)
 var save = root.get_node("SaveSys")
 var settings = root.get_node("Settings")
 settings.language = "ru"
 if args[0] == "write":
  save.reset_all()
  save.data.meta.story_flags["unrelated_story_flag"] = true
  assert(save.save_game())
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 if args[0] == "write": main.confirm_new_game()
 else: main.continue_from_menu()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 game.player.set_physics_process(false)
 for enemy in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"): enemy.set_physics_process(false)
 if args[0] == "write":
  assert(game.room_index == 0)
  assert(save.data.meta.story_flags.chronicle_catacombs and not save.data.meta.story_flags.has("chronicle_temple"))
  game.room_index = 3 # staged progression; checkpoint/presentation are real
  game.make_room()
  arena._sync_area_visuals()
  game.player.set_physics_process(false)
  for enemy in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"): enemy.set_physics_process(false)
 else:
  assert(game.room_index == 3 and not game.room_cleared)
 assert(save.data.meta.story_flags.unrelated_story_flag)
 assert(save.data.meta.story_flags.chronicle_catacombs and save.data.meta.story_flags.chronicle_temple)
 assert(not save.data.meta.story_flags.has("chronicle_abyss"))
 var disk = save._read_json(save.SAVE_PATH)
 assert(disk.meta.story_flags.chronicle_temple and disk.run.room_index == 3)
 game.show_pause()
 assert(paused and game.mode == "paused")
 var button: Button = game.pause_ui.get_node("ChronicleButton")
 assert(button.text == "ЛЕТОПИСЬ")
 button.pressed.emit()
 await process_frame
 assert(game.chronicle_is_open() and paused)
 var screen = game.pause_ui.get_node("ChronicleScreen")
 assert(screen.get_node("Entry2").disabled and screen.get_node("Entry3").disabled)
 assert(not screen.get_node("Entry1").disabled)
 screen.get_node("Entry1").pressed.emit()
 assert(screen.get_node("EntryTitle").text.contains("ОБЕТ"))
 assert(screen.get_node("EntryBody").text.contains("колокола"))
 arena._input(pause_event())
 assert(not game.chronicle_is_open() and paused and game.mode == "paused")
 arena._input(pause_event())
 assert(not paused and game.mode == "game")
 settings.language = "en"
 game.show_pause()
 game.show_chronicle()
 await process_frame
 screen = game.pause_ui.get_node("ChronicleScreen")
 screen.get_node("Entry1").pressed.emit()
 assert(screen.get_node("EntryTitle").text.contains("KEEPERS"))
 assert(screen.get_node("EntryBody").text.contains("bells"))
 screen.get_node("CloseButton").pressed.emit()
 assert(not game.chronicle_is_open() and paused)
 game.resume_game()
 assert(not paused)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS chronicle ",args[0],": checkpoint, RU/EN, locked entries and pause-safe navigation")
 quit()
