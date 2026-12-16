extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 999
 save.save_game()
 var snapshot: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_boss()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 game.skip_reward_choice = true # this test focuses on another lifecycle
 var boss = get_nodes_in_group("bosses")[0]
 boss.set_physics_process(false)
 boss.take_damage(100000,game.player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and game.pending_rewards.is_empty())
 var ground: Array = game.serialize_ground_loot()
 assert(ground.size() >= 2 and ground.size() <= 3)
 exp._sync_loot(0.01)
 assert(exp.loot_proxies.size() == ground.size())
 var saw_sabre := false
 for id in exp.loot_proxies:
  var visual = exp.loot_proxies[id]
  if visual.source.item.get("weapon","") == "grave_sabre":
   saw_sabre = true
   var col: Color = load("res://scripts/loot/loot_data.gd").color(visual.source.item)
   var actual: Color = visual.beam.material_override.albedo_color
   assert(is_equal_approx(col.r,actual.r) and is_equal_approx(col.g,actual.g) and is_equal_approx(col.b,actual.b))
 assert(saw_sabre)
 main.close_experimental_25d()
 await process_frame
 assert(save.data == snapshot and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS forced 2.5D boss death scatters real 3D pickups and preserves save")
 quit()
