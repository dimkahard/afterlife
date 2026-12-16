extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.camera_25d_close = true
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 for foe in get_nodes_in_group("enemies"): foe.set_physics_process(false)
 var p = game.player
 p.global_position = Vector2(950,360)
 Input.action_press("move_right")
 for i in 20: await physics_frame
 Input.action_release("move_right")
 exp._update_camera(2.0)
 assert(exp.camera_focus.x > 1.0)
 var enemy = get_nodes_in_group("enemies")[0]
 enemy.global_position = p.global_position + Vector2(45,0)
 var target_screen: Vector2 = exp.camera.unproject_position(exp.to_3d(enemy.global_position))
 exp.set_process(false)
 p.external_aim_point = exp.screen_to_arena(target_screen)
 p._read_aim()
 var hp: float = enemy.hp
 var event := InputEventAction.new()
 event.action = "attack"
 event.pressed = true
 p._unhandled_input(event)
 for i in 40: await physics_frame
 assert(enemy.hp < hp)
 assert(game.recorder.events.any(func(e): return e[1] == "attack" and e[2].get("resolved",false)))
 print("PASS combat aim and recorded damage after physical movement and 2.5D camera follow")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
