extends SceneTree
## Scripted victory and chest opening, for visual inspection, not a full fight.
func _initialize(): call_deferred("run")
func capture(path: String) -> void:
 for i in 8: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(path)
func run():
 root.get_node("SaveSys").reset_all()
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 game.player.set_physics_process(false)
 game.player.global_position = game.treasure_chest.global_position+Vector2(-40,0)
 # Move random enemy loot aside so the interaction preview is unambiguous.
 for drop in game.world.get_children():
  if drop.get_script() == load("res://scripts/loot/loot_drop.gd"): drop.position = Vector2(1100,100)
 await capture("res://treasure_chest_closed_25d.png")
 assert(game.open_treasure_chest() == "ok")
 await capture("res://treasure_chest_open_25d.png")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS staged chest closed/open visual")
 quit()
