extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.selected_weapon = "reaper"
 game.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 var prize = loot.weapon_reward("executioner")
 assert(loot.valid(prize) and loot.is_weapon(prize) and prize.weapon == "grave_sabre")
 assert(loot.weapon_reward("hollow_knight").is_empty())
 assert(not loot.valid({"v":2,"base":"weapon","rarity":"rare","weapon":"not_real"}))
 var icon: Texture2D = load(loot.icon_path(prize))
 assert(icon != null and loot.mods(prize).is_empty())
 game.spawn_enemy("executioner",game.player.global_position+Vector2(25,0),true)
 var boss = get_nodes_in_group("bosses").back()
 boss.set_physics_process(false)
 boss.take_damage(100000,game.player,{})
 var drop = null
 for child in game.world.get_children():
  if child.get_script() == load("res://scripts/loot/loot_drop.gd") and loot.is_weapon(child.item): drop = child
 assert(drop != null and game.pickup_loot(drop))
 var relic = {"v":1,"base":"ring","rarity":"rare","affix":"vigor"}
 state.loot_bag.push_front(relic)
 game.show_inventory()
 assert(game.mode == "inventory")
 game.equip_loot(0)
 assert(state.equipped_loot_index == 0)
 game.player.attacking = true
 game.equip_loot(1)
 assert(state.weapon_id == "reaper" and state.equipped_weapon_index == -1)
 game.player.attacking = false
 game.equip_loot(1)
 assert(state.weapon_id == "grave_sabre" and game.player.weapon_id == "grave_sabre")
 assert(state.equipped_loot_index == 0 and state.equipped_weapon_index == 1)
 assert(is_equal_approx(state.stats.damage,13.0) and state.stats.max_hp > 100.0)
 game.close_inventory()
 var p = game.player
 p.stats.crit = 0.0
 p._try_light()
 p._do_hit()
 var ev: Array = game.recorder.events.back()
 assert(ev[1] == "attack" and ev[2].weapon == "grave_sabre" and ev[2].resolved)
 assert(is_equal_approx(ev[2].actual_reach,74.0) and is_equal_approx(ev[2].arc,0.68))
 var copy = ev.duplicate(true)
 p._end_attack()
 game.show_inventory()
 game.equip_loot(1)
 assert(state.weapon_id == "reaper" and state.equipped_loot_index == 0)
 var recorder = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":5.0,"s":[[0,250,360,0,"idle"],[5,250,360,0,"idle"]],"e":[]})
 var ghost = load("res://scripts/echo/echo_ghost.gd").new()
 ghost.setup(recorder,0,Vector2.ZERO,state.stats)
 game.world.add_child(ghost)
 ghost.set_physics_process(false)
 ghost._fire_event(0,copy)
 assert(ghost._swing_weapon == "grave_sabre" and is_equal_approx(ghost._swing_reach,74.0) and is_equal_approx(ghost._swing_arc,0.68))
 # Index shifts after deleting an unrelated relic, and restores starting weapon on discard.
 game.equip_loot(1)
 game.discard_loot(0)
 assert(state.equipped_weapon_index == 0 and state.equipped_loot_index == -1)
 game.discard_loot(0)
 assert(state.weapon_id == "reaper" and state.equipped_weapon_index == -1)
 game.close_inventory()
 print("PASS boss weapon drop, safe dual-slot equipment, recorded attack, Echo and discard")
 game.queue_free()
 await process_frame
 quit(0)
