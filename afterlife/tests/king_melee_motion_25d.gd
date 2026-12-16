extends SceneTree
## Staged visual timing and real state transition. No balance claims.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(true,11)
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var p = game.player
 p.set_physics_process(false)
 var boss = get_nodes_in_group("bosses")[0]
 boss.set_physics_process(false)
 boss.global_position = Vector2(640,360)
 exp._sync_actors(0)
 var model = exp.proxies[boss.get_instance_id()].enemy_model
 var blade = model.model.find_child("Regal greatblade",true,false)
 var hand = model.model.find_child("Right gauntlet",true,false)
 var max_step := 0.0
 var max_edge_step := 0.0
 var max_case := ""
 for direction in 8:
  var v := Vector2.from_angle(direction*TAU/8.0)
  for distance in [30.0,55.0,80.0,95.0]:
   p.global_position = boss.global_position+v*distance
   p.hp = p.max_hp
   p.invuln = 0
   p.hit_invuln = 0
   boss.target = p
   boss._start_windup("melee")
   var previous := Vector3.ZERO
   var previous_edge := Vector3.ZERO
   for frame in 49:
    boss.timer = boss.windup_total*(1.0-float(frame)/48.0)
    model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
    var tip: Vector3 = blade.to_global(Vector3(0,1.23,0))
    var edge_point: Vector3 = blade.to_global(Vector3(.10,.70,.045))
    if frame > 0: max_edge_step = maxf(max_edge_step,edge_point.distance_to(previous_edge))
    previous_edge = edge_point
    assert(hand.global_position.distance_to(model.sword_grip.global_position) < .001)
    if frame > 0 and tip.distance_to(previous) > max_step:
     max_step = tip.distance_to(previous)
     max_case = "windup dir=%d dist=%s frame=%d" % [direction,distance,frame]
    previous = tip
   boss._resolve_windup([p])
   model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
   assert(blade.to_global(Vector3(0,1.23,0)).distance_to(previous) < .001)
   assert(blade.to_global(Vector3(.10,.70,.045)).distance_to(previous_edge) < .001)
   for frame in range(1,49):
    boss.timer = boss.recover*(1.0-float(frame)/48.0)
    model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
    var tip: Vector3 = blade.to_global(Vector3(0,1.23,0))
    var edge_point: Vector3 = blade.to_global(Vector3(.10,.70,.045))
    max_edge_step = maxf(max_edge_step,edge_point.distance_to(previous_edge))
    previous_edge = edge_point
    if tip.distance_to(previous) > max_step:
     max_step = tip.distance_to(previous)
     max_case = "recover dir=%d dist=%s frame=%d" % [direction,distance,frame]
    previous = tip
 print("KING_MELEE max blade tip step per 1/48 phase = ",max_step," edge step=",max_edge_step," case=",max_case)
 assert(max_step < .43 and max_edge_step < .43)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS King continuous windup, physical hit transition and recovery, eight directions")
 quit()
