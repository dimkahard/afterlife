extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 assert("parry" in settings.REBIND_ACTIONS and "parry" in settings.PAD_REBIND_ACTIONS)
 assert(InputMap.has_action("parry"))
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var player = exp.game.player
 player.set_physics_process(false)
 for enemy in get_nodes_in_group("enemies"):
  enemy.set_physics_process(false)
  enemy.queue_free()
 await process_frame
 player.global_position = Vector2(500,350)
 player.aim_angle = 0.0
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "lost"
 exp.game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(535,350)
 enemy.target = player
 exp._sync_actors(0.01)
 var model = exp.proxies[player.get_instance_id()].model
 var hp: float = player.hp
 var st: float = player.stamina
 player._try_parry()
 assert(player.state == player.S.PARRY and player.stamina == st-player.PARRY_COST)
 model.sync(player,exp.to_3d(player.global_position),0.10)
 assert(model.animation_state == "parry")
 player._try_light()
 player._try_dodge()
 assert(not player.attacking and not player.dodging)
 enemy._start_windup("melee")
 enemy._resolve_windup([player])
 assert(player.hp == hp and player.parry_consumed and enemy.stagger >= 0.45)
 # Only one hit per guard; it is not invulnerability.
 player.take_damage(10.0,enemy,{"parryable":true})
 assert(player.hp < hp and player.state == player.S.HURT)
 player.hp = player.max_hp
 player.hit_invuln = 0.0
 player.state = player.S.IDLE
 player.stamina = player.max_stamina
 player.aim_angle = PI
 player._try_parry()
 enemy._start_windup("melee")
 enemy._resolve_windup([player])
 assert(player.hp < player.max_hp and not player.parry_consumed)
 player.hp = player.max_hp
 player.hit_invuln = 0.0
 player.state = player.S.IDLE
 player.stamina = player.max_stamina
 player.aim_angle = 0.0
 player._try_parry()
 player.parry_timer = player.PARRY_DURATION-player.PARRY_WINDOW-0.001
 enemy._start_windup("melee")
 enemy._resolve_windup([player])
 assert(player.hp < player.max_hp and not player.parry_consumed)
 player.hp = player.max_hp
 player.hit_invuln = 0.0
 player.state = player.S.IDLE
 player.stamina = player.max_stamina
 player._try_parry()
 player.take_damage(10.0,enemy,{}) # no tag means projectiles, zones, most boss and other attacks fail closed
 assert(player.hp < player.max_hp and not player.parry_consumed)
 player.hp = player.max_hp
 player.hit_invuln = 0.0
 player.state = player.S.IDLE
 player.stamina = player.max_stamina
 player._try_parry()
 var boss = load("res://scripts/enemies/fighter.gd").new()
 boss.kind = "hollow_knight"
 boss.boss = true
 exp.game.world.add_child(boss)
 boss.set_physics_process(false)
 boss.global_position = player.global_position + Vector2(40,0)
 boss.target = player
 boss._start_windup("melee")
 boss._resolve_windup([player])
 assert(player.hp < player.max_hp and not player.parry_consumed and boss.stagger == 0.0)
 player.hp = player.max_hp
 player.hit_invuln = 0.0
 player.state = player.S.IDLE
 player.stamina = 0.0
 player._try_parry()
 assert(player.state == player.S.IDLE)
 player.stamina = player.max_stamina
 player._try_parry()
 player._update_timers(player.PARRY_DURATION+0.01)
 assert(player.state == player.S.IDLE and player.parry_timer == 0.0)
 # The normal game's recorder must accept the extra action state.
 main.close_experimental_25d()
 await process_frame
 main.start_game()
 await process_frame
 main.player.set_physics_process(false)
 main.player._try_parry()
 main._physics_process(0.11)
 assert(main.recorder.samples.size() > 0 and main.player.state == main.player.S.PARRY)
 main.player.parry_timer = 0.0
 main.player.state = main.player.S.IDLE
 # Simulate a legacy config using the newly introduced defaults.
 settings.reset_bindings()
 settings.key_bindings = {"attack":KEY_X}
 settings.pad_bindings = {"dodge":{"type":"button","button":JOY_BUTTON_RIGHT_STICK}}
 settings.apply_control_settings()
 assert(settings.key_name("parry") == "—" and settings.pad_name("parry") == "—")
 var legacy_key := InputEventKey.new()
 legacy_key.physical_keycode = KEY_X
 legacy_key.pressed = true
 assert(legacy_key.is_action_pressed("attack") and not legacy_key.is_action_pressed("parry"))
 settings.reset_bindings()
 print("PASS parry: real Lost melee, one hit, direction, timing, unmarked damage, stamina, lock and 2.5D pose")
 main.queue_free()
 await process_frame
 quit()
