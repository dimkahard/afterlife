extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var ghost = load("res://scripts/echo/echo_ghost.gd").new()
 root.add_child(ghost)
 ghost.hp = 35
 ghost.max_hp = 60
 ghost._time = 3.5
 ghost.dispersed = true
 ghost.refresh_stats({"echo_hp":40,"echo_dmg":0.25,"echo_speed":1.15})
 assert(ghost.max_hp == 100 and ghost.hp == 75)
 assert(is_equal_approx(ghost.dmg_mult,1.25) and is_equal_approx(ghost.replay_speed,1.15))
 assert(ghost._time == 3.5 and ghost.dispersed)
 ghost.queue_free()
 await process_frame
 print("PASS active echo stats refresh without reset of playback or dispersal")
 quit(0)
