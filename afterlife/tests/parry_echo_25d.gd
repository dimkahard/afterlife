extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(500,350)
 player.aim_angle = 0.0
 player.weapon_id = "reaper"
 # Use the real recorder and the actual player action, not a hand-built event.
 var rec = load("res://scripts/echo/echo_recorder.gd").new()
 rec.start("fixed_room_00","arena_1280x720_v1")
 player.recorder = rec
 player._try_parry()
 assert(rec.events.size() == 1 and rec.events[0][1] == "parry" and rec.events[0][2].weapon == "reaper")
 rec.tick(0.1,player.global_position,0,"idle",Vector2.ZERO)
 rec.tick(1.0,player.global_position,0,"idle",Vector2.ZERO)
 rec.stop()
 var from_json = JSON.parse_string(JSON.stringify(rec.to_dict()))
 var restored = load("res://scripts/echo/echo_recorder.gd").from_dict(from_json)
 assert(restored.events[0][1] == "parry" and is_equal_approx(restored.events[0][2].aim,0.0))
 var echoes := []
 for i in 5:
  var echo = load("res://scripts/echo/echo_ghost.gd").new()
  echo.setup(restored,i,Vector2.ZERO,root.get_node("GameState").stats)
  game.world.add_child(echo)
  echo.set_physics_process(false)
  echo._physics_process(0.05)
  assert(echo._parry_timer > 0.0 and not echo._parry_consumed)
  echoes.append(echo)
 exp._sync_actors(0.01)
 for echo in echoes:
  var model = exp.proxies[echo.get_instance_id()].echo_model
  model.sync_echo(echo,exp.to_3d(echo.global_position),0.01)
  assert(model.animation_state == "parry" and model.weapons.scythe.visible and absf(model.visual_aim) < 0.001)
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "lost"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(535,350)
 for echo in echoes:
  enemy.target = echo
  enemy._start_windup("melee")
  var hp: float = echo.hp
  enemy._resolve_windup([echo])
  assert(echo.hp == hp and echo._parry_consumed and enemy.stagger >= 0.45)
 # On expiration, the 2D animation returns to movement rather than sticking.
 var anim_test = echoes[4]
 anim_test._current_state = "run"
 anim_test._parry_timer = 0.01
 anim_test._physics_process(0.02)
 assert(anim_test._parry_timer == 0.0 and anim_test.anim.animation in ["run","idle"])
 # Reset this independent Echo to exercise dispersal below.
 anim_test._fire_event(0,restored.events[0])
 # Consume only once, no implicit invulnerability.
 var first = echoes[0]
 var first_hp: float = first.hp
 enemy._resolve_windup([first])
 assert(first.hp < first_hp)
 # Later replay time, wrong direction and unmarked damage do not parry.
 var late = echoes[1]
 late._parry_consumed = false
 late._parry_timer = 0.20
 var hp: float = late.hp
 enemy._resolve_windup([late])
 assert(late.hp < hp)
 var wrong = echoes[2]
 wrong._parry_consumed = false
 wrong._parry_angle = PI
 hp = wrong.hp
 enemy._resolve_windup([wrong])
 assert(wrong.hp < hp)
 var other = echoes[3]
 other._parry_consumed = false
 hp = other.hp
 other.take_damage(10.0,enemy,{})
 assert(other.hp < hp)
 # Large frame skip beyond the recording's protection window cannot grant it late.
 var delayed = load("res://scripts/echo/echo_ghost.gd").new()
 delayed.setup(restored,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(delayed)
 delayed.set_physics_process(false)
 delayed._physics_process(0.30)
 assert(delayed._parry_timer < delayed.ParryRules.DURATION-delayed.ParryRules.WINDOW)
 hp = delayed.hp
 enemy._resolve_windup([delayed])
 assert(delayed.hp < hp)
 # Dispersal skips recorded actions and cancels an already active parry.
 var dispersed = echoes[4]
 dispersed.disperse(1.0)
 assert(dispersed._parry_timer == 0.0)
 var suppressed = load("res://scripts/echo/echo_ghost.gd").new()
 suppressed.setup(restored,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(suppressed)
 suppressed.set_physics_process(false)
 suppressed.dispersed = true
 suppressed._dispersed_timer = 1.0
 suppressed._physics_process(0.1)
 assert(suppressed._event_idx == 1 and suppressed._parry_timer == 0.0)
 # Old recordings have no new event and remain playable.
 var old = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":1.0,"s":[[0,500,350,0,"idle"]],"e":[]})
 var old_echo = load("res://scripts/echo/echo_ghost.gd").new()
 old_echo.setup(old,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(old_echo)
 old_echo.set_physics_process(false)
 old_echo._physics_process(0.05)
 assert(old_echo._parry_timer == 0.0 and not old_echo.dead)
 print("PASS player recording and JSON, five independent Echo parries, 2.5D poses, timing, direction, one hit, lag, dispersal, old saves")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit()
