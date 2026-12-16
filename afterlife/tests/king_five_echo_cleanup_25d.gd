extends SceneTree
## Isolated staged fight. Real damage/cleanup but forced phase changes/victory.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 for i in 5:
  var rec := {"v":1,"room":"fixed_room_11","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,550,360,0,"idle"],[10,550,360,0,"idle"]],"e":[[0.1,"attack",{"weapon":"broken_blade","aim":0.0,"windup":0.1,"resolved":true,"resolved_damage":20.0}]]}
  save.add_echo("fixed_room_11",rec)
 var before: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,11)
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var player = game.player
 player.set_physics_process(false)
 var king = get_nodes_in_group("bosses")[0]
 king.set_physics_process(false)
 king.global_position = Vector2(595,360)
 var ghosts = get_nodes_in_group("echoes")
 assert(ghosts.size() == 5 and root.get_node("GameState").active_echo_count == 5)
 var ids := {}
 for ghost in ghosts:
  assert(not ids.has(ghost.get_instance_id()))
  ids[ghost.get_instance_id()] = true
  ghost.set_physics_process(false)
  ghost.global_position = Vector2(550,360)
  var event: Array = ghost.recording.events[0]
  var before_hp: float = king.hp
  ghost._fire_event(0,event)
  ghost._swing_timer = .05
  ghost._update_swing_hit()
  assert(king.hp < before_hp)
  # Repeating an already resolved event cannot damage twice.
  before_hp = king.hp
  ghost._update_swing_hit()
  assert(is_equal_approx(king.hp,before_hp))
 # Bring the real boss to final phase without claiming an honest victory.
 king.take_damage(king.hp-king.max_hp*.16,player,{})
 assert(king.phase == 4 and king.summons == 2)
 var guards = get_nodes_in_group("enemies")
 assert(guards.size() == 2)
 for g in guards: g.set_physics_process(false)
 var mirrors = get_nodes_in_group("hostile_echoes")
 assert(mirrors.size() == 1 and mirrors[0].recording == ghosts[0].recording)
 var mirror = mirrors[0]
 mirror.set_physics_process(false)
 player.global_position = Vector2(345,360)
 king.target = player
 king._start_windup("volley")
 king._resolve_windup([player])
 var hostile_bolts := []
 for node in game.world.get_children():
  if node.get_script() == load("res://scripts/player/soul_bolt.gd") and not node.from_player: hostile_bolts.append(node)
 assert(not hostile_bolts.is_empty())
 king._start_windup("requiem")
 var zones := []
 for node in game.world.get_children():
  if node.get_script() == load("res://scripts/enemies/danger_zone.gd"):
   node.set_physics_process(false)
   zones.append(node)
 assert(zones.size() == 5)
 king.take_damage(king.hp+100,player,{})
 assert(king.dead and mirror.dead and get_nodes_in_group("hostile_echoes").is_empty())
 for bolt in hostile_bolts: assert(bolt.is_queued_for_deletion())
 var hp: float = player.hp
 for zone in zones:
  zone._physics_process(zone.delay+1.0)
  assert(zone.is_queued_for_deletion())
 assert(player.hp == hp)
 await process_frame
 await process_frame
 assert(not game.room_cleared and game.pending_rewards.is_empty()) # living guards still matter
 for guard in guards: guard.take_damage(guard.hp+100,player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and not game.pending_rewards.is_empty())
 var selected: String = game.pending_rewards[0]
 game.choose_room_reward(selected)
 assert(game.pending_rewards.is_empty() and root.get_node("GameState").run_upgrades.has(selected))
 main.close_experimental_25d()
 await create_timer(.8).timeout
 assert(save.data == before and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS five independent Echo hits, King phase-4 mirror/guards, death cleanup and guarded reward; isolated forced fight")
 quit()
