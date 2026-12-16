extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.free()
 game.player.global_position = game.treasure_chest.global_position+Vector2(-40,0)
 exp._sync_treasure_chest(0)
 var visual = exp.treasure_chest_visual
 assert(visual.visual_open == 0.0)
 assert(game.open_treasure_chest() == "ok")
 assert(save.data.run.chest_opened and save.data.run.ground_loot.size() == 1)
 exp._sync_treasure_chest(0.13)
 assert(visual.visual_open > 0 and visual.visual_open < 1 and visual.lid.rotation.x < 0)
 exp._sync_treasure_chest(1)
 assert(is_equal_approx(visual.visual_open,1))
 # A direct room replacement must not inherit the previous chest's pose.
 game.room_index = 3
 game.make_room()
 exp._sync_treasure_chest(0)
 assert(exp.treasure_chest_visual != visual and exp.treasure_chest_visual.visual_open == 0)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS real chest commit drives smooth opening and room replacement resets visual")
 quit()
