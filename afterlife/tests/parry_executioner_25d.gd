extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 123
 save.save_game()
 var disk_before := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_boss()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var boss = get_nodes_in_group("bosses")[0]
 boss.set_physics_process(false)
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(500,350)
 boss.global_position = Vector2(545,350)
 player.aim_angle = 0.0
 boss.target = player
 exp._sync_actors(0.01)
 var boss_model = exp.proxies[boss.get_instance_id()].enemy_model
 for phase in [1,2,3]:
  if phase > 1:
   boss.take_damage(170,player,{})
  assert(boss.phase == phase)
  player.state = player.S.IDLE
  player.parry_timer = 0.0
  player.hp = player.max_hp
  player.stamina = player.max_stamina
  player.hit_invuln = 0.0
  player.invuln = 0.0
  boss.stagger = 0.0
  boss.target = player
  boss._start_windup("melee")
  assert(boss.melee_is_parryable())
  exp._draw_telegraphs()
  assert(exp.parry_warning_count == 1)
  boss.timer = 0.00001
  boss_model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
  var pre: float = boss_model.right_arm.rotation.x
  player._try_parry()
  var hp: float = player.hp
  boss._resolve_windup([player])
  boss_model.sync(boss,exp.to_3d(boss.global_position),0.01,exp.camera)
  assert(player.hp == hp and player.parry_consumed and is_equal_approx(boss.stagger,0.22))
  assert(root.get_node("AudioMgr").sfx_pool.any(func(p): return p.stream == root.get_node("AudioMgr")._get_sfx("parry")))
  assert(absf(boss_model.right_arm.rotation.x-pre) < 0.01)
  exp._draw_telegraphs()
  assert(exp.parry_warning_count == 0)
 # Real parry action recorded in the sandbox can be replayed against the boss.
 var recorded := []
 for ev in game.recorder.events:
  if ev[1] == "parry": recorded = ev; break
 assert(not recorded.is_empty())
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_02","geometry":"arena_1280x720_v1","t":2.0,"s":[[0,500,350,0,"idle"]],"e":[recorded]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 echo.global_position = player.global_position
 echo._time = float(recorded[0])
 echo._fire_event(0,recorded)
 boss.target = echo
 boss.stagger = 0.0
 boss._start_windup("melee")
 var ehp: float = echo.hp
 boss._resolve_windup([echo])
 assert(echo.hp == ehp and echo._parry_consumed and is_equal_approx(boss.stagger,0.22))
 # Non-melee patterns never get the marker and cannot be blocked.
 for pattern in ["charge","impact","sentence","counter","shot"]:
  boss.chosen_pattern = pattern
  boss.state = "windup"
  assert(not boss.melee_is_parryable())
  exp._draw_telegraphs()
  assert(exp.parry_warning_count == 0)
 # Wrong facing and timing still take real damage from the melee.
 player.state = player.S.IDLE
 player.hp = player.max_hp
 player.hit_invuln = 0.0
 player.stamina = player.max_stamina
 player.aim_angle = PI
 player._try_parry()
 boss.target = player
 boss._start_windup("melee")
 boss._resolve_windup([player])
 assert(player.hp < player.max_hp and not player.parry_consumed)
 main.close_experimental_25d()
 await process_frame
 assert(FileAccess.get_file_as_string("user://save.json") == disk_before and not save.writes_suspended)
 print("PASS Executioner melee parry in all phases, real Echo replay, telegraph, precise contact pose, direction, exclusions, save isolation")
 main.queue_free()
 await process_frame
 quit()
