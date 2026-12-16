extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 for room in [0,3,6,9]:
  for i in range(20):
   var item: Dictionary = loot.chest_reward(i,room,{"chest_gear_drop":0.0,"normal_thresholds":[0.0,0.0,0.0]})
   assert(loot.valid(item) and item.v == 1 and item.rarity == "common")
   var gear: Dictionary = loot.chest_reward(i,room,{"chest_gear_drop":1.0})
   assert(loot.is_weapon(gear) or loot.is_armor(gear))
   assert(gear == loot.chest_reward(i,room,{"chest_gear_drop":1.0}))
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.take_damage(e.hp+10000,game.player,{})
 await process_frame
 await process_frame
 if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
 game.player.set_physics_process(false)
 game.player.global_position = game.treasure_chest.global_position+Vector2(-40,0)
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.free()
 game.write_checkpoint()
 arena._sync_treasure_chest()
 assert(is_instance_valid(arena.treasure_chest_visual) and arena.treasure_chest_visual.visible)
 var danger = load("res://scripts/enemies/danger_zone.gd").new()
 danger.radius = 45
 game.world.add_child(danger)
 danger.set_physics_process(false)
 danger.global_position = game.treasure_chest.global_position
 arena._sync_treasure_chest()
 assert(not arena.treasure_chest_visual.visible)
 danger.exploded = true
 arena._sync_treasure_chest()
 assert(arena.treasure_chest_visual.visible)
 danger.free()
 # An unavailable main save means the commit outcome cannot safely be known.
 assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(save.SAVE_PATH)) == OK)
 var ev := InputEventAction.new()
 ev.action = "interact"
 ev.pressed = true
 arena._input(ev)
 assert(arena.finale_uncertain and save.writes_suspended and game.process_mode == Node.PROCESS_MODE_DISABLED)
 assert(not game.chest_opened)
 var drops := 0
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd"): drops += 1
 assert(drops == 0)
 arena._input(ev)
 assert(not game.chest_opened and drops == 0)
 # Isolated test cleanup only; production asks the user to restart.
 save.writes_suspended = false
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS chest rarity configuration, no false warning occlusion, uncertain-save input/write freeze")
 quit()
