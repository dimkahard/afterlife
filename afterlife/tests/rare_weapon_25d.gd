extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 # Establish a real checkpoint with an equipped loot weapon.
 state.loot_bag.append(loot.weapon_reward("executioner"))
 main.show_inventory()
 main.equip_loot(0)
 main.close_inventory()
 main.write_checkpoint()
 assert(save.data.run.equipped_weapon == 0)
 var disk_before := FileAccess.get_file_as_string("user://save.json")
 var save_before: Dictionary = save.data.duplicate(true)
 main.show_menu()
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 assert(save.writes_suspended and exp.game.player.weapon_id == "grave_sabre")
 exp._sync_actors(0.01)
 var player = exp.game.player
 player.set_physics_process(false)
 var hero = exp.proxies[player.get_instance_id()].model
 assert(hero.weapons.grave_sabre.visible and not hero.weapons.blade.visible)
 assert(hero.weapons.grave_sabre.get_parent() == hero.weapon_pivot)
 assert(hero.weapons.grave_sabre.get_node("RareGlow").visible)
 var glow = hero.weapons.grave_sabre.get_node("RareGlow")
 var outer = glow.get_node("GoldenAura")
 assert(outer.material_override.blend_mode == BaseMaterial3D.BLEND_MODE_ADD)
 assert(glow.get_parent() == hero.weapons.grave_sabre)
 var before_transform: Transform3D = outer.global_transform
 hero.sync(player,exp.to_3d(player.global_position),0.30)
 assert(outer.transparency >= 0.1 and outer.transparency <= 0.2)
 hero.sync(player,exp.to_3d(player.global_position+Vector2(64,0)),0.1)
 assert(outer.global_position.distance_to(before_transform.origin) > 0.4)
 # The visible weapon follows the animated hand and the actual combat loadout.
 var enemy = get_nodes_in_group("enemies")[0]
 enemy.set_physics_process(false)
 enemy.global_position = player.global_position + Vector2(40,0)
 player.aim_angle = 0.0
 var hp: float = enemy.hp
 player._try_heavy()
 assert(player.attacking and player.heavy_pending)
 player.attack_timer = 0.00001
 player._update_timers(0.001)
 assert(enemy.hp < hp)
 hero.sync(player,exp.to_3d(player.global_position),0.01)
 assert(hero.weapons.grave_sabre.visible)
 # Unequipped and alternative valid rare weapons use different geometry.
 state.equipped_weapon_index = -1
 player.weapon_id = "broken_blade"
 hero.sync(player,exp.to_3d(player.global_position),0.01)
 assert(hero.weapons.blade.visible and not hero.weapons.grave_sabre.visible)
 state.loot_bag = [{"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"}]
 state.equipped_weapon_index = 0
 player.weapon_id = "hunter_fang"
 hero.sync(player,exp.to_3d(player.global_position),0.01)
 assert(hero.weapons.hunter_fang.visible and hero.weapons.hunter_fang.get_node("RareGlow").visible)
 assert(hero.weapons.hunter_fang.get_node("Blade").mesh != hero.weapons.grave_sabre.get_node("Blade").mesh)
 # Echo uses the recorded weapon model and its spectral material must not
 # mutate the hero's shared opaque material.
 var event = [0.0,"attack",{"weapon":"grave_sabre","aim":0.0,"heavy":true,"resolved":true,"resolved_damage":100.0,"actual_reach":80.0,"windup":0.2,"arc":1.2}]
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":1.0,"s":[[0,500,350,0,"idle"]],"e":[event]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(rec,0,Vector2.ZERO,state.stats)
 exp.game.world.add_child(echo)
 echo.set_physics_process(false)
 echo._fire_event(0,event)
 exp._sync_actors(0.01)
 var ghost = exp.proxies[echo.get_instance_id()].echo_model
 assert(ghost.weapons.grave_sabre.visible)
 var ghost_mat = ghost.weapons.grave_sabre.get_node("Blade").material_override
 var hero_mat = hero.weapons.grave_sabre.get_node("Blade").material_override
 assert(ghost_mat != hero_mat and ghost_mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
 assert(hero_mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED)
 exp._restart()
 await process_frame
 assert(exp.game.player.weapon_id == "grave_sabre")
 exp._sync_actors(0.01)
 assert(exp.proxies[exp.game.player.get_instance_id()].model.weapons.grave_sabre.get_node("RareGlow").visible)
 main.close_experimental_25d()
 await process_frame
 assert(save.data == save_before and not save.writes_suspended)
 assert(FileAccess.get_file_as_string("user://save.json") == disk_before)
 main.queue_free()
 await process_frame
 print("PASS equipped checkpoint weapon, actual 3D hand, emission, real attack, swap, retry and save isolation")
 quit()
