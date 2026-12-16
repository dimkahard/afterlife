extends SceneTree
func _initialize(): call_deferred("run")
func key(name_: String) -> InputEventAction:
 var e := InputEventAction.new()
 e.action = name_
 e.pressed = true
 return e
func disable_enemies() -> void:
 for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"): e.set_physics_process(false)
func defeat(game) -> void:
 for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
  if game.world.is_ancestor_of(e) and not e.dead:
   e.set_physics_process(false)
   if e.kind == "wraith": e.age = 1.5
   e.take_damage(e.hp+10000,game.player,{})
func choose(game) -> String:
 assert(not game.pending_rewards.is_empty())
 var id: String = game.pending_rewards[1]
 game.reward_prompt.get_node("Reward_"+id).pressed.emit()
 return id
func disk():
 return JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 save.data.meta.shards = 12
 save.save_game()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 # The actual menu callback starts a persistent 2.5D run.
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 assert(exp.persistent_run and not save.writes_suspended and main.mode == "main_25d")
 assert(game.room_id() == "fixed_room_00" and save.data.run.room_index == 0 and disk().run.room_index == 0)
 disable_enemies()
 game.player.set_physics_process(false)
 state.loot_bag = [{"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"},{"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"}]
 game.show_inventory()
 game.equip_loot(0)
 game.equip_loot(1)
 game.close_inventory()
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade1 := choose(game)
 assert(disk().run.cleared and disk().run.upgrades.has(upgrade1) and disk().run.loot_bag.size() == 2)
 main.close_experimental_25d()
 await process_frame
 assert(main.mode == "menu" and main.has_checkpoint() and not save.writes_suspended)
 # Continue through the actual menu callback and reconstruct the saved build.
 main.continue_from_menu()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 disable_enemies()
 game.player.set_physics_process(false)
 assert(exp.persistent_run and exp.resume_checkpoint and game.room_cleared and game.room_index == 0)
 assert(state.run_upgrades.has(upgrade1) and game.player.weapon_id == "hunter_fang" and game.player.visual_armor_id == "brute_plate")
 game.player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 assert(game.room_index == 1 and disk().run.room_index == 1)
 game.player.set_physics_process(false)
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade2 := choose(game)
 assert(upgrade2 != upgrade1 and disk().run.upgrades.has(upgrade2))
 game.player.global_position = exp.BOSS_GATE_POSITION
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 assert(game.room_index == 2 and disk().run.room_index == 2 and game.player.visual_armor_id == "brute_plate")
 game.player.set_physics_process(false)
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade3 := choose(game)
 assert(disk().run.cleared and disk().run.upgrades.has(upgrade3))
 # Crossing into the temple preserves build, coordinates and checkpoint.
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 3 and disk().run.room_index == 3 and exp.visual_area == 1)
 assert(exp.temple_architecture.visible and not exp.catacomb_architecture.visible)
 assert(state.run_upgrades.has(upgrade3) and game.player.weapon_id == "hunter_fang")
 # Return to the menu and reconstruct the temple from a real checkpoint.
 main.close_experimental_25d()
 await process_frame
 main.continue_from_menu()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 disable_enemies()
 game.player.set_physics_process(false)
 assert(exp.persistent_run and game.room_index == 3 and exp.temple_architecture.visible and exp.visual_area == 1)
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade4 := choose(game)
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 4 and disk().run.room_index == 4 and state.run_upgrades.has(upgrade4))
 assert(is_instance_valid(game.hearth) and is_instance_valid(game.altar_sprite))
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade5 := choose(game)
 assert(disk().run.cleared and disk().run.upgrades.has(upgrade5))
 game.player.hp = 10.0
 game.player.global_position = game.hearth.global_position
 exp._input(key("interact"))
 assert(game.hearth_used and game.player.hp == game.player.max_hp and disk().run.hearth_used)
 game.player.global_position = game.altar_sprite.global_position
 exp._input(key("curse_altar"))
 assert(game.mode == "altar" and paused and game.altar_ui.get_parent() == exp)
 exp._input(key("pause"))
 assert(game.mode == "game" and not paused and game.altar_used and disk().run.altar_used)
 # The temple fog is an actual prerequisite, not a decorative gate.
 var runs: int = int(save.data.meta.stats.runs)
 var id = game.player.get_instance_id()
 game.player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 assert(game.room_index == 4 and game.player.get_instance_id() == id)
 game.player.global_position = exp.BOSS_GATE_POSITION
 exp.boss_fog_gate.sync(exp,0.01)
 assert(exp.boss_fog_gate.visible and exp._near_boss_fog())
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 5 and disk().run.room_index == 5 and game.room_id() == "fixed_room_05")
 exp.boss_fog_gate.sync(exp,0.01)
 assert(exp.visual_area == 1 and exp.temple_interior.room_index == 5 and not exp.boss_fog_gate.visible)
 var knight = get_nodes_in_group("bosses")[0]
 assert(knight.kind == "hollow_knight" and game.recorder.geometry_id == "arena_1280x720_v1")
 exp._sync_actors(0.01)
 assert(exp.proxies[knight.get_instance_id()].enemy_model.get_script() == load("res://scripts/experimental/hollow_knight_25d.gd"))
 # Checkpoint resumes the actual boss encounter before the forced victory.
 main.close_experimental_25d()
 await process_frame
 main.continue_from_menu()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 5 and not game.room_cleared and get_nodes_in_group("bosses")[0].kind == "hollow_knight")
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade6 := choose(game)
 assert(disk().run.cleared and disk().run.upgrades.has(upgrade6))
 assert(state.unlocked_abilities_run.has("phantom_blade"))
 # The temple boss leads into the first fixed Abyss room.
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 6 and disk().run.room_index == 6 and game.room_id() == "fixed_room_06")
 assert(exp.visual_area == 2 and exp.abyss_architecture.visible and exp.abyss_interior.room_index == 6)
 assert(not exp.temple_architecture.visible and not exp.catacomb_architecture.visible)
 assert(game.recorder.geometry_id == "arena_1280x720_v1" and get_nodes_in_group("enemies").size() == 4)
 # Reconstruct room 06 from the actual menu checkpoint.
 main.close_experimental_25d()
 await process_frame
 main.continue_from_menu()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 6 and not game.room_cleared and exp.visual_area == 2 and exp.abyss_interior.room_index == 6)
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade7 := choose(game)
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 7 and disk().run.room_index == 7 and exp.abyss_interior.room_index == 7)
 assert(is_instance_valid(game.hearth) and is_instance_valid(game.altar_sprite))
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 var upgrade8 := choose(game)
 assert(disk().run.cleared and disk().run.upgrades.has(upgrade8))
 game.player.hp = 10
 game.player.global_position = game.hearth.global_position
 exp._input(key("interact"))
 assert(game.hearth_used and game.player.hp == game.player.max_hp and disk().run.hearth_used)
 game.player.global_position = game.altar_sprite.global_position
 exp._input(key("curse_altar"))
 assert(game.mode == "altar" and paused)
 exp._input(key("pause"))
 assert(game.mode == "game" and not paused and game.altar_used and disk().run.altar_used)
 # The Beast arena is gated: a remote interaction cannot skip the fog.
 id = game.player.get_instance_id()
 game.player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 assert(game.room_index == 7 and game.player.get_instance_id() == id)
 game.player.global_position = exp.BOSS_GATE_POSITION
 exp.boss_fog_gate.sync(exp,0.01)
 assert(exp.boss_fog_gate.visible and exp.boss_fog_gate.available and exp._near_boss_fog())
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 exp.boss_fog_gate.sync(exp,0.01)
 assert(game.room_index == 8 and disk().run.room_index == 8 and not exp.boss_fog_gate.visible)
 assert(exp.visual_area == 2 and exp.abyss_interior.room_index == 8 and game.room_id() == "fixed_room_08")
 assert(game.recorder.geometry_id == "arena_1280x720_v1")
 var beast = get_nodes_in_group("bosses")[0]
 assert(beast.kind == "abyssal_beast")
 exp._sync_actors(0.01)
 assert(exp.proxies[beast.get_instance_id()].enemy_model.get_script() == load("res://scripts/experimental/abyssal_beast_25d.gd"))
 # Real checkpoint resumes the undefeated Beast in 2.5D.
 main.close_experimental_25d()
 await process_frame
 main.continue_from_menu()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 8 and not game.room_cleared and get_nodes_in_group("bosses")[0].kind == "abyssal_beast")
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game) # Explicitly a forced victory; this is not a balance test.
 await process_frame
 await process_frame
 var upgrade9 := choose(game)
 assert(disk().run.cleared and disk().run.upgrades.has(upgrade9))
 # Enter the first Citadel room; no fake victory or accidental restart.
 id = game.player.get_instance_id()
 game.player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 assert(game.room_index == 9 and game.player.get_instance_id() != id and int(save.data.meta.stats.runs) == runs)
 assert(exp.visual_area == 3 and exp.citadel_interior.room_index == 9 and game.room_id() == "fixed_room_09")
 main.close_experimental_25d()
 await process_frame
 main.continue_from_menu()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 game.player.set_physics_process(false)
 assert(game.room_index == 9 and not game.room_cleared and state.run_upgrades.has(upgrade7) and state.run_upgrades.has(upgrade8) and state.run_upgrades.has(upgrade9))
 disable_enemies()
 game.recorder.tick(0.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game) # Forced clear tests the route, not combat balance.
 await process_frame
 await process_frame
 var upgrade10 := choose(game)
 assert(disk().run.cleared and disk().run.upgrades.has(upgrade10))
 game.player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 10 and disk().run.room_index == 10 and game.room_id() == "fixed_room_10")
 assert(exp.visual_area == 3 and exp.citadel_interior.room_index == 10 and is_instance_valid(game.hearth) and is_instance_valid(game.altar_sprite))
 exp.boss_fog_gate.sync(exp,0.1)
 assert(exp.boss_fog_gate.visible and not exp.boss_fog_gate.available)
 # Clear room 10 with forced damage: this is a route/save test, not balance.
 for i in 5:
  var rec := {"v":1,"room":"fixed_room_11","geometry":"arena_1280x720_v1","t":10.0,"s":[[0,550,360,0,"idle"],[10,550,360,0,"idle"]],"e":[]}
  save.add_echo("fixed_room_11",rec)
 game.recorder.tick(.1,game.player.global_position,0,"idle",Vector2.ZERO)
 defeat(game)
 await process_frame
 await process_frame
 assert(game.room_cleared and not game.pending_rewards.is_empty())
 var reward11 := choose(game)
 assert(disk().run.room_index == 10 and disk().run.cleared and disk().run.upgrades.has(reward11))
 id = game.player.get_instance_id()
 game.player.global_position = Vector2(120,150)
 exp._input(key("interact"))
 assert(game.room_index == 10 and game.player.get_instance_id() == id)
 game.player.global_position = exp.BOSS_GATE_POSITION
 exp.boss_fog_gate.sync(exp,.01)
 assert(exp.boss_fog_gate.available)
 exp._input(key("interact"))
 await process_frame
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 11 and disk().run.room_index == 11 and not game.room_cleared)
 assert(game.room_id() == "fixed_room_11" and game.recorder.geometry_id == "arena_1280x720_v1")
 assert(get_nodes_in_group("echoes").size() == 5)
 var king = get_nodes_in_group("bosses")[0]
 assert(king.kind == "hollow_king" and exp.citadel_interior.room_index == 11)
 exp._sync_actors(.01)
 assert(exp.proxies[king.get_instance_id()].enemy_model.get_script() == load("res://scripts/experimental/hollow_king_25d.gd"))
 # Resume the undefeated King from disk; the real scene must still have five Echo.
 main.close_experimental_25d()
 await process_frame
 main.continue_from_menu()
 await process_frame
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 disable_enemies()
 game.player.set_physics_process(false)
 assert(game.room_index == 11 and not game.room_cleared and get_nodes_in_group("echoes").size() == 5)
 king = get_nodes_in_group("bosses")[0]
 assert(king.kind == "hollow_king")
 game.recorder.tick(.1,game.player.global_position,0,"idle",Vector2.ZERO)
 king.take_damage(king.hp-king.max_hp*.16,game.player,{})
 assert(king.phase == 4 and king.summons == 2)
 var guards = get_nodes_in_group("enemies")
 for guard in guards: guard.set_physics_process(false)
 king.take_damage(king.hp+10000,game.player,{})
 await process_frame
 await process_frame
 assert(not game.room_cleared)
 for guard in guards: guard.take_damage(guard.hp+10000,game.player,{})
 await process_frame
 await process_frame
 assert(game.room_cleared and not game.pending_rewards.is_empty())
 game.player.global_position = Vector2(300,100)
 exp._input(key("interact"))
 assert(main.mode == "main_25d" and not save.data.has("finale"))
 choose(game)
 assert(disk().run.room_index == 11 and disk().run.cleared and disk().run.pending_rewards.is_empty())
 exp._input(key("interact"))
 await process_frame
 await process_frame
 assert(main.mode == "finale_25d" and disk().finale.phase == "choice" and disk().run.room_index == 11)
 assert(save.get_echoes("fixed_room_11").size() == 5 and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS forced route 00-11, fog, five Echo, reload, King and guards, reward, persisted finale choice")
 quit()
