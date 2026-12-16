extends SceneTree
func _initialize(): call_deferred("go")
func go():
 root.size = Vector2i(1280,720)
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var game = exp.game
 game.skip_reward_choice = true # this test focuses on another lifecycle
 for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
  e.set_physics_process(false)
  if e.kind == "wraith": e.age = 1.5
  e.take_damage(e.hp+10000,game.player,{})
 await process_frame
 await process_frame
 exp._advance_room()
 await process_frame
 for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
  e.set_physics_process(false)
  if e.kind == "wraith": e.age = 1.5
  e.take_damage(e.hp+10000,game.player,{})
 await process_frame
 await process_frame
 game.player.global_position = game.hearth.global_position + Vector2(25,38)
 game.player.set_physics_process(false)
 for i in 15: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://catacombs_shrines_25d_preview.png")
 main.close_experimental_25d()
 await process_frame
 quit()
