extends SceneTree
## Real inventory buttons: portrait mirrors equipment without touching the actor.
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
  {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"},
  {"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"},
  {"v":1,"base":"ring","rarity":"magic","affix":"vigor"}]
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 assert(paused and game.mode == "inventory")
 var portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
 assert(portrait.displayed_armor == "" and portrait.weapons.blade.visible and not portrait.offhand.visible)
 assert(game.player.visual_armor_id == "")
 assert(portrait.head.find_child("Portrait face",true,false) != null)
 assert(portrait.head.find_child("Hood draped brow",true,false) != null)
 assert(portrait.head.find_child("Visor",true,false) == null)
 assert(portrait.model_scene.resource_path == "res://assets/models/inventory_hero.glb")
 assert(not portrait.armor_parts.brute_plate[0].visible)
 assert(portrait.weapon_pivot.position.distance_to(portrait.model.find_child("Right hand",true,false).position) < 0.001)
 screen.get_node("Slot0").pressed.emit()
 screen.get_node("EquipButton").pressed.emit()
 portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
 assert(state.equipped_weapon_index == 0 and state.weapon_id == "grave_sabre")
 assert(portrait.weapons.grave_sabre.visible and not portrait.weapons.blade.visible)
 assert(portrait.weapons.grave_sabre.get_node("RareGlow").visible)
 screen.get_node("Slot1").pressed.emit()
 screen.get_node("EquipButton").pressed.emit()
 portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
 assert(portrait.displayed_armor == "brute_plate" and game.player.visual_armor_id == "brute_plate")
 assert(not portrait.armor_parts.brute_plate[0].visible)
 assert(portrait.model.find_child("PortraitBruteBody",true,false).visible)
 assert(not portrait.model.find_child("PortraitHunterBody",true,false).visible)
 screen.get_node("Slot2").pressed.emit()
 screen.get_node("EquipButton").pressed.emit()
 portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
 assert(portrait.displayed_armor == "hunter_mantle" and game.player.visual_armor_id == "hunter_mantle")
 assert(portrait.model.find_child("PortraitHunterBody",true,false).visible)
 assert(not portrait.model.find_child("PortraitBruteBody",true,false).visible)
 screen.get_node("EquipButton").pressed.emit()
 portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
 assert(portrait.displayed_armor == "" and game.player.visual_armor_id == "")
 # Portrait rebuild alone cannot consume gameplay RNG or mutate equipment.
 seed(7612)
 var expected := randi()
 seed(7612)
 screen.rebuild()
 assert(randi() == expected and state.equipped_weapon_index == 0 and state.equipped_armor_index == -1)
 for lang in ["ru","en"]:
  settings.language = lang
  screen.rebuild()
  for name_ in ["EquipmentWeapon","EquipmentArmor","EquipmentRelic","Slot0","Slot11","CloseButton"]:
   assert(screen.has_node(name_))
 screen.get_node("CloseButton").pressed.emit()
 assert(not paused and game.mode == "game")
 game.queue_free()
 await process_frame
 print("PASS actual inventory selection and equip/unequip, isolated 3D portrait, rarity aura, language and pause")
 quit()
