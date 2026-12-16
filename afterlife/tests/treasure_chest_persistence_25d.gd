extends SceneTree
## Each phase runs in a fresh process using the same isolated XDG_DATA_HOME.
func _initialize(): call_deferred("run")
func press_interact(arena) -> void:
 var ev := InputEventAction.new()
 ev.action = "interact"
 ev.pressed = true
 arena._input(ev)
func count_drops(game) -> int:
 var count := 0
 for node in game.world.get_children():
  if node.get_script() == load("res://scripts/loot/loot_drop.gd") and not node.is_queued_for_deletion(): count += 1
 return count
func run():
 var args := OS.get_cmdline_user_args()
 assert(args.size() == 1)
 var phase: String = args[0]
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 if phase == "write": save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 if phase == "write": main.confirm_new_game()
 else: main.continue_from_menu()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 game.player.set_physics_process(false)
 assert(is_instance_valid(game.treasure_chest) and game.room_index == 0)
 game.player.global_position = game.treasure_chest.global_position + Vector2(-40,0)
 if phase == "write":
  assert(not game.chest_nearby() and game.open_treasure_chest() == "unavailable")
  for e in get_nodes_in_group("enemies"):
   e.set_physics_process(false)
   e.take_damage(e.hp+10000,game.player,{})
  await process_frame
  await process_frame
  assert(game.room_cleared)
  if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
  for n in game.world.get_children():
   if n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.free()
  game.write_checkpoint()
  assert(game.chest_nearby() and count_drops(game) == 0)
  # Force a definite retryable save failure and verify reward rollback.
  var tmp: String = ProjectSettings.globalize_path(save.TMP_PATH)
  if FileAccess.file_exists(save.TMP_PATH): DirAccess.remove_absolute(tmp)
  assert(DirAccess.make_dir_absolute(tmp) == OK)
  var audio = root.get_node("AudioMgr")
  for p in audio.sfx_pool: p.stop()
  assert(game.open_treasure_chest() == "retry")
  assert(not game.chest_opened and count_drops(game) == 0 and not save.writes_suspended)
  assert(not audio.sfx_pool.any(func(p): return p.playing and p.stream == audio._get_sfx("chest_open")))
  assert(DirAccess.remove_absolute(tmp) == OK)
  seed(34251)
  var expected = randi()
  seed(34251)
  press_interact(arena)
  assert(randi() == expected and game.chest_opened and count_drops(game) == 1)
  assert(audio.sfx_pool.any(func(p): return p.playing and p.stream == audio._get_sfx("chest_open")))
  assert(save.data.run.chest_opened and save.data.run.ground_loot.size() == 1)
  # Rapid second press while the reward is emerging must not skip the room.
  assert(game.loot_is_emerging_nearby())
  press_interact(arena)
  assert(game.room_index == 0 and state.loot_bag.is_empty() and count_drops(game) == 1)
  assert(game.open_treasure_chest() == "unavailable")
  print("PASS open via interaction, retryable save rollback, deterministic reward, one recorded ground item")
 elif phase == "read":
  assert(game.room_cleared and game.chest_opened and game.treasure_chest.opened and count_drops(game) == 1)
  assert(game.open_treasure_chest() == "unavailable")
  assert(state.loot_bag.is_empty())
  var drop = game.nearest_loot()
  assert(is_instance_valid(drop))
  var prize: Dictionary = drop.item.duplicate(true)
  # Full inventory must keep loot on the floor.
  for i in 12: state.loot_bag.append(prize.duplicate(true))
  assert(not game.pickup_loot(drop) and count_drops(game) == 1)
  state.loot_bag.clear()
  press_interact(arena)
  assert(state.loot_bag.size() == 1 and state.loot_bag[0] == prize)
  assert(save.data.run.chest_opened and save.data.run.ground_loot.is_empty())
  print("PASS restart retains opened chest and reward; full bag safe; interaction picks up once")
 elif phase == "verify":
  assert(game.chest_opened and count_drops(game) == 0 and state.loot_bag.size() == 1)
  assert(game.open_treasure_chest() == "unavailable")
  print("PASS second restart retains single collected reward, no chest reroll")
 else: assert(false)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
