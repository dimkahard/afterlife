extends SceneTree
class DummyEcho extends Node2D:
 var dead := false
 var dispersed := false
func _initialize(): call_deferred("run")
func angle_error(a: float,b: float) -> float:
 return absf(wrapf(a-b,-PI,PI))
func yaw(proxy, kind: String) -> float:
 return proxy.figure.rotation.y if kind == "wraith" else proxy.model.rotation.y
func check_yaw(proxy,kind: String, direction: Vector2) -> bool:
 var forward := Vector3(sin(yaw(proxy,kind)),0,cos(yaw(proxy,kind)))
 var wanted := Vector3(direction.x,0,direction.y).normalized()
 return forward.dot(wanted) > 0.9999
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 game.player.set_physics_process(false)
 for e in get_nodes_in_group("enemies"): e.queue_free()
 await process_frame
 var echo := DummyEcho.new()
 game.world.add_child(echo)
 var enemies: Array = []
 for kind in ["lost","hunter","wraith","brute","cultist","abomination","executioner","abyssal_beast","hollow_knight","hollow_king"]:
  var e = load("res://scripts/enemies/fighter.gd").new()
  e.kind = kind
  e.boss = kind in ["executioner","abyssal_beast","hollow_knight","hollow_king"]
  game.world.add_child(e)
  e.set_physics_process(false)
  e.global_position = Vector2(640,360)
  enemies.append(e)
 var rec := JSON.stringify(game.recorder.to_dict())
 seed(9817)
 var expected := randi()
 seed(9817)
 exp._sync_actors(0.01)
 assert(randi() == expected and JSON.stringify(game.recorder.to_dict()) == rec)
 echo.add_to_group("echoes")
 for e in enemies:
  var kind: String = e.kind
  var proxy = exp.proxies[e.get_instance_id()].enemy_model
  for i in 8:
   var d := Vector2.from_angle(float(i)*TAU/8.0)
   game.player.global_position = e.global_position + d*160
   echo.global_position = e.global_position - d*400
   e.state = "chase"
   e.target = game.player
   proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
   assert(check_yaw(proxy,kind,d), "54 kind="+kind+" state="+e.state+" dir="+str(d if e.state != "chase" else game.player.global_position-e.global_position)+" yaw="+str(yaw(proxy,kind)))
   # Null target before the first physics tick must use the AI's nearest target.
   e.target = null
   proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
   assert(check_yaw(proxy,kind,d), "58 kind="+kind+" state="+e.state+" dir="+str(d if e.state != "chase" else game.player.global_position-e.global_position)+" yaw="+str(yaw(proxy,kind)))
   # An Echo can be the genuine nearest target, rather than always the hero.
   echo.global_position = e.global_position - d*40
   proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
   assert(check_yaw(proxy,kind,-d), "62 kind="+kind+" state="+e.state+" dir="+str(d if e.state != "chase" else game.player.global_position-e.global_position)+" yaw="+str(yaw(proxy,kind)))
   echo.dispersed = true
   proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
   assert(check_yaw(proxy,kind,d), "65 kind="+kind+" state="+e.state+" dir="+str(d if e.state != "chase" else game.player.global_position-e.global_position)+" yaw="+str(yaw(proxy,kind)))
   echo.dispersed = false
   # Windup and recovery remain locked to the true attack point.
   e.attack_point = e.global_position + d*90
   e.chosen_pattern = "melee"
   e.target = echo
   for state in ["windup","recover"]:
    e.state = state
    e.timer = 0.2
    proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
    assert(check_yaw(proxy,kind,d), "74 kind="+kind+" state="+e.state+" dir="+str(d if e.state != "chase" else game.player.global_position-e.global_position)+" yaw="+str(yaw(proxy,kind)))
   # A dash must continue facing its committed travel vector.
   e.state = "dash"
   e.dash_direction = d
   e.chosen_pattern = "charge"
   proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
   assert(check_yaw(proxy,kind,d), "80 kind="+kind+" state="+e.state+" dir="+str(d if e.state != "chase" else game.player.global_position-e.global_position)+" yaw="+str(yaw(proxy,kind)))
   e.dead = true
   var previous: float = yaw(proxy,kind)
   e.target = game.player
   game.player.global_position = e.global_position-d*160
   proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
   assert(angle_error(yaw(proxy,kind),previous) < 0.0001)
   e.dead = false
  # Real AI chooses the nearest living entity; the renderer then follows it.
  e.state = "chase"
  e.stagger = 0.0
  e.global_position = Vector2(640,360)
  game.player.global_position = Vector2(900,360)
  echo.global_position = Vector2(480,360)
  e._physics_process(0.001)
  assert(e.target == echo)
  proxy.sync(e,exp.to_3d(e.global_position),0.01,exp.camera)
  assert(check_yaw(proxy,kind,echo.global_position-e.global_position), "97 kind="+kind+" state="+e.state+" dir="+str(echo.global_position-e.global_position)+" yaw="+str(yaw(proxy,kind)))
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS eight directions for six mobs and four bosses: initial target, Echo, locked attack, dash, death and live AI target")
 quit()
