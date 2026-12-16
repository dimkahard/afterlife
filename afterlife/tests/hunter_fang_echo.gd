extends SceneTree
class Target:
 extends Node2D
 var dead := false
 var damage := 0.0
 var push := Vector2.ZERO
 var pushes := 0
 var ethereal := false
 func take_damage(amount: float, _source, _info = {}): damage += amount
 func apply_knockback(impulse: Vector2): push = impulse; pushes += 1
 func _is_ethereal() -> bool: return ethereal
func _initialize(): call_deferred("run")
func run():
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 root.get_node("SaveSys").reset_all()
 game.start_game()
 await process_frame
 for foe in get_nodes_in_group("enemies"):
  foe.set_physics_process(false)
  foe.global_position = Vector2(1150,600)
 var target = Target.new()
 game.world.add_child(target)
 target.add_to_group("enemies")
 var p = game.player
 p.set_physics_process(false)
 p.global_position = Vector2(400,360)
 p.aim_angle = 0.0
 p.weapon_id = "hunter_fang"
 p.stats.crit = 0.0
 target.global_position = Vector2(440,360)
 # First and heavy hits do not trigger the finisher.
 p.combo_index = 0
 p.heavy_pending = false
 p._hit_done = false
 p._do_hit()
 assert(target.pushes == 0 and target.damage > 0)
 p.combo_index = 2
 p.heavy_pending = true
 p._hit_done = false
 p._do_hit()
 assert(target.pushes == 0)
 # Create a real recorded third attack, then resolve it against the target.
 p.heavy_pending = false
 p.combo_index = 1
 p.combo_window = 1.0
 p._try_light()
 assert(p.combo_index == 2)
 p._do_hit()
 assert(target.pushes == 1 and target.push.x > 599.0)
 var event: Array = game.recorder.events.back().duplicate(true)
 assert(event[2].weapon == "hunter_fang" and event[2].finisher_push == 600.0 and event[2].resolved)
 p._end_attack()
 # Serialize the event as the save does, then play it from a friendly Echo.
 var serial = JSON.parse_string(JSON.stringify(event))
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":5.0,"s":[[0,400,360,0,"idle"],[5,400,360,0,"idle"]],"e":[]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(echo)
 echo.global_position = p.global_position
 echo.set_physics_process(false)
 target.pushes = 0
 echo._fire_event(0,serial)
 echo._swing_timer = 0.01
 echo._update_swing_hit()
 echo._update_swing_hit()
 assert(target.pushes == 1 and target.push.x > 599.0)
 # Interrupted and ethereal targets cannot receive a phantom push.
 target.pushes = 0
 var interrupted = serial.duplicate(true)
 interrupted[2].resolved = false
 echo._fire_event(1,interrupted)
 echo._swing_timer = 0.01
 echo._update_swing_hit()
 assert(target.pushes == 0)
 target.ethereal = true
 echo._fire_event(2,serial)
 echo._swing_timer = 0.01
 echo._update_swing_hit()
 assert(target.pushes == 0)
 # Old recordings have no push even if they mention the new weapon ID.
 target.ethereal = false
 var old = serial.duplicate(true)
 old[2].erase("finisher_push")
 echo._fire_event(3,old)
 echo._swing_timer = 0.01
 echo._update_swing_hit()
 assert(target.pushes == 0)
 print("PASS finisher-only knockback is recorded, replayed once and blocked for interrupted/ethereal/legacy events")
 game.queue_free()
 await process_frame
 quit(0)
