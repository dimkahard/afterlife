extends SceneTree
## View of the real settings control in Russian.
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.language = "ru"
 settings.loot_rarity_profile = 2
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.show_settings()
 for i in 8: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://loot_rarity_settings_ru.png")
 main.queue_free()
 await process_frame
 print("PASS staged real rarity settings screen")
 quit()
