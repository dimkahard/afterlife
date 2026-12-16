extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var save = root.get_node("SaveSys")
	var state = root.get_node("GameState")
	var Loot = load("res://scripts/loot/loot_data.gd")
	save.reset_all()
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.start_game()
	await process_frame
	for seed in 100:
		var boss_drop: Dictionary = Loot.roll(seed,2,0,true)
		assert(Loot.valid(boss_drop) and boss_drop.rarity != "common")
		assert(boss_drop == Loot.roll(seed,2,0,true))
	var item := {"v":1,"base":"ring","rarity":"rare","affix":"might"}
	game.spawn_loot(item, game.player.global_position + Vector2(30,0))
	var d = game.nearest_loot()
	assert(d != null and game.pickup_loot(d))
	assert(not game.pickup_loot(d) and state.loot_bag.size() == 1)
	assert(save.data.run.loot_bag.is_empty()) # uncompleted room rolls back on exit
	game.show_inventory()
	assert(paused and game.mode == "inventory")
	var old: float = state.stats.damage
	game.equip_loot(0)
	assert(state.equipped_loot_index == 0 and state.stats.damage > old)
	game.equip_loot(0)
	assert(state.equipped_loot_index == -1 and is_equal_approx(state.stats.damage,old))
	game.equip_loot(0)
	game.close_inventory()
	assert(not paused and game.mode == "game")
	# Room entry snapshot does not retain uncleared room pickup or equipment.
	game.show_menu()
	await process_frame
	save.load_game()
	game.continue_game()
	await process_frame
	assert(state.loot_bag.is_empty() and state.equipped_loot_index == -1)
	# Clear room, preserve ground drops and a picked item on a cleared checkpoint.
	for e in get_nodes_in_group("enemies"):
		if not e.dead: e.take_damage(10000,game.player,{})
	await process_frame
	await process_frame
	assert(game.room_cleared)
	if not game.pending_rewards.is_empty(): game.choose_room_reward(game.pending_rewards[0])
	game.spawn_loot(item,game.player.global_position + Vector2(25,0))
	game.spawn_loot({"v":1,"base":"seal","rarity":"magic","affix":"vigor"},Vector2(600,400))
	game.write_checkpoint()
	var loot_before = game.serialize_ground_loot()
	assert(loot_before.size() >= 2)
	game.show_menu()
	await process_frame
	save.load_game()
	game.continue_game()
	await process_frame
	var after = game.serialize_ground_loot()
	assert(after.size() == loot_before.size())
	for i in after.size():
		# All validated versions may occur here: relics, weapons and armor.
		assert(JSON.stringify(after[i].item) == JSON.stringify(loot_before[i].item))
		assert(Vector2(after[i].pos[0],after[i].pos[1]).distance_to(Vector2(loot_before[i].pos[0],loot_before[i].pos[1])) < 0.01)
	d = game.nearest_loot()
	assert(game.pickup_loot(d))
	game.show_inventory()
	game.equip_loot(0)
	game.close_inventory()
	assert(save.data.run.loot_bag.size() == 1 and save.data.run.equipped_loot == 0)
	game.show_menu()
	await process_frame
	save.load_game()
	game.continue_game()
	await process_frame
	assert(state.loot_bag.size() == 1 and state.equipped_loot_index == 0)
	assert(game.serialize_ground_loot().size() == loot_before.size() - 1)
	assert(state.stats.damage > 14)
	# Full bags must not consume the pickup or advance a cleared room.
	while state.loot_bag.size() < Loot.CAPACITY: state.loot_bag.append(item.duplicate(true))
	game.spawn_loot(item,game.player.global_position + Vector2(10,0))
	var full_drop = game.nearest_loot()
	assert(not game.pickup_loot(full_drop) and not full_drop.is_queued_for_deletion())
	game.show_inventory()
	# Delete a non-equipped entry before the equipped one; its index shifts safely.
	game.equip_loot(2)
	game.discard_loot(0)
	assert(state.equipped_loot_index == 1)
	game.discard_loot(1)
	assert(state.equipped_loot_index == -1)
	while not state.loot_bag.is_empty(): game.discard_loot(0)
	game.discard_loot(0)
	assert(state.loot_bag.is_empty() and state.equipped_loot_index == -1)
	game.close_inventory()
	assert(save.data.run.loot_bag.is_empty())
	print("PASS loot rolls, pickup, equipment, rollback, cleared checkpoint, ground loot and discard")
	game.queue_free()
	await process_frame
	quit(0)
