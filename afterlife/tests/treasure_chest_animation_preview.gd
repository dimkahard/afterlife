extends SceneTree
## Staged clear, actual renderer and real successful chest commit; frame times
## are stepped explicitly to make a repeatable visual demonstration.
func _initialize(): call_deferred("run")
func capture(i: int) -> void:
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/home/user/.cache/chest-frame-capture/frame_%02d.png" % i)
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
 for enemy in get_nodes_in_group("enemies"):
  enemy.set_physics_process(false)
  enemy.take_damage(enemy.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.free()
 game.player.set_physics_process(false)
 game.player.global_position = game.treasure_chest.global_position+Vector2(-40,0)
 for i in 20: await process_frame
 exp.set_process(false)
 exp._sync_treasure_chest(0.0)
 assert(exp.treasure_chest_visual.visual_open == 0.0)
 for i in 5: await capture(i)
 assert(game.open_treasure_chest() == "ok")
 exp._sync_loot(0.0)
 for i in 20:
  exp._sync_treasure_chest(0.65/20.0)
  await capture(i+5)
 assert(is_equal_approx(exp.treasure_chest_visual.visual_open,1.0))
 for i in range(25,34): await capture(i)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS rendered staged opening frames with real committed chest state")
 quit()
