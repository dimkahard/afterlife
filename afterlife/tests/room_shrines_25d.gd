extends SceneTree
func _initialize(): call_deferred("run")
func assert_no_physics(n: Node):
 assert(not n is CollisionObject3D and not n is CollisionShape3D and not n is Area3D)
 for c in n.get_children(): assert_no_physics(c)
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var shrine = exp.room_shrines
 var g = game.recorder.geometry_id
 var position: Vector2 = game.player.global_position
 seed(4224)
 var expected := randi()
 seed(4224)
 shrine.sync(game,exp,0.1)
 assert(randi() == expected)
 assert_no_physics(shrine)
 assert(not shrine.hearth_root.visible and not shrine.altar_root.visible)
 assert(game.recorder.geometry_id == g and game.player.global_position == position)
 # Forced room clear is only setup: this test exercises presentation state.
 game.room_cleared = true
 exp._advance_room()
 await process_frame
 shrine.sync(game,exp,0.0)
 assert(shrine.hearth_root.visible and shrine.altar_root.visible)
 assert(not shrine.embers.visible and not shrine.altar_rune.visible)
 game.room_cleared = true
 game.hearth.active = true
 shrine.sync(game,exp,0.1)
 assert(shrine.embers.visible and shrine.altar_rune.visible)
 assert(shrine.hearth_light.get_parent() == shrine.embers and shrine.sparks.size() == 5)
 var first: Vector3 = shrine.sparks[0].position
 shrine.sync(game,exp,0.2)
 assert(first != shrine.sparks[0].position)
 game.hearth.used = true
 game.altar_used = true
 shrine.sync(game,exp,0.1)
 assert(not shrine.embers.visible and not shrine.altar_rune.visible)
 assert(game.recorder.geometry_id == g)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS shrine proxies, active/spent states, animation, no physics or gameplay RNG")
 quit()
