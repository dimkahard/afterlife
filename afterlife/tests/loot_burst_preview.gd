extends SceneTree
## Scripted encounter and actual drops; the 3D visuals are stepped explicitly
## to make the rendered sequence reproducible. This is not a full playthrough.
func _initialize(): call_deferred("run")
func capture(folder: String, i: int) -> void:
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/home/user/.cache/loot-burst-frames/%s/frame_%02d.png" % [folder,i])
func run():
 var args := OS.get_cmdline_user_args()
 assert(args.size() == 1 and args[0] in ["enemy","chest"])
 var which := args[0]
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 game.skip_reward_choice = true
 for enemy in get_nodes_in_group("enemies"):
  enemy.set_physics_process(false)
  enemy.queue_free()
 await process_frame
 var player = game.player
 player.set_physics_process(false)
 if which == "enemy":
  player.global_position = Vector2(540,360)
  game.spawn_enemy("hunter",Vector2(660,360),false)
  var target = get_nodes_in_group("enemies").back()
  target.set_physics_process(false)
  for seed_value in 10000:
   if not loot.roll(seed_value,0,target.loot_ticket*4,false).is_empty() and not loot.monster_weapon(seed_value,0,target.loot_ticket,"hunter").is_empty() and not loot.monster_armor(seed_value,0,target.loot_ticket,"hunter").is_empty():
    state.run_seed = seed_value
    break
  for i in 8: await process_frame
  exp.set_process(false)
  await capture(which,0)
  target.take_damage(target.hp+10000,player,{})
  for i in range(1,27):
   exp._sync_actors(.04)
   exp._sync_loot(.04)
   await capture(which,i)
 else:
  game.room_cleared = true
  game.write_checkpoint()
  player.global_position = game.treasure_chest.global_position + Vector2(-40,0)
  for i in 18: await process_frame
  exp.set_process(false)
  exp._sync_treasure_chest(0.0)
  await capture(which,0)
  assert(game.open_treasure_chest() == "ok")
  for i in range(1,34):
   exp._sync_treasure_chest(.04)
   exp._sync_loot(.04)
   await capture(which,i)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS staged ",which," actual loot burst rendered")
 quit()
