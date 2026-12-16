extends SceneTree
## Internal asset evaluation. This is not the main character or real combat.
func _initialize(): call_deferred("run")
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
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 var viewport: SubViewport = screen.get_node("EquipmentPortrait")
 var world = viewport.get_child(0)
 var old = world.get_node("PortraitHero")
 world.remove_child(old); old.queue_free()
 var study = load("res://assets/models/cc0_modular_hero_study.glb").instantiate()
 world.add_child(study)
 study.rotation_degrees.y = -16
 var anim: AnimationPlayer = study.find_child("AnimationPlayer",true,false)
 assert(anim != null)
 anim.play("human_male_idle_combat_main_hand_melee")
 anim.seek(.22,true)
 anim.pause()
 var sk: Skeleton3D = study.find_child("Skeleton3D",true,false)
 var socket = sk.find_bone("wep_pos_R")
 assert(socket >= 0)
 var attach := BoneAttachment3D.new()
 attach.bone_name = "wep_pos_R"
 sk.add_child(attach)
 var weapon = load("res://scripts/experimental/rare_weapon_25d.gd").build("grave_sabre")
 attach.add_child(weapon)
 # Model scale is baked into the imported skeleton; weapon uses meter units.
 # Orientation is calibrated for this source's idle pose only.
 weapon.basis = sk.get_bone_global_pose(socket).basis.inverse() * Basis.IDENTITY
 viewport.get_camera_3d().size = 2.3
 viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
 for i in 6: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://cc0_modular_hero_inventory_study.png")
 viewport.get_texture().get_image().save_png("res://cc0_modular_hero_detail_study.png")
 for clip in ["human_male_run", "human_male_cast_main_hand_melee"]:
  anim.play(clip)
  anim.seek(anim.get_animation(clip).length * .5, true)
  anim.pause()
  viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
  for i in 4: await process_frame
  await RenderingServer.frame_post_draw
  viewport.get_texture().get_image().save_png("res://cc0_modular_pose_" + clip + ".png")
 game.close_inventory()
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(595,360)
 player.aim_angle = 0.0
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = "hunter"
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = Vector2(675,365)
 enemy.target = player
 exp._process(.01)
 exp.proxies[player.get_instance_id()].model.visible = false
 var battle = load("res://assets/models/cc0_modular_hero_study.glb").instantiate()
 exp.add_child(battle)
 battle.position = exp.to_3d(player.global_position)
 battle.rotation.y = atan2(cos(player.aim_angle),sin(player.aim_angle))
 exp._mark_actor_visuals(battle,true)
 var battle_anim: AnimationPlayer = battle.find_child("AnimationPlayer",true,false)
 battle_anim.play("human_male_idle_combat_main_hand_melee")
 battle_anim.seek(.22,true)
 battle_anim.pause()
 var battle_sk: Skeleton3D = battle.find_child("Skeleton3D",true,false)
 var battle_socket = battle_sk.find_bone("wep_pos_R")
 var battach := BoneAttachment3D.new()
 battach.bone_name = "wep_pos_R"
 battle_sk.add_child(battach)
 var battle_weapon = load("res://scripts/experimental/rare_weapon_25d.gd").build("grave_sabre")
 battach.add_child(battle_weapon)
 battle_weapon.basis = battle_sk.get_bone_global_pose(battle_socket).basis.inverse() * Basis.IDENTITY
 exp.camera.size = 8.8
 for i in 6: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://cc0_modular_hero_combat_study.png")
 exp.camera.size = 4.4
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://cc0_modular_hero_combat_detail.png")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS static CC0 modular model imported into isolated portrait and arena study")
 quit()
