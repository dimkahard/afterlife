extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var entries = save.get_echoes("fixed_room_00")
 assert(entries.size() == 1 and entries[0].e[0][1] == "parry")
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict(entries[0])
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
 root.add_child(echo)
 echo.set_physics_process(false)
 echo._physics_process(0.05)
 assert(echo._parry_timer > echo.ParryRules.DURATION-echo.ParryRules.WINDOW)
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 root.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = echo.global_position + Vector2(35,0)
 enemy.target = echo
 enemy._start_windup("melee")
 var hp: float = echo.hp
 enemy._resolve_windup([echo])
 assert(echo.hp == hp and echo._parry_consumed)
 enemy.queue_free()
 echo.queue_free()
 await process_frame
 print("PASS load recorded parry from disk and block a real attack in another process")
 quit()
