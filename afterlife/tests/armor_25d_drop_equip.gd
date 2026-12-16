extends SceneTree
func _initialize(): call_deferred("run")
func action(name_: String) -> InputEventAction:
 var event := InputEventAction.new()
 event.action = name_
 event.pressed = true
 return event
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 save.data.meta.shards = 822
 save.save_game()
 var before: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var p = game.player
 p.set_physics_process(false)
 p.global_position = Vector2(500,350)
 game.spawn_enemy("brute",p.global_position+Vector2(30,0),false)
 var brute = get_nodes_in_group("enemies").back()
 brute.set_physics_process(false)
 for i in 1000:
  if not loot.monster_armor(i,game.room_index,brute.loot_ticket,"brute").is_empty():
   state.run_seed = i
   break
 # Forced defeat exercises actual drop routing, not boss difficulty.
 brute.take_damage(10000,p,{})
 var armor_drop = null
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd") and loot.is_armor(n.item): armor_drop = n
 assert(is_instance_valid(armor_drop) and armor_drop.item.armor == "brute_plate")
 p.global_position = armor_drop.global_position
 exp._sync_loot(0.01)
 assert(exp.loot_proxies.has(armor_drop.get_instance_id()))
 var closest = game.nearest_loot()
 assert(closest == armor_drop)
 exp._input(action("interact"))
 assert(state.loot_bag.size() == 1 and state.loot_bag[0].armor == "brute_plate")
 exp._input(action("inventory"))
 assert(paused and game.mode == "inventory")
 var screen = game.inventory_layer.get_child(0)
 screen.get_node("Slot0").pressed.emit()
 screen.get_node("EquipButton").pressed.emit()
 screen.get_node("CloseButton").pressed.emit()
 assert(not paused and p.visual_armor_id == "brute_plate")
 exp._sync_actors(0.01)
 var hero = exp.proxies[p.get_instance_id()].model
 assert(hero.displayed_armor == "brute_plate")
 assert(is_equal_approx(state.stats.defense,3.0) and is_equal_approx(state.stats.speed_mult,0.9))
 assert(game.recorder.events.any(func(ev): return ev[1] == "armor" and ev[2].id == "brute_plate"))
 # Confirm arm-mounted armor inherits animation through run, attack and roll.
 var shoulder: Node3D = hero.armor_parts.brute_plate[2]
 assert(shoulder.get_parent() == hero.right_arm and shoulder.visible)
 p.velocity = Vector2(100,0)
 hero.sync(p,exp.to_3d(p.global_position),0.11)
 var run_basis: Basis = shoulder.global_basis
 p._try_heavy()
 hero.sync(p,exp.to_3d(p.global_position),0.1)
 assert(hero.animation_state.begins_with("attack_") and shoulder.global_basis != run_basis)
 p.attacking = false
 p.state = p.S.IDLE
 p.dodging = true
 p.dodge_dir = Vector2.RIGHT
 p.dodge_timer = p.DODGE_DURATION*0.5
 hero.sync(p,exp.to_3d(p.global_position),0.01)
 assert(hero.animation_state == "dodge" and absf(hero.roll_pivot.rotation.x-PI) < 0.001 and shoulder.visible)
 p.dodging = false
 p.state = p.S.IDLE
 # Changing/removing armor restores the original cloak.
 state.loot_bag.append({"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"})
 game.show_inventory()
 game.equip_loot(1)
 game.close_inventory()
 hero.sync(p,exp.to_3d(p.global_position),0.1)
 assert(hero.displayed_armor == "hunter_mantle" and not hero.base_cloak.visible and not hero.base_mantle.visible)
 var cloak = hero.armor_parts.hunter_mantle[0].get_node("Tattered green cloak")
 hero.pose_armor(0.0,0.0)
 var at_rest: float = cloak.rotation.x
 hero.pose_armor(0.6,0.0)
 assert(cloak.rotation.x < at_rest)
 game.show_inventory()
 game.equip_loot(1)
 game.close_inventory()
 hero.sync(p,exp.to_3d(p.global_position),0.1)
 assert(hero.displayed_armor == "" and hero.base_cloak.visible and hero.base_mantle.visible)
 main.close_experimental_25d()
 await process_frame
 assert(save.data == before and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS Brute drop, actual 2.5D pickup/equip, defense, visual run/attack/roll, cloak and save isolation")
 quit()
