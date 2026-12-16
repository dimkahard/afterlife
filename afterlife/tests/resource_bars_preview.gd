extends SceneTree
## Staged visual comparison, two real rendered images, no combat simulation proof.
func _initialize(): call_deferred("run")
func capture(path: String) -> void:
 for i in 7: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(path)
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 root.get_node("Settings").language = "ru"
 save.reset_all()
 save.data.meta.shards = 2000
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.selected_weapon = "abyssal_staff"
 main.confirm_new_game()
 var exp = main.experiment_25d
 var p = exp.game.player
 p.set_physics_process(false)
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 assert(p.max_hp == 100 and p.max_stamina == 100 and p.max_mana == 75)
 await capture("res://resource_bars_start_25d.png")
 main.close_experimental_25d()
 await process_frame
 for i in 4:
  assert(state.buy_upgrade("vigor"))
  assert(state.buy_upgrade("wind"))
  assert(state.buy_upgrade("mind"))
 main.start_main_25d()
 exp = main.experiment_25d
 p = exp.game.player
 p.set_physics_process(false)
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 assert(p.max_hp == 148 and p.max_stamina == 140 and p.max_mana == 123)
 # Partial amounts show that bar filling and capacity are independent.
 p.hp = p.max_hp*0.75
 p.mana = p.max_mana*0.60
 p.stamina = p.max_stamina*0.80
 await capture("res://resource_bars_upgraded_25d.png")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS staged visual comparison of real base and upgraded resource bars")
 quit()
