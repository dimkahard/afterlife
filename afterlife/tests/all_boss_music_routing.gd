extends SceneTree
## Dummy audio verifies real scene routing and lengths, not sonic quality.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var before: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string(save.SAVE_PATH)
 var audio = root.get_node("AudioMgr")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var pairs := [[2,"executioner"],[5,"hollow_knight"],[8,"abyssal_beast"],[11,"hollow_king"]]
 for pair in pairs:
  main._open_experimental_room(true,pair[0])
  await process_frame
  var arena = main.experiment_25d
  arena.set_process(false)
  var bosses = get_nodes_in_group("bosses")
  assert(bosses.size() == 1 and bosses[0].kind == pair[1])
  var id: String = "boss_" + pair[1]
  var stream = audio._get_music(id)
  assert(stream is AudioStreamOggVorbis and stream.loop and absf(stream.get_length()-64.0)<.01)
  assert(audio.current_music_id == id)
  main.close_experimental_25d()
  await process_frame
  assert(audio.current_music_id == "menu" and save.data == before)
  assert(FileAccess.get_file_as_string(save.SAVE_PATH) == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS four distinct 64s boss tracks routed by real staged arenas and menu, sandbox save isolated")
 quit()
