extends SceneTree
## Staged four-tier display; actual drops and renderer, not a gameplay result.
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.language = "ru"
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 for e in get_nodes_in_group("enemies"): e.queue_free()
 game.player.set_physics_process(false)
 game.player.global_position = Vector2(270,430)
 var rarities := ["common","magic","rare","legendary"]
 for i in 4:
  var item := {"v":1,"base":"amulet","rarity":rarities[i],"affix":"vigor"}
  game.spawn_loot(item,Vector2(400+i*150,330),Vector2.ZERO,true)
 for i in 15: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://loot_rarity_tiers_25d.png")
 settings.language = "en"
 for i in 5: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://loot_rarity_tiers_en_25d.png")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS staged four actual rarity tiers in RU and EN")
 quit()
