extends SceneTree
## Staged study only, never changes production assets or live game selection.
const STUDY = preload("res://assets/models/natural_hero_study.glb")
func _initialize(): call_deferred("run")
func hide_study_armor(h):
 for id in ["Brute", "Hunter"]:
  for suffix in ["Body", "Arm-1", "Arm1"]:
   var piece = h.model.find_child("Portrait"+id+suffix,true,false)
   if piece: piece.visible = false
func run():
 root.size = Vector2i(1280,720)
 root.get_node("Settings").language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(595,360)
 player.aim_angle = 0.0
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 var viewport = screen.get_node("EquipmentPortrait")
 var world = viewport.get_child(0)
 var old = world.get_node("PortraitHero")
 world.remove_child(old); old.queue_free()
 var study = load("res://scripts/experimental/hero_25d.gd").new()
 study.name = "PortraitHero"
 study.model_scene = STUDY
 world.add_child(study)
 study.rotation_degrees.y = -16
 hide_study_armor(study)
 for w in study.weapons: study.weapons[w].visible = w == "blade"
 study.offhand.visible = false
 viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
 for i in 8: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://natural_hero_inventory_study.png")
 viewport.get_texture().get_image().save_png("res://natural_hero_portrait_study.png")
 game.close_inventory()
 exp._sync_actors(0.0)
 var key = player.get_instance_id()
 var previous = exp.proxies[key].model
 exp.remove_child(previous); previous.queue_free()
 var battle = load("res://scripts/experimental/hero_25d.gd").new()
 battle.model_scene = STUDY
 exp.add_child(battle)
 hide_study_armor(battle)
 exp._mark_actor_visuals(battle,true)
 exp.proxies[key] = {"model":battle}
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "hunter"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(675,365)
 enemy.target = player
 exp._process(0.01)
 exp.camera.size = 8.8 # actual close-camera zoom, not a cinematic close-up
 for i in 8: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://natural_hero_combat_study.png")
 exp.camera.size = 4.4 # separate close-up for inspection only
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://natural_hero_combat_detail.png")
 assert(battle.model_scene == STUDY and is_instance_valid(battle.weapon_pivot))
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS staged separate study shown in inventory and 2.5D camera")
 quit()
