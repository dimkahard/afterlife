extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 for e in get_nodes_in_group("enemies"):
  e.set_physics_process(false)
  e.queue_free()
 await process_frame
 var player = game.player
 player.set_physics_process(false)
 player.global_position = Vector2(500,350)
 var gs = root.get_node("GameState")
 gs.abilities.e = "ashen_nova"
 var inside = _enemy(game,"brute",Vector2(580,350),player)
 var outside = _enemy(game,"brute",Vector2(630,350),player)
 var wraith = _enemy(game,"wraith",Vector2(500,415),player)
 wraith.state = "chase"
 wraith.age = 0.2
 var inside_hp: float = inside.hp
 var out_hp: float = outside.hp
 var wraith_hp: float = wraith.hp
 var stamina: float = player.stamina
 player._try_ability("e")
 assert(is_equal_approx(inside.hp,inside_hp-player.stats.damage*1.25))
 assert(outside.hp == out_hp and wraith.hp == wraith_hp)
 assert(is_equal_approx(player.stamina,stamina-30*player.stats.ability_cost_mult))
 assert(is_equal_approx(player.cooldowns.ashen_nova,9.0*(1.0-player.stats.cd_reduce)))
 var event: Array = []
 for ev in game.recorder.events:
  if ev[1] == "ability" and ev[2].id == "ashen_nova": event = ev
 assert(not event.is_empty())
 var ring = null
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/player/ashen_nova.gd"): ring = n
 assert(ring != null and ring.allegiance == "player" and ring.RADIUS == 110.0)
 ring.set_process(false)
 exp._draw_telegraphs()
 exp.combat_vfx_3d.rebuild(exp,exp.camera)
 assert(exp.combat_vfx_3d.nova_quads == 60)
 var vertices: PackedVector3Array = exp.marker_mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 assert(vertices.size() >= 192)
 var snap_hp: float = inside.hp
 ring._process(0.2)
 assert(inside.hp == snap_hp)
 var recorder = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":1.0,"s":[[0,500,350,0,"idle"]],"e":[event]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(recorder,0,Vector2.ZERO,gs.stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 echo.global_position = player.global_position
 echo._fire_event(0,event)
 assert(is_equal_approx(inside.hp,snap_hp-float(event[2].damage)*1.25*echo.dmg_mult))
 assert(wraith.hp == wraith_hp and outside.hp == out_hp)
 var echo_ring = null
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/player/ashen_nova.gd") and n.allegiance == "echo": echo_ring = n
 assert(echo_ring != null and echo_ring.tint().b > echo_ring.tint().r)
 var mirror = load("res://scripts/bosses/mirror_echo.gd").new()
 mirror.setup(recorder,0,Vector2.ZERO,gs.stats)
 game.world.add_child(mirror)
 mirror.set_physics_process(false)
 mirror.global_position = player.global_position+Vector2(20,0)
 player.invuln = 0
 var player_hp: float = player.hp
 mirror._fire_event(0,event)
 assert(player.hp < player_hp)
 var hostile_ring = null
 for n in game.world.get_children():
  if n.get_script() == load("res://scripts/player/ashen_nova.gd") and n.allegiance == "hostile": hostile_ring = n
 assert(hostile_ring != null and hostile_ring.tint().r > hostile_ring.tint().b)
 print("PASS Ashen Nova player, real radius/immunity, cost/cooldown, recording, ally/mirror replay and 3D rings")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)

func _enemy(game, kind: String, pos: Vector2, target):
 var enemy = load("res://scripts/enemies/fighter.gd").new()
 enemy.kind = kind
 game.world.add_child(enemy)
 enemy.set_physics_process(false)
 enemy.global_position = pos
 enemy.target = target
 return enemy
