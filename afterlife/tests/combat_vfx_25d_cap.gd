extends SceneTree
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").blood_enabled = true
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var world = exp.game.world
 seed(2026)
 var expected := randi()
 seed(2026)
 for i in 40:
  var blood = load("res://scripts/vfx/blood.gd").new()
  world.add_child(blood)
  blood.age = 1.0
  blood.global_position = Vector2(250+i*10,360)
 assert(randi() == expected)
 var live := get_nodes_in_group("blood_fx").filter(func(n): return not n.is_queued_for_deletion())
 assert(live.size() == 32)
 exp.combat_vfx_3d.rebuild(exp,exp.camera)
 assert(exp.combat_vfx_3d.blood_quads == 32*12)
 assert(exp.combat_vfx_3d.geometry.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() == 32*12*6+3)
 print("PASS 2.5D blood projection respects the existing 32-source cap and isolated RNG")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
