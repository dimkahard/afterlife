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
 var player = exp.game.player
 player.set_physics_process(false)
 exp._sync_actors(0.0)
 var hero = exp.proxies[player.get_instance_id()].model
 var assets = {"blade":"Chipped longsword blade", "scythe":"Reaper crescent", "daggers":"Right fang tapered blade", "staff":"Staff soul crystal"}
 for key in assets:
  var part = hero.weapons[key].find_child(assets[key],true,false)
  assert(part is MeshInstance3D and part.mesh != null)
  assert(part.get_aabb().size.length() > 0.05)
 assert(hero.left_arm.is_ancestor_of(hero.offhand))
 assert(hero.offhand.find_child("Left fang tapered blade",true,false) is MeshInstance3D)
 for pair in [["broken_blade","blade"],["reaper","scythe"],["twin_daggers","daggers"],["abyssal_staff","staff"]]:
  player.weapon_id = pair[0]
  player.dead = false
  player.dodging = false
  player.attacking = true
  player.attack_phase = "active"
  player.attack_timer = float(player._wpn().active) * 0.5
  var damage: float = player.stats.damage
  var position: Vector2 = player.global_position
  hero.sync(player,exp.to_3d(position),0.01)
  for key in hero.weapons: assert(hero.weapons[key].visible == (key == pair[1]))
  assert(hero.offhand.visible == (pair[1] == "daggers"))
  assert(player.global_position == position and player.stats.damage == damage)
  if pair[1] == "daggers": assert(absf(hero.left_arm.rotation.x) > 0.1)
 player.weapon_id = "reaper"
 player.attacking = false
 for a in [0.0,PI/2.0,PI,-PI/2.0]:
  player.aim_angle = a
  hero.sync(player,exp.to_3d(player.global_position),0.01)
  assert(is_equal_approx(hero.weapon_pivot.rotation.y,-hero.rotation.y))
 player.dead = true
 hero.sync(player,exp.to_3d(player.global_position),0.01)
 assert(not hero.offhand.visible)
 for key in hero.weapons: assert(not hero.weapons[key].visible)
 print("PASS four distinct 3D weapon meshes, two-hand daggers, pose/visibility and unchanged combat state")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
