extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var curves = load("res://scripts/experimental/attack_pose_25d.gd")
 seed(14382)
 var expected := randi()
 seed(14382)
 for weapon in ["blade","scythe","daggers","staff"]:
  for heavy in [false,true]:
   for combo in [0,1]:
    var before: Dictionary = curves.sample(weapon,"windup",1.0,combo,heavy)
    var at_hit: Dictionary = curves.sample(weapon,"active",0.0,combo,heavy)
    var after: Dictionary = curves.sample(weapon,"active",1.0,combo,heavy)
    var recovery: Dictionary = curves.sample(weapon,"recover",0.0,combo,heavy)
    var rest: Dictionary = curves.sample(weapon,"recover",1.0,combo,heavy)
    for key in before:
     assert(is_equal_approx(before[key],at_hit[key]))
     assert(is_equal_approx(after[key],recovery[key]))
    assert(is_equal_approx(rest.right,-0.22) and is_equal_approx(rest.left,0.0))
 assert(randi() == expected)
 var dagger_a: Dictionary = curves.sample("daggers","windup",0.48,0,false)
 var dagger_b: Dictionary = curves.sample("daggers","windup",0.48,1,false)
 assert(dagger_a.right < -1 and dagger_b.left < -1 and dagger_a.left > 0 and dagger_b.right > 0)
 var heavy_pose: Dictionary = curves.sample("blade","windup",0.48,0,true)
 var light_pose: Dictionary = curves.sample("blade","windup",0.48,0,false)
 assert(heavy_pose.right < light_pose.right)
 var scythe: Dictionary = curves.sample("scythe","windup",0.48,0,false)
 var staff: Dictionary = curves.sample("staff","windup",0.48,0,false)
 assert(scythe.right < staff.right and absf(scythe.twist) > absf(staff.twist))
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
 player.weapon_id = "broken_blade"
 player.stats.crit = 0.0
 player.aim_angle = 0.0
 player.global_position = Vector2(500,350)
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "brute"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(545,350)
 enemy.target = player
 exp._sync_actors(0.01)
 var hero = exp.proxies[player.get_instance_id()].model
 var initial: float = enemy.hp
 player._try_light()
 player.attack_timer = 0.0001
 hero.sync(player,exp.to_3d(player.global_position),0.01)
 var prev_angle: float = hero.right_arm.rotation.x
 assert(enemy.hp == initial and hero.animation_state == "attack_windup")
 player._update_timers(0.001)
 hero.sync(player,exp.to_3d(player.global_position),0.01)
 assert(enemy.hp < initial and player.attack_phase == "active" and hero.animation_state == "attack_active")
 assert(absf(hero.right_arm.rotation.x-prev_angle) < 0.05)
 var event: Array = []
 for ev in game.recorder.events:
  if ev[1] == "attack": event = ev
 assert(not event.is_empty() and event[2].resolved)
 var recording = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":2.0,"s":[[0,500,350,0,"idle"]],"e":[event]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(recording,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 echo.global_position = player.global_position
 exp._sync_actors(0.01)
 var echo_model = exp.proxies[echo.get_instance_id()].echo_model
 echo._fire_event(0,event)
 echo._swing_timer = 0.0501
 echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0.01)
 var echo_before: float = echo_model.right_arm.rotation.x
 echo._swing_timer = 0.05
 echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0.01)
 assert(echo_model.animation_state == "attack_active" and absf(echo_model.right_arm.rotation.x-echo_before) < 0.05)
 var hp_before_echo: float = enemy.hp
 echo._update_swing_hit()
 assert(enemy.hp < hp_before_echo)
 echo._swing_timer = 0.0
 echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0.01)
 var follow_angle: float = echo_model.right_arm.rotation.x
 echo._swing_active = false
 echo._current_state = "idle"
 echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0.01)
 assert(echo_model.animation_state == "attack_recover" and absf(echo_model.right_arm.rotation.x-follow_angle) < 0.05)
 echo_model.sync_echo(echo,exp.to_3d(echo.global_position),0.12)
 assert(echo_model.animation_state == "idle" and absf(echo_model.right_arm.rotation.x+0.22) < 0.01)
 print("PASS continuous weapon-specific attacks, heavy/alternating daggers, true player hit and Echo replay")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
