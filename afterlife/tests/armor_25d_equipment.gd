extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 var sword = {"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"}
 var plate = {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"}
 state.loot_bag = [sword,plate]
 main.show_inventory()
 main.equip_loot(0)
 main.equip_loot(1)
 main.close_inventory()
 main.write_checkpoint()
 assert(save.data.run.equipped_weapon == 0 and save.data.run.equipped_armor == 1)
 var original: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 main.show_menu()
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var player = game.player
 player.set_physics_process(false)
 assert(player.weapon_id == "grave_sabre" and player.visual_armor_id == "brute_plate")
 assert(is_equal_approx(state.stats.defense,3.0) and is_equal_approx(state.stats.speed_mult,0.9))
 assert(game.recorder.events.any(func(e): return e[1] == "armor" and e[2].id == "brute_plate"))
 exp._sync_actors(0.01)
 var hero = exp.proxies[player.get_instance_id()].model
 assert(hero.displayed_armor == "brute_plate")
 for part in hero.armor_parts.brute_plate: assert(part.visible)
 for part in hero.armor_parts.hunter_mantle: assert(not part.visible)
 assert(hero.armor_parts.brute_plate[0].get_parent() == hero.body)
 assert(hero.armor_parts.brute_plate[1].get_parent() == hero.left_arm)
 var health: float = player.hp
 player.invuln = 0.0
 player.hit_invuln = 0.0
 player.take_damage(20.0,null,{})
 assert(is_equal_approx(health-player.hp,17.0))
 player.state = player.S.IDLE
 var mantle = {"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"}
 state.loot_bag.append(mantle)
 game.show_inventory()
 game.equip_loot(2)
 game.close_inventory()
 assert(player.visual_armor_id == "hunter_mantle")
 assert(is_equal_approx(state.stats.defense,0.0) and is_equal_approx(state.stats.speed_mult,1.08))
 exp._sync_actors(0.1)
 assert(hero.displayed_armor == "hunter_mantle")
 for part in hero.armor_parts.hunter_mantle: assert(part.visible)
 for part in hero.armor_parts.brute_plate: assert(not part.visible)
 assert(game.recorder.events.back()[1] == "armor" and game.recorder.events.back()[2].id == "hunter_mantle")
 # A prior Echo chooses its recorded armor rather than the player's current item.
 var event = [0.0,"armor",{"id":"brute_plate"}]
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":1.0,"s":[[0,500,350,0,"idle"]],"e":[event]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(rec,0,Vector2.ZERO,state.stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 echo._fire_event(0,event)
 exp._sync_actors(0.01)
 var ghost = exp.proxies[echo.get_instance_id()].echo_model
 assert(ghost.displayed_armor == "brute_plate" and hero.displayed_armor == "hunter_mantle")
 var ghost_piece = ghost.armor_parts.brute_plate[0].get_node("Forged breastplate")
 var hero_piece = hero.armor_parts.brute_plate[0].get_node("Forged breastplate")
 assert(ghost_piece.mesh == hero_piece.mesh and ghost_piece.material_override != hero_piece.material_override)
 assert(ghost_piece.material_override.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
 echo._fire_event(1,[0.1,"armor",{"id":""}])
 exp._sync_actors(0.01)
 assert(ghost.displayed_armor == "" and hero.displayed_armor == "hunter_mantle")
 exp._restart()
 await process_frame
 assert(exp.game.player.visual_armor_id == "brute_plate" and state.weapon_id == "grave_sabre")
 main.close_experimental_25d()
 await process_frame
 assert(save.data == original and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS 2.5D armor checkpoint copy, independent stats, visual swap, Echo timeline, retry and save isolation")
 quit()
