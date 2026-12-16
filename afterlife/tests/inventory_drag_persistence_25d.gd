extends SceneTree
## Run write and read in fresh processes with the same isolated XDG data home.
func _initialize(): call_deferred("run")
func run():
 var phase: String = OS.get_cmdline_user_args()[0]
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 if phase == "write": save.reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 if phase == "write": main.confirm_new_game()
 else: main.continue_from_menu()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var game = arena.game
 if phase == "write":
  for e in get_nodes_in_group("enemies"):
   e.set_physics_process(false)
   e.take_damage(e.hp+10000,game.player,{})
  await process_frame
  await process_frame
  assert(game.room_cleared)
  if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
  state.loot_bag = [{"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"},{"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"}]
  game.show_inventory()
  var screen = game.inventory_layer.get_child(0)
  for spec in [["EquipmentWeapon",0],["EquipmentArmor",1]]:
   var payload = {"inventory_owner":screen.get_instance_id(),"bag_index":spec[1],"item":state.loot_bag[spec[1]].duplicate(true)}
   var slot = screen.get_node(spec[0])
   assert(slot._can_drop_data(Vector2.ZERO,payload))
   slot._drop_data(Vector2.ZERO,payload)
   await process_frame
  assert(state.equipped_weapon_index == 0 and state.equipped_armor_index == 1)
  game.close_inventory()
  assert(save.data.run.equipped_weapon == 0 and save.data.run.equipped_armor == 1)
  print("PASS staged cleared room, drag-handler equipment and checkpoint written")
 elif phase == "read":
  assert(game.room_cleared and state.equipped_weapon_index == 0 and state.equipped_armor_index == 1)
  assert(game.player.weapon_id == "grave_sabre" and game.player.visual_armor_id == "hunter_mantle")
  game.show_inventory()
  var h = game.inventory_layer.get_child(0).get_node("EquipmentPortrait").find_child("PortraitHero",true,false)
  assert(h.displayed_armor == "hunter_mantle" and h.weapons.grave_sabre.visible)
  game.close_inventory()
  print("PASS fresh process restores dragged equipment and correct portrait")
 else: assert(false)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
