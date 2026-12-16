extends SceneTree
## A real mouse drag from the bag into an initially empty armor slot in 2.5D.
var main
var game
var state
var elapsed := 0.0
var stage := 0
var saw_press := false
func _initialize(): call_deferred("run")
func run():
 state = root.get_node("GameState")
 root.get_node("Settings").language = "ru"
 main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 game = main.experiment_25d.game
 state.loot_bag = [{"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"}]
 game.show_inventory()
 print("READY_DRAG")
func _process(delta):
 if game == null: return false
 elapsed += delta
 if elapsed > 25:
  print("FAIL_DRAG timeout")
  quit(1)
  return false
 if stage == 0:
  if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): saw_press = true
  elif saw_press:
   if state.equipped_armor_index != -1:
    print("FAIL_DRAG incorrect slot equipped item")
    quit(1)
    return false
   stage = 1
   print("READY_VALID_DRAG")
 if stage == 1 and state.equipped_armor_index == 0:
  var screen = game.inventory_layer.get_child(0)
  var portrait = screen.get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
  if game.player.visual_armor_id == "hunter_mantle" and portrait.displayed_armor == "hunter_mantle":
   print("PASS_DRAG incompatible drop rejected, real mouse equips armor in 2.5D and updates portrait")
   game.close_inventory()
   main.close_experimental_25d()
   main.queue_free()
   quit(0)
 return false
