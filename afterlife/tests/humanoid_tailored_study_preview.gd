extends SceneTree
## A posed art/rig study inserted only into this test's real inventory viewport.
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
 root.get_node("GameState").loot_bag = [{"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"}]
 game.equip_loot(0)
 var screen = game.inventory_layer.get_child(0)
 screen.selected = 0
 screen.rebuild()
 var viewport = screen.get_node("EquipmentPortrait")
 var world = viewport.get_child(0)
 var old = world.get_node("PortraitHero")
 world.remove_child(old); old.queue_free()
 var study = load("res://assets/models/humanoid_tailored_study.glb").instantiate()
 study.name = "HumanoidRigStudy"
 world.add_child(study)
 study.rotation_degrees.y = -16
 var skeleton: Skeleton3D = study.find_child("Skeleton3D",true,false)
 var hand: int = skeleton.find_bone("hand.R")
 assert(hand >= 0)
 var grip := BoneAttachment3D.new()
 grip.name = "StudyGrip"
 grip.bone_name = "hand.R"
 skeleton.add_child(grip)
 var mount := Node3D.new()
 grip.add_child(mount)
 var hand_rest: Basis = skeleton.get_bone_global_rest(hand).basis
 mount.basis = hand_rest.inverse()
 # Offset from the wrist joint toward the palm; a preliminary bind, not yet
 # proven for all poses or grips.
 mount.position = hand_rest.inverse() * Vector3(.025,-.045,0)
 mount.rotate_z(-0.25)
 var blade = load("res://scripts/experimental/rare_weapon_25d.gd").build("grave_sabre")
 mount.add_child(blade)
 blade.get_node("RareGlow").visible = false
 viewport.get_camera_3d().size = 2.65
 # A deliberately staged pose to inspect deformation: not a game animation.
 var upper: int = skeleton.find_bone("upper_arm.R")
 var forearm: int = skeleton.find_bone("forearm.R")
 var upper_rest: Quaternion = skeleton.get_bone_pose_rotation(upper)
 var forearm_rest: Quaternion = skeleton.get_bone_pose_rotation(forearm)
 skeleton.set_bone_pose_rotation(upper, upper_rest * Quaternion(Vector3.FORWARD, -.55))
 skeleton.set_bone_pose_rotation(forearm, forearm_rest * Quaternion(Vector3.RIGHT, .45))
 skeleton.force_update_all_bone_transforms()
 viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 viewport.get_texture().get_image().save_png("res://humanoid_tailored_pose_study.png")
 skeleton.set_bone_pose_rotation(upper, upper_rest)
 skeleton.set_bone_pose_rotation(forearm, forearm_rest)
 skeleton.force_update_all_bone_transforms()
 viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
 for i in 6: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://humanoid_tailored_inventory_study.png")
 viewport.get_texture().get_image().save_png("res://humanoid_tailored_detail_study.png")
 assert(study.find_child("Skeleton3D",true,false) is Skeleton3D)
 game.close_inventory()
 # Put an independent static study in the real arena, without replacing or
 # running the production hero proxy; this is a staged still, not combat.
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
 exp._process(0.01)
 exp.proxies[player.get_instance_id()].model.visible = false
 var battle = load("res://assets/models/humanoid_tailored_study.glb").instantiate()
 exp.add_child(battle)
 battle.position = exp.to_3d(player.global_position)
 battle.rotation.y = atan2(cos(player.aim_angle),sin(player.aim_angle))
 exp._mark_actor_visuals(battle,true)
 var sk: Skeleton3D = battle.find_child("Skeleton3D",true,false)
 var h: int = sk.find_bone("hand.R")
 var bgrip := BoneAttachment3D.new()
 bgrip.bone_name = "hand.R"
 sk.add_child(bgrip)
 var bmount := Node3D.new()
 bgrip.add_child(bmount)
 var rest: Basis = sk.get_bone_global_rest(h).basis
 bmount.basis = rest.inverse()
 bmount.position = rest.inverse() * Vector3(.025,-.045,0)
 bmount.rotate_z(-.25)
 var sword = load("res://scripts/experimental/rare_weapon_25d.gd").build("grave_sabre")
 bmount.add_child(sword)
 sword.get_node("RareGlow").visible = false
 exp.camera.size = 8.8
 for i in 6: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://humanoid_tailored_combat_study.png")
 exp.camera.size = 4.4
 for i in 4: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://humanoid_tailored_combat_detail.png")
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS unified rig study in isolated inventory viewport")
 quit()
