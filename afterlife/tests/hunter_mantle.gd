extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var loot = load("res://scripts/loot/loot_data.gd")
 var art = load("res://scripts/player/player_art.gd")
 var comparison = load("res://scripts/loot/loot_comparison.gd")
 var count := 0
 for i in 1000:
  var item: Dictionary = loot.monster_armor(i,0,3,"hunter")
  assert(item == loot.monster_armor(i,0,3,"hunter"))
  if not item.is_empty():
   count += 1
   assert(loot.valid(item) and item.armor == "hunter_mantle")
 assert(count > 160 and count < 280)
 seed(103)
 var expected := randi()
 seed(103)
 loot.monster_armor(5,0,3,"hunter")
 assert(randi() == expected)
 var mantle = {"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"}
 var plate = {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"}
 assert(comparison.modifier_lines(mantle,plate,false) == ["Defense −3", "Critical chance +4 pp", "Move speed +18%"])
 assert(load(loot.icon_path(mantle)) != null)
 var plain: SpriteFrames = art.frames("")
 var layered: SpriteFrames = art.frames("hunter_mantle")
 for animation in ["idle","run","attack","dodge","hurt","death","cast"]:
  assert(plain.get_frame_count(animation) == layered.get_frame_count(animation))
  for i in layered.get_frame_count(animation):
   assert(layered.get_frame_texture(animation,i) != null)
 var state = root.get_node("GameState")
 root.get_node("SaveSys").reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 for foe in get_nodes_in_group("enemies"): foe.set_physics_process(false)
 # Find a real ticket/seed where weapon, armor and relic all drop together.
 game.spawn_enemy("hunter",Vector2(55,665),false)
 var enemy = get_nodes_in_group("enemies").back()
 enemy.set_physics_process(false)
 var found := false
 for i in 20000:
  if not loot.roll(i,game.room_index,enemy.loot_ticket*4,false).is_empty() and not loot.monster_weapon(i,game.room_index,enemy.loot_ticket,"hunter").is_empty() and not loot.monster_armor(i,game.room_index,enemy.loot_ticket,"hunter").is_empty():
   state.run_seed = i
   found = true
   break
 assert(found)
 enemy.take_damage(10000,game.player,{})
 var drops: Array = []
 for child in game.world.get_children():
  if child.get_script() == load("res://scripts/loot/loot_drop.gd"): drops.append(child)
 assert(drops.size() == 3)
 var mantle_drop = null
 for a in drops:
  for b in drops:
   if a != b: assert(a.position.distance_to(b.position) >= 40.0)
  assert(a.position.x >= 55 and a.position.x <= 1225 and a.position.y >= 55 and a.position.y <= 665)
  if a.item.get("armor","") == "hunter_mantle": mantle_drop = a
 assert(mantle_drop != null)
 game.player.global_position = mantle_drop.global_position
 assert(game.nearest_loot() == mantle_drop and game.pickup_loot(mantle_drop))
 for drop in drops:
  if drop != mantle_drop:
   game.player.global_position = drop.global_position
   assert(game.nearest_loot() == drop and game.pickup_loot(drop))
 assert(state.loot_bag.size() == 3)
 var p = game.player
 p.global_position = Vector2(640,360)
 p.velocity = Vector2.ZERO
 Input.action_press("move_left")
 for i in 24: await physics_frame
 var baseline: float = p.velocity.length()
 Input.action_release("move_left")
 var base_crit: float = state.stats.crit
 game.show_inventory()
 game.equip_loot(0)
 assert(p.visual_armor_id == "hunter_mantle" and p.anim.sprite_frames == layered)
 assert(is_equal_approx(state.stats.crit,base_crit+0.04) and is_equal_approx(state.stats.speed_mult,1.08))
 assert(game.recorder.events.back()[2].id == "hunter_mantle")
 game.close_inventory()
 p.global_position = Vector2(640,360)
 p.velocity = Vector2.ZERO
 Input.action_press("move_left")
 for i in 24: await physics_frame
 var speed: float = p.velocity.length()
 Input.action_release("move_left")
 assert(absf(baseline-175.0) < 0.1 and absf(speed-189.0) < 0.1)
 for path in ["res://scripts/echo/echo_ghost.gd","res://scripts/bosses/mirror_echo.gd"]:
  var ghost = load(path).new()
  ghost.setup(game.recorder,0,Vector2.ZERO,state.stats)
  game.world.add_child(ghost)
  ghost.set_physics_process(false)
  ghost._fire_event(0,[0,"armor",{"id":"hunter_mantle"}])
  assert(ghost.visual_armor_id == "hunter_mantle" and ghost.anim.sprite_frames == layered)
  ghost.queue_free()
 game.show_inventory()
 game.equip_loot(0)
 assert(p.visual_armor_id == "" and is_equal_approx(state.stats.crit,base_crit))
 print("PASS Hunter mantle drops ", count, "/1000; edge triple scatter, stats, movement, sprites and both Echo types")
 game.close_inventory()
 game.queue_free()
 await process_frame
 quit(0)
