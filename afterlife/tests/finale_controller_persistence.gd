extends SceneTree
## Run after finale_persistence.gd prepare, in separate processes.
## Main-menu recovery and controller are production code; victory is forced.
func _initialize(): call_deferred("run")
func run():
 var args := OS.get_cmdline_user_args()
 assert(args.size() == 2)
 var phase: String = args[0]
 var id: String = args[1]
 var save = root.get_node("SaveSys")
 if phase == "choose":
  # The offscreen simulation also instantiates main.tscn: it must not reopen
  # the on-screen finale while the root controller is being recovered.
  var viewport := SubViewport.new()
  root.add_child(viewport)
  var nested = load("res://scenes/main.tscn").instantiate()
  viewport.add_child(nested)
  await process_frame
  assert(nested.mode == "menu" and not is_instance_valid(nested.finale_controller))
  viewport.queue_free()
  await process_frame
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 if phase == "choose":
  assert(main.mode == "finale_25d" and is_instance_valid(main.finale_controller))
  assert(root.get_node("AudioMgr").current_music_id == "ending")
  var controller = main.finale_controller
  var screen = controller.screen
  assert(screen.chosen == "" and save.data.finale.phase == "choice")
  var old: Dictionary = save.data.duplicate(true)
  # Force a real file-open failure; a rejected transition stays selectable.
  var tmp: String = ProjectSettings.globalize_path(save.TMP_PATH)
  if FileAccess.file_exists(save.TMP_PATH): DirAccess.remove_absolute(tmp)
  assert(DirAccess.make_dir_absolute(tmp) == OK)
  var buttons: Array = screen._content.get_children().filter(func(c): return c is Button)
  buttons[0 if id == "throne" else 1].pressed.emit()
  assert(save.data == old and screen.chosen == "" and not controller.uncertain)
  assert(is_instance_valid(screen._content.get_node_or_null("SaveError")))
  assert(DirAccess.remove_absolute(tmp) == OK)
  buttons[0 if id == "throne" else 1].pressed.emit()
  assert(screen.chosen == id and save.data.finale.ending == id and save.data.meta.stats.wins == 1)
  assert(save._read_json(save.SAVE_PATH).finale.ending == id)
  print("PASS main restores choice, rejected file write displays error, retry commits ",id)
 elif phase == "return":
  assert(main.mode == "finale_25d" and main.finale_controller.screen.chosen == id)
  assert(save.data.meta.stats.wins == 1 and save.data.run == null)
  var screen = main.finale_controller.screen
  var buttons: Array = screen._content.get_children().filter(func(c): return c is Button)
  assert(buttons.size() == 1)
  # No return to menu when save is suspended; retry is safe.
  save.writes_suspended = true
  buttons[0].pressed.emit()
  assert(main.mode == "finale_25d" and save.data.finale.ending == id)
  save.writes_suspended = false
  buttons[0].pressed.emit()
  assert(main.mode == "menu" and not save.data.has("finale"))
  assert(root.get_node("AudioMgr").current_music_id == "menu")
  assert(save.data.meta.stats.wins == 1 and save.data.meta.endings == [id])
  print("PASS main restores epilogue, handles failed return save, returns to menu")
 elif phase == "verify":
  assert(main.mode == "menu" and not is_instance_valid(main.finale_controller))
  assert(save.data.run == null and not save.data.has("finale"))
  assert(save.data.meta.stats.wins == 1 and save.data.meta.endings == [id])
  print("PASS restarted menu retains single victory and ending ",id)
 else: assert(false)
 main.queue_free()
 await process_frame
 quit()
