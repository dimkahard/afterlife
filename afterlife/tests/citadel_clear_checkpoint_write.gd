extends SceneTree
## Room and victory are staged: this checks persistence, not balance.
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
 game.room_index = 10
 game.make_room()
 exp._sync_area_visuals()
 game.player.set_physics_process(false)
 for enemy in get_nodes_in_group("enemies"):
  enemy.set_physics_process(false)
  if enemy.kind == "wraith": enemy.age = 1.5
  enemy.take_damage(enemy.hp+10000,game.player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and not game.pending_rewards.is_empty())
 var choice: String = game.pending_rewards[0]
 game.choose_room_reward(choice)
 assert(save.data.run.room_index == 10 and save.data.run.cleared and save.data.run.upgrades.has(choice))
 game.player.hp = 10
 game.player.global_position = game.hearth.global_position
 assert(game.rest_at_hearth() and game.hearth_used and game.player.hp == game.player.max_hp and save.data.run.hearth_used)
 game.player.global_position = game.altar_sprite.global_position
 game.show_curse_altar()
 assert(game.mode == "altar" and paused)
 var escape := InputEventAction.new()
 escape.action = "pause"
 escape.pressed = true
 exp._input(escape)
 assert(game.mode == "game" and not paused and game.altar_used and save.data.run.altar_used)
 game.player.global_position = exp.BOSS_GATE_POSITION
 exp.boss_fog_gate.sync(exp,0.1)
 assert(exp.boss_fog_gate.visible and exp.boss_fog_gate.available and not exp.boss_fog_gate.locked_seal.visible)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS staged Citadel clear, reward, hearth and altar saved; final fog available")
 quit()
