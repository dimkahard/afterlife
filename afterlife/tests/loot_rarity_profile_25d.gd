extends SceneTree
## Four isolated process stages: settings, new-run checkpoint, reload, legacy.
func _initialize(): call_deferred("run")
func run():
 var args := OS.get_cmdline_user_args()
 assert(args.size() == 1)
 var phase: String = args[0]
 var settings = root.get_node("Settings")
 var state = root.get_node("GameState")
 var save = root.get_node("SaveSys")
 var loot = load("res://scripts/loot/loot_data.gd")
 var balance = load("res://scripts/loot/loot_balance.gd")
 if phase == "settings":
  settings.language = "ru"
  settings.loot_rarity_profile = 1
  var screen = load("res://scripts/ui/settings_screen.gd").new()
  root.add_child(screen)
  await process_frame
  assert(screen.get_node("LootRarityOption").text.contains("ОБЫЧНАЯ"))
  screen.get_node("LootRarityOption").pressed.emit()
  assert(settings.loot_rarity_profile == 2 and screen.get_node("LootRarityOption").text.contains("ВЫШЕ"))
  var cf := ConfigFile.new()
  assert(cf.load("user://settings.cfg") == OK and cf.get_value("gameplay","loot_rarity_profile") == 2)
  # Presets change tiers only, not chance of an item; standard preserves legacy.
  var scores := {"common":0,"magic":1,"rare":2,"legendary":3}
  for i in 1000:
   var low: Dictionary = loot.roll(i,0,0,false,false,balance.profile(0))
   var mid: Dictionary = loot.roll(i,0,0,false,false,balance.profile(1))
   var high: Dictionary = loot.roll(i,0,0,false,false,balance.profile(2))
   assert(low.is_empty() == mid.is_empty() and mid.is_empty() == high.is_empty())
   if not low.is_empty(): assert(scores[low.rarity] <= scores[mid.rarity] and scores[mid.rarity] <= scores[high.rarity])
  seed(719)
  var expected := randi()
  seed(719)
  loot.roll(7,0,0,false,true,balance.profile(2))
  assert(randi() == expected)
  screen.queue_free()
  await process_frame
  print("PASS settings UI persists rarity preset; tier ordering, frequency and gameplay RNG")
 elif phase == "write":
  assert(settings.loot_rarity_profile == 2)
  save.reset_all()
  var main = load("res://scenes/main.tscn").instantiate()
  root.add_child(main)
  await process_frame
  main.confirm_new_game()
  await process_frame
  var game = main.experiment_25d.game
  assert(state.run_loot_rarity_profile == 2 and save.data.run.loot_rarity_profile == 2)
  var ticket: int = get_nodes_in_group("enemies")[0].loot_ticket * 4
  var chosen := -1
  for seed_value in 10000:
   var normal: Dictionary = loot.roll(seed_value,0,ticket,false,false,balance.profile(1))
   var generous: Dictionary = loot.roll(seed_value,0,ticket,false,false,balance.profile(2))
   if not normal.is_empty() and normal.rarity != generous.rarity:
    chosen = seed_value
    break
  assert(chosen >= 0)
  state.run_seed = chosen
  game.write_checkpoint()
  settings.loot_rarity_profile = 0
  settings.save_settings()
  assert(state.run_loot_rarity_profile == 2 and save.data.run.loot_rarity_profile == 2)
  main.close_experimental_25d()
  main.queue_free()
  await process_frame
  print("PASS new run locks selected rarity; changed setting applies only to future runs")
 elif phase == "read":
  assert(settings.loot_rarity_profile == 0)
  var main = load("res://scenes/main.tscn").instantiate()
  root.add_child(main)
  await process_frame
  main.continue_from_menu()
  await process_frame
  var game = main.experiment_25d.game
  assert(state.run_loot_rarity_profile == 2 and save.data.run.loot_rarity_profile == 2)
  var enemy = get_nodes_in_group("enemies")[0]
  enemy.set_physics_process(false)
  var expected_item: Dictionary = loot.roll(state.run_seed,0,enemy.loot_ticket*4,false,false,balance.profile(2))
  assert(not expected_item.is_empty())
  enemy.take_damage(enemy.hp+10000,game.player,{})
  var found := false
  for n in game.world.get_children():
   if n.get_script() == load("res://scripts/loot/loot_drop.gd") and n.item == expected_item: found = true
  assert(found)
  # Create an old checkpoint without the key; restart must assume standard.
  save.data.run.erase("loot_rarity_profile")
  assert(save.save_game())
  main.close_experimental_25d()
  main.queue_free()
  await process_frame
  print("PASS fresh process uses saved profile for an actual enemy drop")
 elif phase == "legacy":
  assert(settings.loot_rarity_profile == 0)
  var main = load("res://scenes/main.tscn").instantiate()
  root.add_child(main)
  await process_frame
  main.continue_from_menu()
  await process_frame
  assert(state.run_loot_rarity_profile == 1 and main.experiment_25d.game.room_index == 0)
  assert(save.data.run.loot_rarity_profile == 1)
  main.close_experimental_25d()
  main.queue_free()
  await process_frame
  print("PASS legacy run without profile defaults to original standard loot distribution")
 else: assert(false)
 quit()
