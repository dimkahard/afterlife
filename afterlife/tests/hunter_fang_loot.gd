extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var loot = load("res://scripts/loot/loot_data.gd")
 var passes := 0
 var winning_seed := -1
 for i in 1000:
  var result: Dictionary = loot.monster_weapon(i,0,4,"hunter")
  assert(result == loot.monster_weapon(i,0,4,"hunter"))
  if not result.is_empty():
   passes += 1
   winning_seed = i
   assert(loot.valid(result) and result.weapon == "hunter_fang")
  assert(loot.monster_weapon(i,0,4,"lost").is_empty())
 assert(passes > 180 and passes < 320 and winning_seed >= 0)
 seed(918)
 var expected := randi()
 seed(918)
 loot.monster_weapon(2,0,0,"hunter")
 assert(randi() == expected)
 print("PASS Hunter weapon roll deterministic, specific to Hunter and isolated from gameplay RNG: ",passes,"/1000")
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 for foe in get_nodes_in_group("enemies"): foe.set_physics_process(false)
 game.spawn_enemy("hunter",game.player.global_position + Vector2(25,0),false)
 var enemy = get_nodes_in_group("enemies").back()
 enemy.set_physics_process(false)
 # Find a seed for the actual assigned ticket, not a fabricated ticket.
 for i in 1000:
  if not loot.monster_weapon(i,game.room_index,enemy.loot_ticket,"hunter").is_empty():
   state.run_seed = i
   break
 enemy.take_damage(10000,game.player,{})
 var drop = null
 for child in game.world.get_children():
  if child.get_script() == load("res://scripts/loot/loot_drop.gd") and loot.is_weapon(child.item) and child.item.weapon == "hunter_fang": drop = child
 assert(drop != null and game.pickup_loot(drop))
 game.show_inventory()
 var index: int = state.loot_bag.size()-1
 game.equip_loot(index)
 assert(state.weapon_id == "hunter_fang" and game.player.weapon_id == "hunter_fang")
 assert(load(loot.icon_path(state.loot_bag[index])) != null)
 game.close_inventory()
 print("PASS actual Hunter defeat spawns collectible, equippable weapon")
 game.queue_free()
 await process_frame
 quit(0)
