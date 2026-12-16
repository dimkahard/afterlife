extends SceneTree
## Actual item states and labels, not a substitute for visual review.
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var settings = root.get_node("Settings")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 state.loot_bag = [
  {"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"},
  {"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"},
  {"v":1,"base":"seal","rarity":"magic","affix":"vigor"}]
 game.show_inventory()
 game.equip_loot(0)
 var screen = game.inventory_layer.get_child(0)
 for lang in ["ru","en"]:
  settings.language = lang
  screen.selected = 1
  screen.rebuild()
  await process_frame
  var art = screen.get_node("Slot1Art")
  assert(art.selected and not art.equipped and art.rarity_color == load("res://scripts/loot/loot_data.gd").color(state.loot_bag[1]))
  assert(screen.get_node("Slot0Art").equipped and not screen.get_node("Slot0Art").selected)
  assert(not screen.get_node("Slot11Art").occupied)
  assert(screen.get_node("Slot0").tooltip_text.contains("Надето" if lang == "ru" else "Equipped"))
  assert(screen.get_node("Slot1").tooltip_text.contains("РЕДКИЙ" if lang == "ru" else "RARE"))
  assert(not screen.get_node("CurrentlyEquippedHeading").text.is_empty())
  assert(not screen.get_node("SelectedItemHeading").text.is_empty())
  assert(not screen.get_node("SlotLegend").text.is_empty())
  assert(screen.get_node("EquipButton").disabled == false)
  var gear_icon = screen.get_node("EquipmentIconWeapon")
  assert(gear_icon.size == Vector2(32,32) and gear_icon.texture.resource_path.ends_with("icon_grave_sabre.png"))
  var portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
  assert(portrait.weapons.grave_sabre.visible and not portrait.weapons.hunter_fang.visible)
  # TextureRects are unnamed but their bounds must fit within their respective slots.
  for node in screen.get_children():
   if node is TextureRect and node.name != "EquipmentPortraitImage":
    assert(node.size.x <= 34.1 and node.size.y <= 34.1)
 screen.get_node("Slot1").pressed.emit()
 screen.get_node("EquipButton").pressed.emit()
 assert(state.equipped_armor_index == 1 and screen.get_node("Slot1Art").equipped)
 game.close_inventory()
 game.queue_free()
 await process_frame
 print("PASS distinct selection/equipped/rarity states, RU/EN labels, icon bounds and weapon synchronization")
 quit()
