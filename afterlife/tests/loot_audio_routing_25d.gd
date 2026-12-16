extends SceneTree
## Dummy driver verifies routing/conditions, not human-perceived sound quality.
func _initialize(): call_deferred("run")
func stop_sfx(audio) -> void:
 for p in audio.sfx_pool: p.stop()
func count_stream(audio, name_: String) -> int:
 var result := 0
 var stream = audio._get_sfx(name_)
 for p in audio.sfx_pool:
  if p.playing and p.stream == stream: result += 1
 return result
func run():
 var audio = root.get_node("AudioMgr")
 for name_ in ["chest_open","loot_common","loot_magic","loot_rare","loot_legendary"]:
  assert(name_ in audio.SFX_NAMES and audio.has_sfx(name_))
  var stream = audio._get_sfx(name_)
  assert(stream is AudioStreamOggVorbis and not stream.loop and stream.get_length() > .3)
 stop_sfx(audio)
 audio._last_loot_cue_usec = -1000000
 var item := {"v":1,"base":"ring","rarity":"common","affix":"vigor"}
 var rare := {"v":1,"base":"ring","rarity":"rare","affix":"vigor"}
 var legendary := {"v":1,"base":"ring","rarity":"legendary","affix":"vigor"}
 seed(81023)
 var expected := randi()
 seed(81023)
 audio.loot_drop_cue([])
 audio.loot_drop_cue([item,rare])
 assert(randi() == expected and count_stream(audio,"loot_rare") == 1 and count_stream(audio,"loot_common") == 0)
 audio.loot_drop_cue([item])
 assert(count_stream(audio,"loot_common") == 0) # limited within 150 ms
 audio.loot_drop_cue([legendary])
 assert(count_stream(audio,"loot_legendary") == 1) # rarity escalation allowed
 for p in audio.sfx_pool:
  if p.playing: assert(p.bus == "SFX" and p.pitch_scale == 1.0)
 stop_sfx(audio)
 audio._last_loot_cue_usec = -1000000
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 game.skip_reward_choice = true
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 game.spawn_enemy("lost",Vector2(640,360),false)
 var enemy = get_nodes_in_group("enemies").back()
 enemy.set_physics_process(false)
 var chosen := -1
 for i in 10000:
  var drop: Dictionary = loot.roll(i,0,enemy.loot_ticket*4,false)
  if not drop.is_empty() and drop.rarity == "common":
   chosen = i
   break
 assert(chosen >= 0)
 state.run_seed = chosen
 enemy.take_damage(enemy.hp+10000,game.player,{})
 assert(count_stream(audio,"loot_common") == 1)
 await process_frame
 await process_frame
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.free()
 assert(game.room_cleared)
 game.player.global_position = game.treasure_chest.global_position+Vector2(-40,0)
 stop_sfx(audio)
 assert(game.open_treasure_chest() == "ok" and count_stream(audio,"chest_open") == 1)
 assert(game.open_treasure_chest() == "unavailable" and count_stream(audio,"chest_open") == 1)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS real enemy drop and chest cues, rarity priority, limiter, SFX bus and RNG isolation")
 quit()
