extends SceneTree
func _initialize(): call_deferred("run")
func action(name_: String) -> InputEventAction:
 var ev := InputEventAction.new()
 ev.action = name_
 ev.pressed = true
 return ev
func run():
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 var Loot = load("res://scripts/loot/loot_data.gd")
 save.reset_all()
 save.data.meta.shards = 714
 save.save_game()
 var before: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 state.souls = 272
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.open_experimental_25d()
 await process_frame
 var exp = game.experiment_25d
 exp.set_process(false)
 var sim = exp.game
 sim.skip_reward_choice = true # loot integration exercises pickup, not reward modal
 assert(sim.enable_loot and save.writes_suspended)
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var player = sim.player
 player.set_physics_process(false)
 player.global_position = Vector2(500,350)
 sim.spawn_enemy("hunter",player.global_position+Vector2(30,0),false)
 var enemy = get_nodes_in_group("enemies").back()
 enemy.set_physics_process(false)
 for i in 1000:
  if not Loot.monster_weapon(i,sim.room_index,enemy.loot_ticket,"hunter").is_empty():
   state.run_seed = i
   break
 enemy.take_damage(10000,player,{})
 var weapon_drop = null
 for n in sim.world.get_children():
  if n.get_script() == load("res://scripts/loot/loot_drop.gd") and Loot.is_weapon(n.item): weapon_drop = n
 assert(is_instance_valid(weapon_drop) and weapon_drop.item.weapon == "hunter_fang")
 # Keep selection unambiguous when the same enemy also dropped other items.
 for n in sim.world.get_children():
  if n != weapon_drop and n.get_script() == load("res://scripts/loot/loot_drop.gd"): n.queue_free()
 await process_frame
 player.global_position = weapon_drop.global_position
 seed(3123)
 var expected_rng := randi()
 seed(3123)
 exp._sync_loot(0.01)
 assert(randi() == expected_rng)
 var id: int = weapon_drop.get_instance_id()
 assert(exp.loot_proxies.has(id))
 var projection = exp.loot_proxies[id]
 assert(projection.icon.texture == load(Loot.icon_path(weapon_drop.item)))
 assert(is_equal_approx(projection.beam.mesh.size.x,0.035))
 assert(projection.beam.material_override.billboard_mode == BaseMaterial3D.BILLBOARD_ENABLED)
 assert(projection.get_node("GroundRing").material_override.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED)
 assert(projection.beam.material_override.albedo_color == projection.get_node("GroundRing").material_override.albedo_color)
 assert(not projection is PhysicsBody3D and projection.position.distance_to(exp.to_3d(weapon_drop.global_position)) < 0.001)
 # On a cleared room, pickup takes precedence over retry.
 sim.room_cleared = true
 exp._input(action("interact"))
 assert(state.loot_bag.size() == 1 and state.loot_bag[0].weapon == "hunter_fang")
 assert(sim.player == player and weapon_drop.is_queued_for_deletion())
 exp._sync_loot(0.01)
 assert(not exp.loot_proxies.has(id) and projection.is_queued_for_deletion())
 # Open the existing visible inventory on the root viewport via real action.
 exp._input(action("inventory"))
 assert(paused and sim.mode == "inventory" and sim.inventory_layer.get_parent() == exp)
 var screen = sim.inventory_layer.get_child(0)
 assert(screen.get_script() == load("res://scripts/ui/loot_inventory.gd"))
 screen.get_node("Slot0").pressed.emit()
 screen.get_node("EquipButton").pressed.emit()
 assert(state.equipped_weapon_index == 0 and player.weapon_id == "hunter_fang")
 screen.get_node("CloseButton").pressed.emit()
 assert(not paused and sim.mode == "game")
 exp._sync_actors(0.01)
 var hero = exp.proxies[player.get_instance_id()].model
 assert(hero.weapons.hunter_fang.visible and hero.weapons.hunter_fang.get_node("RareGlow").visible)
 # Bag full does not consume the item or trigger retry.
 while state.loot_bag.size() < Loot.CAPACITY: state.loot_bag.append({"v":1,"base":"ring","rarity":"common","affix":"might"})
 sim.spawn_loot({"v":1,"base":"seal","rarity":"magic","affix":"vigor"},player.global_position)
 var full_drop = sim.nearest_loot()
 assert(is_instance_valid(full_drop))
 exp._input(action("interact"))
 assert(sim.player == player and not full_drop.is_queued_for_deletion() and state.loot_bag.size() == Loot.CAPACITY)
 # Opening the inventory then leaving the arena must release tree pause.
 exp._input(action("inventory"))
 assert(paused and sim.mode == "inventory")
 game.close_experimental_25d()
 await process_frame
 assert(not paused and not save.writes_suspended and state.souls == 272)
 assert(save.data == before and FileAccess.get_file_as_string("user://save.json") == disk)
 game.queue_free()
 await process_frame
 print("PASS enemy drop, 3D projection, pickup priority, real inventory equip, aura, full bag and save isolation")
 quit()
