extends SceneTree
func _initialize(): call_deferred("run")
func run():
 seed(85321)
 var expected := randi()
 seed(85321)
 var blood = load("res://scripts/vfx/blood.gd").new()
 root.add_child(blood)
 assert(blood.drops.size() == 12)
 assert(randi() == expected)
 assert(blood.drops[0].velocity != blood.drops[1].velocity)
 blood.queue_free()
 await process_frame
 print("PASS blood scatter uses isolated visual RNG and does not consume gameplay RNG")
 quit(0)
