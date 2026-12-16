extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 state.loot_bag = [
  {"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"},
  {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"},
  {"v":1,"base":"ring","rarity":"rare","affix":"might"},
  {"v":1,"base":"seal","rarity":"magic","affix":"vigor"}]
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 assert(screen.get_node("EquipmentWeapon").disabled)
 assert(screen.has_node("EquipmentIconWeapon"))
 assert(screen.get_node("EquipmentArmor").disabled)
 assert(screen.get_node("EquipmentRelic").disabled)
 game.equip_loot(0)
 game.equip_loot(1)
 game.equip_loot(2)
 screen.rebuild()
 for kind in ["Weapon","Armor","Relic"]:
  assert(not screen.get_node("Equipment"+kind).disabled)
  assert(screen.has_node("EquipmentIcon"+kind))
 var relic_slot = screen.get_node("Slot2")
 var relic_art = screen.get_node("Slot2Art")
 assert(relic_art.occupied and relic_art.equipped and not relic_art.selected)
 relic_slot.mouse_entered.emit()
 assert(relic_art.hovered)
 relic_slot.mouse_exited.emit()
 assert(not relic_art.hovered)
 screen.get_node("EquipmentArmor").pressed.emit()
 assert(screen.selected == 1)
 assert(screen.get_node("Slot1Art").selected and screen.get_node("EquipmentArmorArt").selected)
 assert(screen.get_node("Comparison").text.contains("Currently equipped"))
 screen.get_node("EquipButton").pressed.emit()
 assert(state.equipped_armor_index == -1)
 assert(screen.get_node("EquipmentArmor").disabled)
 assert(not screen.has_node("EquipmentIconArmor"))
 screen.get_node("EquipmentRelic").pressed.emit()
 assert(screen.selected == 2)
 assert(screen.get_node("Slot3").position.y < 620)
 print("PASS equipment slots reflect real items, select and unequip")
 game.close_inventory()
 game.queue_free()
 await process_frame
 quit(0)
