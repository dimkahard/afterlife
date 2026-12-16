extends SceneTree
## Physical input with a stationary enemy and isolated proxy; not a real fight.
var arena
var proxy
var player
func _initialize(): call_deferred("run")
func _process(delta: float) -> bool:
 if is_instance_valid(arena) and is_instance_valid(proxy) and is_instance_valid(player):
  var id: int = player.get_instance_id()
  if arena.proxies.has(id): arena.proxies[id].model.visible = false
  proxy.sync(player,arena.to_3d(player.global_position),delta)
 return false
func run():
 var settings = root.get_node("Settings")
 settings.reset_bindings()
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 arena = main.experiment_25d
 var game = arena.game
 player = game.player
 root.get_node("GameState").loot_bag = [{"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"}]
 game.show_inventory()
 game.equip_loot(0)
 game.close_inventory()
 player.global_position = Vector2(450,360)
 var enemy = get_nodes_in_group("enemies")[0]
 for other in get_nodes_in_group("enemies"):
  other.set_physics_process(false)
  if other != enemy: other.queue_free()
 enemy.global_position = Vector2(620,360)
 var hp: float = enemy.hp
 proxy = load("res://tests/skinned_hero_proxy_study.gd").new()
 arena.add_child(proxy)
 arena._mark_actor_visuals(proxy,true)
 print("READY_PROXY_RUN")
 var deadline = Time.get_ticks_msec()+10000
 while proxy.animation_state != "run" and Time.get_ticks_msec() < deadline: await process_frame
 if proxy.animation_state != "run":
  print("FAIL_PROXY_RUN")
  quit(1)
  return
 print("READY_PROXY_STOP")
 deadline = Time.get_ticks_msec()+10000
 while Input.is_action_pressed("move_right") and Time.get_ticks_msec() < deadline: await process_frame
 player.global_position = Vector2(565,360) # staging ensures weapon range
 for i in 5: await process_frame
 var aim: Vector2 = arena.camera.unproject_position(arena.to_3d(enemy.global_position))
 print("READY_PROXY_ATTACK ",int(aim.x)," ",int(aim.y))
 deadline = Time.get_ticks_msec()+10000
 var saw_attack := false
 while Time.get_ticks_msec() < deadline:
  if proxy.animation_state.begins_with("attack_"):
   saw_attack = true
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("res://skinned_hero_real_input_study.png")
  if saw_attack and enemy.hp < hp: break
  await process_frame
 if not saw_attack or enemy.hp >= hp:
  print("FAIL_PROXY_ATTACK state=",proxy.animation_state," hp=",enemy.hp)
  quit(1)
  return
 print("PASS_PROXY_LIVE physical movement and click drive isolated CC0 candidate animation and real enemy damage; target staged")
 proxy.queue_free()
 proxy = null
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 quit()
