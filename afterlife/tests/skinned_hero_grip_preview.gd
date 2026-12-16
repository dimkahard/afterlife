extends SceneTree
## Internal close-up diagnostic, not a gameplay screenshot or approval.
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1280,720)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 var player = game.player
 player.set_physics_process(false)
 player.weapon_id = "grave_sabre"
 player.aim_angle = PI/2
 game.show_inventory()
 var inventory = game.inventory_layer.get_child(0)
 var viewport: SubViewport = inventory.get_node("EquipmentPortrait")
 var world = viewport.get_child(0)
 var old = world.get_node("PortraitHero")
 world.remove_child(old)
 old.queue_free()
 var proxy = load("res://tests/skinned_hero_grip_proxy_study.gd").new()
 world.add_child(proxy)
 proxy.sync(player,Vector3.ZERO,0)
 for i in 3: await process_frame
 var camera: Camera3D = viewport.get_camera_3d()
 var hand: Vector3 = proxy.hand_attachment.global_position
 camera.position = hand + Vector3(0,.03,3)
 camera.size = .38
 camera.look_at(hand,Vector3.UP)
 viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 viewport.get_texture().get_image().save_png("res://skinned_hero_finger_grip_research.png")
 print("PASS internal grip close-up rendered")
 game.close_inventory()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
