extends SceneTree
const C = preload("res://scripts/loot/loot_comparison.gd")
func _initialize(): call_deferred("run")
func run():
 var might = {"v":1,"base":"ring","rarity":"rare","affix":"might"}
 var vigor = {"v":1,"base":"seal","rarity":"magic","affix":"vigor"}
 var precision = {"v":1,"base":"ring","rarity":"rare","affix":"precision"}
 var armor = {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"}
 assert(C.modifier_lines(vigor,might,false) == ["Weapon damage −10%", "Max health +12"])
 assert(C.modifier_lines(precision,{},false) == ["Critical chance +4 pp"])
 assert(C.modifier_lines(armor,{},true) == ["Защита +3", "Скорость −10%"])
 assert(C.modifier_lines(might,might,false).is_empty())
 var db = root.get_node("DB")
 assert(C.weapon_lines(db.weapon("hunter_fang"),db.weapon("grave_sabre"),false) == ["Damage −4", "Reach −20", "Stamina −4"])
 var state = root.get_node("GameState")
 var settings = root.get_node("Settings")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 state.loot_bag = [might,vigor,armor,{"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"}]
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 screen.selected = 2
 screen.rebuild()
 assert(screen.get_node("Comparison").text.contains("Defense +3"))
 assert(screen.get_node("Comparison").text.contains("Move speed −10%"))
 screen.selected = 3
 screen.rebuild()
 assert(screen.get_node("Comparison").text.contains("Starting weapon"))
 assert(screen.get_node("Comparison").text.contains("Damage"))
 settings.language = "ru"
 screen.selected = 2
 screen.rebuild()
 assert(screen.get_node("Comparison").text.contains("Защита +3"))
 settings.language = "en"
 print("PASS inventory exact modifier and base weapon comparisons, both languages")
 game.close_inventory()
 game.queue_free()
 await process_frame
 quit(0)
