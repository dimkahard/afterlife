extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 assert(save.data.run.room_index == 10 and save.data.run.cleared)
 var upgrades: Array = save.data.run.upgrades.duplicate()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.continue_from_menu()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 assert(exp.persistent_run and exp.resume_checkpoint and game.room_index == 10 and game.room_cleared)
 assert(exp.citadel_architecture.visible and exp.citadel_interior.visible and exp.visual_area == 3)
 assert(root.get_node("GameState").run_upgrades == upgrades)
 assert(game.hearth_used and game.altar_used and game.hearth.used and is_instance_valid(game.altar_sprite))
 var ev := InputEventAction.new()
 ev.action = "interact"
 ev.pressed = true
 game.player.global_position = exp.BOSS_GATE_POSITION
 exp.boss_fog_gate.sync(exp,0.1)
 assert(exp.boss_fog_gate.visible and exp.boss_fog_gate.available and not exp.boss_fog_gate.locked_seal.visible)
 exp._input(ev)
 assert(game.room_index == 11 and save.data.run.room_index == 11 and not game.room_cleared)
 assert(get_nodes_in_group("bosses")[0].kind == "hollow_king")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS Citadel cleared checkpoint resumes and fog enters King arena in fresh process")
 quit()
