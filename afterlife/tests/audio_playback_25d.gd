extends SceneTree
## Dummy audio verifies routing, stream metadata, fades and events, not sound quality.
func _initialize(): call_deferred("run")
func run():
 var audio = root.get_node("AudioMgr")
 var settings = root.get_node("Settings")
 var original_music: float = settings.music_volume
 var original_sfx: float = settings.sfx_volume
 var music_index := AudioServer.get_bus_index("Music")
 var sfx_index := AudioServer.get_bus_index("SFX")
 assert(music_index >= 0 and sfx_index >= 0)
 settings.music_volume = 0.0
 settings.sfx_volume = 0.0
 settings.apply_audio()
 assert(AudioServer.is_bus_mute(music_index) and AudioServer.is_bus_mute(sfx_index))
 settings.music_volume = 0.45
 settings.sfx_volume = 0.35
 settings.apply_audio()
 assert(not AudioServer.is_bus_mute(music_index) and not AudioServer.is_bus_mute(sfx_index))
 assert(absf(db_to_linear(AudioServer.get_bus_volume_db(music_index))-0.45)<0.001)
 assert(absf(db_to_linear(AudioServer.get_bus_volume_db(sfx_index))-0.35)<0.001)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var menu = audio._get_music("menu")
 assert(menu is AudioStreamOggVorbis and menu.loop and absf(menu.get_length()-60.0)<0.01)
 assert(audio.current_music_id == "menu")
 for name in ["menu","catacombs","temple","abyss","citadel","boss_executioner","boss_hollow_knight","boss_abyssal_beast","boss_hollow_king","ending"]:
  var stream = audio._get_music(name)
  assert(stream is AudioStreamOggVorbis and stream.loop and stream.get_length() > 1.0)
 for name in ["swing","swing_heavy","hit","crit","hit_taken","dodge","death","enemy_die","boss_roar","pickup","ui_move","ui_accept","ui_back","ability","dash","echo_spawn","echo_hit","altar","telegraph","perfect","parry","scatter","dismember"]:
  assert(audio.has_sfx(name) and audio._get_sfx(name) is AudioStreamOggVorbis)
 audio.sfx("swing",0.0)
 assert(audio.sfx_pool.any(func(p): return p.playing and p.bus == "SFX"))
 # More transitions than players, before fades finish: old stop callbacks may not
 # stop a player that has since been reused by the latest track.
 for name in ["catacombs","temple","abyss","citadel","boss_executioner","menu","boss_hollow_knight"]:
  audio.play_music(name,0.2)
 audio.play_music("missing_unsupported_track",0.1)
 assert(audio.current_music_id == "boss_hollow_knight")
 await create_timer(0.45).timeout
 var playing := 0
 for p in audio.music_players:
  if p.playing:
   playing += 1
   assert(p.stream == audio._get_music("boss_hollow_knight") and p.bus == "Music" and absf(p.volume_db) < 0.2)
 assert(playing == 1)
 audio.stop_music(0.05)
 await create_timer(0.15).timeout
 assert(audio.current_music_id == "" and not audio.music_players.any(func(p): return p.playing))
 settings.music_volume = original_music
 settings.sfx_volume = original_sfx
 settings.apply_audio()
 main.queue_free()
 await process_frame
 print("PASS audio stream import, main-menu track, mute/levels, sfx and rapid crossfade reuse")
 quit()
