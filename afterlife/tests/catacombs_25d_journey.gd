extends SceneTree
func _initialize(): call_deferred("run")
func key(name_: String) -> InputEventAction:
 var e := InputEventAction.new()
 e.action = name_
 e.pressed = true
 return e
func eliminate(game) -> void:
 for enemy in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
  if game.world.is_ancestor_of(enemy) and not enemy.dead:
   enemy.set_physics_process(false)
   if enemy.kind == "wraith": enemy.age = 1.5
   enemy.take_damage(enemy.hp+10000,game.player,{})
func disable_enemies() -> void:
 for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"): e.set_physics_process(false)
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 save.data.meta.shards = 942
 save.save_game()
 var saved: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 state.souls = 193
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 game.skip_reward_choice = true # this test focuses on another lifecycle
 disable_enemies()
 assert(game.room_id() == "fixed_room_00" and game.recorder.geometry_id == "arena_1280x720_v1")
 var p = game.player
 p.set_physics_process(false)
 state.loot_bag = [{"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"},{"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"}]
 game.show_inventory()
 game.equip_loot(0)
 game.equip_loot(1)
 game.close_inventory()
 var seed_before: int = state.run_seed
 game.recorder.tick(0.1,p.global_position,p.aim_angle,"idle",Vector2.ZERO)
 eliminate(game)
 await process_frame
 await process_frame
 assert(game.room_cleared and game.pending_rewards.is_empty())
 p.global_position = Vector2(120,150) # avoid real loot when interacting
 exp._sync_actors(0.01)
 var old_id = p.get_instance_id()
 assert(exp.proxies.has(old_id))
 var prev_player = p
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 p = game.player
 p.set_physics_process(false)
 exp._sync_actors(0.01)
 assert(not exp.proxies.has(old_id))
 assert(p != prev_player and game.room_id() == "fixed_room_01" and game.recorder.geometry_id == "arena_1280x720_v1")
 assert(state.run_seed == seed_before and state.loot_bag.size() == 2)
 assert(p.weapon_id == "hunter_fang" and p.visual_armor_id == "brute_plate")
 assert(game.finished_recordings.size() == 1 and game.finished_recordings[0].room == "fixed_room_00")
 assert(p.external_aim_enabled and not game.room_cleared)
 exp.room_shrines.sync(game,exp,0.01)
 assert(exp.room_shrines.hearth_root.visible and exp.room_shrines.altar_root.visible and not exp.room_shrines.embers.visible)
 game.recorder.tick(0.1,p.global_position,p.aim_angle,"idle",Vector2.ZERO)
 eliminate(game)
 await process_frame
 await process_frame
 assert(game.room_cleared and game.hearth.active)
 exp.room_shrines.sync(game,exp,0.01)
 assert(exp.room_shrines.embers.visible and exp.room_shrines.altar_rune.visible)
 # Hearth interaction restores actual hp/stamina, doesn't advance the room.
 p.global_position = game.hearth.global_position
 exp._process(0.01)
 assert(exp.instructions.text.contains(root.get_node("Settings").key_name("interact")))
 p.hp = 10.0
 p.stamina = 10.0
 p.cooldowns["soul_strike"] = 5.0
 exp._input(key("interact"))
 assert(game.room_index == 1 and game.hearth_used and p.hp == p.max_hp and p.stamina == p.max_stamina and p.cooldowns.is_empty())
 exp.room_shrines.sync(game,exp,0.01)
 assert(not exp.room_shrines.embers.visible)
 # Curse altar opens on the visible viewport and can be dismissed with pause.
 p.global_position = game.altar_sprite.global_position
 exp._input(key("curse_altar"))
 assert(game.mode == "altar" and paused and game.altar_ui.get_parent() == exp)
 exp._process(0.01)
 exp._process(0.01)
 assert(exp.instructions.text.is_empty())
 exp._input(key("pause"))
 assert(game.mode == "game" and not paused and game.altar_used)
 # The room cannot be skipped from afar: find the actual fog gate.
 p.global_position = Vector2(120,150)
 exp._input(key("interact"))
 assert(game.room_id() == "fixed_room_01")
 p.global_position = exp.BOSS_GATE_POSITION
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 p = game.player
 p.set_physics_process(false)
 assert(game.room_id() == "fixed_room_02" and p.visual_armor_id == "brute_plate" and p.weapon_id == "hunter_fang")
 assert(game.finished_recordings.size() == 2 and game.finished_recordings[1].room == "fixed_room_01")
 assert(get_nodes_in_group("bosses").size() == 1 and get_nodes_in_group("bosses")[0].kind == "executioner")
 exp._sync_actors(0.01)
 var boss = get_nodes_in_group("bosses")[0]
 assert(exp.proxies[boss.get_instance_id()].enemy_model.get_script() == load("res://scripts/experimental/executioner_25d.gd"))
 exp.room_shrines.sync(game,exp,0.01)
 assert(not exp.room_shrines.hearth_root.visible and not exp.room_shrines.altar_root.visible)
 game.recorder.tick(0.1,p.global_position,p.aim_angle,"idle",Vector2.ZERO)
 # Force victory solely to verify final-room lifecycle, not difficulty/balance.
 eliminate(game)
 await process_frame
 await process_frame
 assert(game.room_cleared and game.room_index == 2)
 exp._advance_room()
 assert(game.room_index == 2)
 # End the run; recordings for all visited fixed rooms become sandbox Echoes.
 p._die()
 exp._input(key("interact"))
 assert(game.room_index == 2 and p.dead and game.mode == "game")
 await create_timer(1.8).timeout
 assert(game.mode == "death")
 for id in ["fixed_room_00","fixed_room_01","fixed_room_02"]:
  assert(save.get_echoes(id).size() >= 1 and save.get_echoes(id)[0].geometry == "arena_1280x720_v1")
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 assert(game.room_id() == "fixed_room_00" and state.active_echo_count >= 1)
 assert(state.loot_bag.is_empty()) # a fresh sandbox run
 eliminate(game)
 await process_frame
 await process_frame
 game.player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 assert(game.room_id() == "fixed_room_01" and state.active_echo_count >= 1)
 game.player.global_position = exp.BOSS_GATE_POSITION
 eliminate(game)
 await process_frame
 await process_frame
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 assert(game.room_id() == "fixed_room_02" and state.active_echo_count >= 1)
 main.close_experimental_25d()
 await process_frame
 assert(save.data == saved and state.souls == 193 and not save.writes_suspended)
 assert(FileAccess.get_file_as_string("user://save.json") == disk)
 main.queue_free()
 await process_frame
 print("PASS three fixed rooms, equipped loot, hearth, altar, boss, room-specific Echo retry, save isolation")
 quit()
