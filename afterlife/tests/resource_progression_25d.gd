extends SceneTree
func _initialize(): call_deferred("run")
func action(name_: String) -> InputEventAction:
 var ev := InputEventAction.new()
 ev.action = name_
 ev.pressed = true
 return ev
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var HUD = load("res://scripts/ui/combat_hud.gd")
 save.reset_all()
 save.data.meta.shards = 1000
 save.save_game()
 var hp0: float = HUD.capacity_width(100,1.85,74,440)
 var stam0: float = HUD.capacity_width(100,1.48,60,370)
 var mana0: float = HUD.capacity_width(75,1.55,55,370)
 assert(is_equal_approx(hp0,185.0) and is_equal_approx(stam0,148.0))
 assert(HUD.capacity_width(112,1.85,74,440) > hp0)
 assert(HUD.capacity_width(110,1.48,60,370) > stam0)
 assert(HUD.capacity_width(87,1.55,55,370) > mana0)
 assert(HUD.capacity_width(10000,1.85,74,440) == 440 and HUD.capacity_width(0,1.48,60,370) == 60)
 assert(state.buy_upgrade("vigor") and state.buy_upgrade("wind") and state.buy_upgrade("mind"))
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.selected_weapon = "abyssal_staff"
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var p = game.player
 p.set_physics_process(false)
 for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
 assert(p.uses_mana() and p.max_hp == 112 and p.max_stamina == 110 and p.max_mana == 87)
 assert(p.hp == 112 and p.stamina == 110 and p.mana == 87)
 assert(save.data.run.has("mana") and save.data.run.mana == 87)
 # Staff soul magic consumes mana, not stamina; insufficient mana cannot cast.
 var before_stamina: float = p.stamina
 p._try_ability("e")
 assert(is_equal_approx(p.mana,62.0) and p.stamina == before_stamina and p.cooldowns.has("soul_strike"))
 assert(game.recorder.events.back()[1] == "ability")
 p.state = p.S.IDLE
 p.cooldowns.clear()
 p.mana = 10.0
 var events: int = game.recorder.events.size()
 p._try_ability("e")
 assert(p.mana == 10.0 and p.stamina == before_stamina and not p.cooldowns.has("soul_strike") and game.recorder.events.size() == events)
 # Shadow movement still uses stamina, regardless of staff.
 p.state = p.S.IDLE
 p.cooldowns.clear()
 p._try_ability("q")
 assert(p.stamina == before_stamina-30 and p.mana == 10.0)
 p.state = p.S.IDLE
 p.dodging = false
 # Blood Pact remains a health cost for a staff wielder.
 p.state = p.S.IDLE
 p.cooldowns.clear()
 state.abilities.e = "blood_pact"
 var hp_before: float = p.hp
 var stamina_before_blood: float = p.stamina
 p._try_ability("e")
 assert(p.hp < hp_before and p.mana == 10 and p.stamina == stamina_before_blood)
 state.abilities.e = "soul_strike"
 p.state = p.S.IDLE
 p.mana = 20.0
 p.mana_regen_delay = 1.0
 p._update_timers(0.5)
 assert(p.mana == 20.0)
 p._update_timers(0.5)
 p._update_timers(2.0)
 assert(is_equal_approx(p.mana,30.0))
 # Equipping and unequipping a real looted weapon preserves the same pool.
 state.loot_bag = [{"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"}]
 game.show_inventory()
 game.equip_loot(0)
 assert(not p.uses_mana() and p.weapon_id == "hunter_fang" and p.mana == 30)
 game.equip_loot(0)
 assert(p.uses_mana() and p.weapon_id == "abyssal_staff" and p.mana == 30)
 game.close_inventory()
 # Changing rooms carries remaining mana, without a free refill.
 p.mana = 21.0
 game.room_cleared = true
 game.pending_rewards.clear()
 game.next_room()
 p = game.player
 p.set_physics_process(false)
 await process_frame
 for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
 assert(game.room_index == 1 and p.mana == 21 and save.data.run.mana == 21)
 # Checkpoint resume keeps spent mana and enhanced capacities.
 main.close_experimental_25d()
 await process_frame
 main.continue_from_menu()
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 p = game.player
 p.set_physics_process(false)
 await process_frame
 assert(p.uses_mana() and p.mana == 21 and p.max_mana == 87 and p.max_hp == 112 and p.max_stamina == 110)
 # Hearth genuinely restores mana and stores it at the checkpoint.
 game.room_cleared = true
 p.global_position = game.hearth.global_position
 p.mana = 3
 assert(game.rest_at_hearth() and p.mana == p.max_mana and save.data.run.mana == 87)
 main.close_experimental_25d()
 await process_frame
 # Old checkpoints without the field migrate to a full pool, not zero.
 save.data.run.erase("mana")
 save.save_game()
 main.continue_from_menu()
 exp = main.experiment_25d
 exp.set_process(false)
 game = exp.game
 p = game.player
 p.set_physics_process(false)
 await process_frame
 assert(p.mana == p.max_mana and p.max_mana == 87 and p.uses_mana())
 # Non-staff builds retain the old stamina spell behavior.
 p.weapon_id = "broken_blade"
 p.stamina = p.max_stamina
 p.mana = 40
 p.state = p.S.IDLE
 p.cooldowns.clear()
 p._try_ability("e")
 assert(p.stamina == p.max_stamina-25 and p.mana == 40)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS capacity widths, all three upgrades, real staff mana, regen, switching, checkpoint, hearth and legacy migration")
 quit()
