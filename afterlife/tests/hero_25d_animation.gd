extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var player = exp.game.player
 player.set_physics_process(false)
 exp.set_process(false)
 exp._sync_actors(0.01)
 var proxy: Dictionary = exp.proxies[player.get_instance_id()]
 assert(proxy.has("model") and not proxy.has("body"))
 var hero = proxy.model
 assert(hero.model and hero.body and hero.left_leg and hero.right_arm)
 for id in ["broken_blade","reaper","twin_daggers","abyssal_staff"]:
  player.weapon_id = id
  hero.sync(player,exp.to_3d(player.global_position),0.01)
  var expected = {"broken_blade":"blade","reaper":"scythe","twin_daggers":"daggers","abyssal_staff":"staff"}[id]
  for key in hero.weapons: assert(hero.weapons[key].visible == (key == expected))
  assert(hero.offhand.visible == (id == "twin_daggers"))
 player.weapon_id = "broken_blade"
 player.state = player.S.RUN
 player.velocity = Vector2(100,0)
 hero.sync(player,Vector3.ZERO,0.0)
 hero.sync(player,Vector3.ZERO,0.1)
 assert(hero.animation_state == "run" and absf(hero.left_leg.rotation.x) > 0.1)
 assert(is_equal_approx(hero.left_leg.rotation.x, -hero.right_leg.rotation.x))
 player._try_light()
 player.attack_phase = "windup"
 player.attack_timer = 0.01
 hero.sync(player,Vector3.ZERO,0.01)
 var windup: float = hero.right_arm.rotation.x
 player.attack_phase = "active"
 player.attack_timer = float(player._wpn().active)
 hero.sync(player,Vector3.ZERO,0.01)
 assert(hero.animation_state == "attack_active" and hero.right_arm.rotation.x > windup and hero.right_arm.rotation.x - windup < 0.3)
 player.attacking = false
 player.dodging = true
 player.state = player.S.DODGE
 player.dodge_timer = player.DODGE_DURATION * 0.5
 player.dodge_dir = Vector2.UP
 hero.sync(player,Vector3.ZERO,0.01)
 assert(hero.animation_state == "dodge" and is_equal_approx(hero.roll_pivot.rotation.x, PI))
 assert(hero.left_knee.rotation.x > 0.9 and hero.right_knee.rotation.x > 0.9)
 player.dodging = false
 player.state = player.S.CAST
 hero.sync(player,Vector3.ZERO,0.01)
 assert(hero.animation_state == "cast")
 player.state = player.S.HURT
 hero.sync(player,Vector3.ZERO,0.01)
 assert(hero.animation_state == "hurt")
 player.dead = true
 player.state = player.S.DEAD
 hero.sync(player,Vector3.ZERO,0.01)
 hero.sync(player,Vector3.ZERO,0.5)
 assert(hero.animation_state == "death" and hero.stance.rotation.x > 1.2)
 for key in hero.weapons: assert(not hero.weapons[key].visible)
 assert(not hero.offhand.visible)
 print("PASS 3D hero hierarchy, four weapons and idle/run/attack/dodge/cast/hurt/death poses")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
