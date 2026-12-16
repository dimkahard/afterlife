extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var player = load("res://scripts/player/player.gd").new()
 root.add_child(player)
 player.set_physics_process(false)
 player.aim_angle = 0.0
 var rec = load("res://scripts/echo/echo_recorder.gd").new()
 rec.start("fixed_room_00","arena_1280x720_v1")
 player.recorder = rec
 player._try_parry()
 rec.tick(0.1,Vector2(500,350),0.0,"idle",Vector2.ZERO)
 rec.tick(1.0,Vector2(500,350),0.0,"idle",Vector2.ZERO)
 rec.stop()
 assert(rec.events.size() == 1 and rec.events[0][1] == "parry")
 save.add_echo("fixed_room_00",rec.to_dict())
 assert(FileAccess.file_exists("user://save.json"))
 player.queue_free()
 await process_frame
 print("PASS save recorded player parry to disk")
 quit()
