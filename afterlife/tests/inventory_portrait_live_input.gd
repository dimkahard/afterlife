extends SceneTree
## Real mouse input against visible main 2.5D inventory, staged item.
var main
var game
var state
var stage := 0
var elapsed := 0.0
func _initialize(): call_deferred("run")
func run():
 state = root.get_node("GameState")
 main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 game = main.experiment_25d.game
 state.loot_bag = [{"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"}]
 game.show_inventory()
 print("READY_SELECT")
func _process(delta):
 if game == null: return false
 elapsed += delta
 if elapsed > 20:
  print("FAIL_LIVE_INVENTORY timeout stage=",stage)
  quit(1)
  return false
 var screen = game.inventory_layer.get_child(0)
 if stage == 0 and screen.selected == 0:
  stage = 1
  print("READY_EQUIP")
 elif stage == 1 and state.equipped_armor_index == 0:
  var portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
  if portrait.displayed_armor == "hunter_mantle" and game.player.visual_armor_id == "hunter_mantle":
   stage = 2
   print("PASS_LIVE_INVENTORY mouse selection, equip, combat visual and separate portrait")
   game.close_inventory()
   main.close_experimental_25d()
   main.queue_free()
   quit(0)
 return false
