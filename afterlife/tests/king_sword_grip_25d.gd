extends SceneTree
## Visual grip geometry in staged poses, not a complete clipping/balance test.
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
 exp._sync_actors(0.0)
 var model = exp.proxies[boss.get_instance_id()].enemy_model
 var grip: Node3D = model.model.find_child("WeaponPivot",true,false)
 var handle: MeshInstance3D = model.model.find_child("Leather sword grip",true,false)
 var hand: MeshInstance3D = model.model.find_child("Right gauntlet",true,false)
 var blade: MeshInstance3D = model.model.find_child("Regal greatblade",true,false)
 assert(handle.get_parent() == grip and blade.get_parent() == grip and hand.get_parent() == grip.get_parent())
 var count := 0
 var max_offset := 0.0
 for phase in range(1,5):
  boss.phase = phase
  for direction in 8:
   var v := Vector2.from_angle(direction*TAU/8.0)
   p.global_position = boss.global_position+v*65.0
   boss.target = p
   boss.attack_point = p.global_position
   for pattern in ["melee","volley","crown","impact","requiem"]:
    boss.chosen_pattern = pattern
    for state in ["windup","recover"]:
     boss.state = state
     for fraction in [0.0,.25,.5,.75,1.0]:
      var duration: float = boss.windup_total if state == "windup" else boss.recover
      if state == "windup": boss.windup_total = .8
      duration = boss.windup_total if state == "windup" else boss.recover
      boss.timer = duration*(1.0-fraction)
      model.sync(boss,exp.to_3d(boss.global_position),0,exp.camera)
      var hand_in_handle: Vector3 = handle.to_local(hand.global_position)
      var offset: float = grip.global_position.distance_to(hand.global_position)
      max_offset = maxf(max_offset,offset)
      # Along the actual scaled tapered handle, not merely coincident pivots.
      assert(offset < .001 and absf(hand_in_handle.x) < .001 and absf(hand_in_handle.z) < .001)
      assert(hand_in_handle.y > -.49 and hand_in_handle.y < .49)
      assert(handle.visible and blade.visible and model.visible_phase == phase)
      if pattern == "melee" and state == "windup" and fraction == 1.0:
       # The earlier candidate stretched the hand far behind the shoulder.
       # In the committed strike it must not point away from the target.
       var shoulder: Vector3 = model.right_arm.global_position
       var hand_delta: Vector3 = hand.global_position-shoulder
       var forward := Vector2(hand_delta.x,hand_delta.z).dot(v)
       assert(forward > .005)
      count += 1
 assert(count == 1600)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS King grip: hand lies on actual handle axis in ",count," staged phase/attack/facing/timing poses; max anchor offset=",max_offset)
 quit()
