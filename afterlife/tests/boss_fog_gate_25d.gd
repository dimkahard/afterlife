extends SceneTree
func _initialize(): call_deferred("run")
func key(name_: String) -> InputEventAction:
 var e := InputEventAction.new()
 e.action = name_
 e.pressed = true
 return e
func assert_no_physics(n: Node):
 assert(not n is CollisionObject3D and not n is CollisionShape3D)
 for c in n.get_children(): assert_no_physics(c)
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 771
 save.save_game()
 var data: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var gate = exp.boss_fog_gate
 assert_no_physics(gate)
 gate.sync(exp,0.1)
 assert(not gate.visible and game.room_id() == "fixed_room_00")
 game.room_cleared = true
 exp._advance_room()
 await process_frame
 for enemy in get_nodes_in_group("enemies"):
  enemy.set_physics_process(false)
 game.player.set_physics_process(false)
 var p = game.player
 p.global_position = exp.BOSS_GATE_POSITION
 gate.sync(exp,0.1)
 assert(gate.visible and gate.curtain.visible and gate.locked_seal.visible and not gate.available)
 exp._input(key("interact"))
 assert(game.room_id() == "fixed_room_01")
 game.room_cleared = true
 seed(7272)
 var expected := randi()
 seed(7272)
 gate.sync(exp,0.1)
 assert(randi() == expected and gate.available and not gate.locked_seal.visible)
 var previous: float = gate.folds[0].position.z
 gate.sync(exp,0.4)
 assert(not is_equal_approx(previous,gate.folds[0].position.z))
 p.global_position = exp.BOSS_GATE_POSITION - Vector2(exp.BOSS_GATE_RADIUS+2,0)
 exp._input(key("interact"))
 exp._advance_room()
 assert(game.room_id() == "fixed_room_01")
 p.global_position = exp.BOSS_GATE_POSITION - Vector2(exp.BOSS_GATE_RADIUS-2,0)
 exp._process(0.01)
 assert(exp.instructions.text.contains(root.get_node("Settings").key_name("interact")))
 # Loot always takes precedence over fog entry.
 game.spawn_loot({"v":1,"base":"seal","rarity":"magic","affix":"vigor"},p.global_position)
 var drop = game.nearest_loot()
 assert(is_instance_valid(drop))
 exp._input(key("interact"))
 assert(game.room_id() == "fixed_room_01" and drop.is_queued_for_deletion())
 var old_geometry: String = game.recorder.geometry_id
 exp._input(key("interact"))
 await process_frame
 assert(game.room_id() == "fixed_room_02" and game.recorder.geometry_id == old_geometry)
 gate.sync(exp,0.1)
 assert(not gate.visible and game.finished_recordings.back().room == "fixed_room_01")
 main.close_experimental_25d()
 await process_frame
 assert(save.data == data and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS actual fog entry, lock, distance, loot priority, recording and save isolation")
 quit()
