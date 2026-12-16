extends SceneTree
## Dummy audio checks actual battle/finale routing, not human sound quality.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var audio = root.get_node("AudioMgr")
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
 var boss = get_nodes_in_group("bosses")[0]
 boss.set_physics_process(false)
 var stream = audio._get_music("boss_hollow_king")
 print("KING_STREAM ",stream," length=",stream.get_length()," loop=",stream.loop," current=",audio.current_music_id)
 assert(stream is AudioStreamOggVorbis and stream.loop and absf(stream.get_length()-64.0) < .01)
 assert(audio.current_music_id == "boss_hollow_king")
 boss.take_damage(boss.hp+10000,game.player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and not game.pending_rewards.is_empty())
 game.choose_room_reward(game.pending_rewards[0])
 arena._begin_finale()
 await process_frame
 await process_frame
 assert(main.mode == "finale_25d" and audio.current_music_id == "ending")
 var screen = main.finale_controller.screen
 screen._choose("release")
 screen._return_pressed()
 assert(main.mode == "menu" and audio.current_music_id == "menu")
 main.queue_free()
 await process_frame
 print("PASS actual King 64s music stream, staged finale and menu routing")
 quit()
