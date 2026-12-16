extends SceneTree
## Staged inventory: items explicitly supplied to demonstrate the real UI.
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 var state = root.get_node("GameState")
 settings.language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var game = main.experiment_25d.game
 state.loot_bag = [
  {"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"},
  {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"},
  {"v":1,"base":"ring","rarity":"legendary","affix":"might"},
  {"v":1,"base":"seal","rarity":"magic","affix":"vigor"},
  {"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"},
  {"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"}]
 game.show_inventory()
 game.equip_loot(0)
 game.equip_loot(1)
 game.equip_loot(2)
 var screen = game.inventory_layer.get_child(0)
 screen.selected = 5
 screen.rebuild()
 for i in 15: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://inventory_paperdoll_ru.png")
 screen.get_node("EquipmentPortrait").get_texture().get_image().save_png("res://inventory_hero_detail.png")
 game.equip_loot(5)
 screen.rebuild()
 for i in 6: await process_frame
 await RenderingServer.frame_post_draw
 screen.get_node("EquipmentPortrait").get_texture().get_image().save_png("res://inventory_hero_hunter.png")
 game.equip_loot(1)
 settings.language = "en"
 screen.rebuild()
 for i in 10: await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://inventory_paperdoll_en.png")
 game.close_inventory()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS staged RU/EN paper doll inventory previews")
 quit()
