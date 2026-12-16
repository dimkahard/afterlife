extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var expected = save.data.run.pending_rewards.duplicate()
 assert(expected.size() == 3)
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.continue_game()
 await process_frame
 assert(game.room_cleared and game.pending_rewards == expected)
 assert(game.roll_room_rewards() == expected)
 game.choose_room_reward(expected[1])
 assert(state.run_upgrades == [expected[1]])
 save.load_game()
 assert(save.data.run.pending_rewards.is_empty() and save.data.run.upgrades == [expected[1]])
 print("PASS reward reader restored identical options; selection persisted")
 game.queue_free()
 await process_frame
 quit(0)
