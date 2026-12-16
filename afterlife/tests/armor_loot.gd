extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var loot = load("res://scripts/loot/loot_data.gd")
 var count := 0
 for i in 1000:
  var a: Dictionary = loot.monster_armor(i,0,3,"brute")
  assert(a == loot.monster_armor(i,0,3,"brute"))
  assert(loot.monster_armor(i,0,3,"lost").is_empty())
  if not a.is_empty(): count += 1; assert(loot.valid(a) and loot.is_armor(a))
 assert(count > 220 and count < 380)
 seed(448)
 var expected := randi()
 seed(448)
 loot.monster_armor(7,0,0,"brute")
 assert(randi() == expected)
 assert(not loot.valid({"v":3,"base":"armor","rarity":"rare","armor":"invented"}))
 print("PASS armor roll is deterministic, Brute-specific, independent of gameplay RNG: ",count,"/1000")
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 game.spawn_enemy("brute",game.player.global_position+Vector2(25,0),false)
 var brute = get_nodes_in_group("enemies").back()
 brute.set_physics_process(false)
 for i in 1000:
  if not loot.monster_armor(i,game.room_index,brute.loot_ticket,"brute").is_empty(): state.run_seed=i; break
 brute.take_damage(10000,game.player,{})
 var drop = null
 for child in game.world.get_children():
  if child.get_script() == load("res://scripts/loot/loot_drop.gd") and loot.is_armor(child.item): drop=child
 assert(drop != null and game.pickup_loot(drop) and load(loot.icon_path(drop.item)) != null)
 state.loot_bag.push_front(loot.weapon_reward("executioner"))
 state.loot_bag.push_front({"v":1,"base":"ring","rarity":"rare","affix":"vigor"})
 var before_def: float = state.stats.defense
 var before_speed: float = state.stats.speed_mult
 game.show_inventory()
 game.equip_loot(0)
 game.equip_loot(1)
 game.equip_loot(2)
 assert(state.equipped_loot_index == 0 and state.equipped_weapon_index == 1 and state.equipped_armor_index == 2)
 assert(is_equal_approx(state.stats.defense,before_def+3.0) and is_equal_approx(state.stats.speed_mult,before_speed-0.10))
 var hp: float = game.player.hp
 game.player.hit_invuln=0.0
 game.player.invuln=0.0
 game.player.take_damage(20.0,null,{})
 assert(is_equal_approx(hp-game.player.hp,17.0))
 game.player.state = game.player.S.IDLE # finish hurt recovery before changing weapon
 # Removing entries ahead of equipped armor must update each slot safely.
 game.discard_loot(0)
 assert(state.equipped_loot_index == -1 and state.equipped_weapon_index == 0 and state.equipped_armor_index == 1)
 game.discard_loot(0)
 assert(state.equipped_weapon_index == -1 and state.equipped_armor_index == 0 and state.weapon_id == state.base_weapon_id)
 game.discard_loot(0)
 assert(state.equipped_armor_index == -1 and is_equal_approx(state.stats.defense,before_def) and is_equal_approx(state.stats.speed_mult,before_speed))
 game.close_inventory()
 print("PASS armor pickup, three independent slots, damage reduction, speed tradeoff and index-safe discard")
 game.queue_free()
 await process_frame
 quit(0)
