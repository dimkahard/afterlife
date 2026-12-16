extends SceneTree
## Staged isolated King arena with the candidate ending overlay; no real victory.
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,11)
 await process_frame
 var layer := CanvasLayer.new()
 layer.layer = 100
 root.add_child(layer)
 var screen = load("res://scripts/ui/ending_screen_25d.gd").new()
 layer.add_child(screen)
 await create_timer(.8).timeout
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://ending_choice_25d_preview.png")
 screen._choose("release")
 await create_timer(.25).timeout
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://ending_release_25d_preview.png")
 layer.queue_free()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS staged ending screen preview, not an actual victory")
 quit()
