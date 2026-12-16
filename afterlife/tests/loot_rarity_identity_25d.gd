extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 var loot = load("res://scripts/loot/loot_data.gd")
 root.get_node("SaveSys").reset_all()
 settings.language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 game.player.set_physics_process(false)
 for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
 var tiers := ["common","magic","rare","legendary"]
 var ru := ["ОБЫЧНЫЙ","МАГИЧЕСКИЙ","РЕДКИЙ","ЛЕГЕНДАРНЫЙ"]
 var en := ["COMMON","MAGIC","RARE","LEGENDARY"]
 var drops := []
 for i in 4:
  var item := {"v":1,"base":"ring","rarity":tiers[i],"affix":"vigor"}
  drops.append(game.spawn_loot(item,Vector2(600+i*24,360),Vector2.ZERO,true))
 seed(6190)
 var expected = randi()
 seed(6190)
 exp._sync_loot(0)
 assert(randi() == expected)
 var lanes := []
 for i in 4:
  var visual = exp.loot_proxies[drops[i].get_instance_id()]
  assert(visual.halo.visible and visual.rarity_label.visible)
  assert(visual.halo.texture.resource_path.ends_with("loot_halo_%s.png" % tiers[i]))
  assert(visual.halo.modulate == loot.color(drops[i].item))
  assert(visual.rarity_label.modulate == loot.color(drops[i].item))
  assert(visual.rarity_label.text == ru[i] and loot.rarity_name(drops[i].item,true) == ru[i])
  assert(visual.label_lane not in lanes)
  lanes.append(visual.label_lane)
 settings.language = "en"
 exp._sync_loot(0)
 for i in 4:
  var visual = exp.loot_proxies[drops[i].get_instance_id()]
  assert(visual.rarity_label.text == en[i] and loot.rarity_name(drops[i].item,false) == en[i])
 game.player.global_position = drops[2].global_position
 exp._process(0.0)
 assert(exp.instructions.text.contains("RARE") and exp.instructions.text.contains("Ring"))
 assert(exp.instructions.get_theme_color("font_color") == loot.color(drops[2].item))
 game.player.global_position = Vector2(200,100)
 exp._process(0.0)
 assert(exp.instructions.get_theme_color("font_color") == Color("e6d6bc"))
 # Flying items show their colour and shape immediately; text follows the burst.
 var flying = game.spawn_loot({"v":1,"base":"seal","rarity":"legendary","affix":"might"},Vector2(300,300),Vector2(30,20))
 exp._sync_loot(0.0)
 var visual = exp.loot_proxies[flying.get_instance_id()]
 assert(visual.halo.visible and not visual.rarity_label.visible)
 exp._sync_loot(.6)
 assert(visual.rarity_label.visible and visual.rarity_label.text == "LEGENDARY")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS four rarity colours and shapes, RU/EN labels, clustered stacking, contextual pickup and flight")
 quit()
