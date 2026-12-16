extends SceneTree
## Drop predicates + production equip handler; physical drag has a separate test.
func _initialize(): call_deferred("run")
func data(screen,index): return {"inventory_owner":screen.get_instance_id(),"bag_index":index,"item":root.get_node("GameState").loot_bag[index].duplicate(true)}
func run():
 var state = root.get_node("GameState")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var game = main.experiment_25d.game
 state.loot_bag = [
  {"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"},
  {"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"},
  {"v":1,"base":"ring","rarity":"magic","affix":"vigor"}]
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 var weapon = screen.get_node("EquipmentWeapon")
 var armor = screen.get_node("EquipmentArmor")
 var relic = screen.get_node("EquipmentRelic")
 assert(not armor.disabled and not relic.disabled)
 assert(weapon._can_drop_data(Vector2.ZERO,data(screen,0)))
 assert(not armor._can_drop_data(Vector2.ZERO,data(screen,0)))
 assert(not relic._can_drop_data(Vector2.ZERO,data(screen,1)))
 assert(armor._can_drop_data(Vector2.ZERO,data(screen,1)))
 assert(relic._can_drop_data(Vector2.ZERO,data(screen,2)))
 var foreign = data(screen,1); foreign.inventory_owner += 1
 assert(not armor._can_drop_data(Vector2.ZERO,foreign))
 var changed = data(screen,1); changed.item.armor = "brute_plate"
 assert(not armor._can_drop_data(Vector2.ZERO,changed))
 armor._drop_data(Vector2.ZERO,data(screen,1))
 await process_frame
 assert(state.equipped_armor_index == 1 and game.player.visual_armor_id == "hunter_mantle")
 armor = screen.get_node("EquipmentArmor")
 assert(not armor._can_drop_data(Vector2.ZERO,data(screen,1)))
 screen.get_node("EquipmentRelic")._drop_data(Vector2.ZERO,data(screen,2))
 await process_frame
 assert(state.equipped_loot_index == 2)
 var stale = data(screen,0)
 state.loot_bag.remove_at(0)
 screen._equip_from_drag(stale.bag_index,"Weapon",stale.item)
 assert(state.equipped_weapon_index == -1)
 # Actual weapon action restrictions remain the single source of truth.
 state.loot_bag.insert(0,stale.item)
 game.player.attacking = true
 screen._equip_from_drag(0,"Weapon",stale.item)
 assert(state.equipped_weapon_index == -1)
 game.player.attacking = false
 screen._equip_from_drag(0,"Weapon",stale.item)
 assert(state.equipped_weapon_index == 0 and game.player.weapon_id == "grave_sabre")
 game.close_inventory()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS typed drag targets, stale/foreign payload, no toggle, actual combat restrictions and equipment")
 quit()
