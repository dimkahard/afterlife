extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d_boss()
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var p = game.player
 var boss = get_nodes_in_group("bosses")[0]
 p.set_physics_process(false)
 boss.set_physics_process(false)
 p.global_position = Vector2(600,350)
 boss.global_position = Vector2(740,350)
 boss.target = p
 exp._sync_actors(0.01)
 var model = exp.proxies[boss.get_instance_id()].enemy_model
 assert(model.model.find_child("Hood iron crown band",true,false) != null)
 assert(model.model.find_child("Back plate raised rim",true,false) != null)
 var grip = model.model.find_child("WeaponPivot",true,false)
 var haft = grip.find_child("Axe long haft",true,false)
 assert(grip and haft and haft.get_parent() == grip)
 assert(grip.find_child("Axe grip wrap",true,false) != null)
 assert(grip.find_child("Axe forged cutting bevel",true,false) != null)
 for phase in [1,2,3]:
  if phase == 2: boss.take_damage(170,p,{})
  if phase == 3: boss.take_damage(170,p,{})
  assert(boss.phase == phase)
  model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
  for mark in model.phase_two_marks: assert(mark.visible == (phase >= 2))
  for mark in model.phase_three_marks: assert(mark.visible == (phase >= 3))
  for pattern in ["impact","sentence"]:
   boss.target = p
   boss._start_windup(pattern)
   var zone = null
   for n in game.world.get_children():
    if n.get_script() == load("res://scripts/enemies/danger_zone.gd") and not n.is_queued_for_deletion(): zone = n
   assert(is_instance_valid(zone) and zone.source == boss)
   zone.set_physics_process(false)
   boss.timer = boss.windup_total*0.38
   model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
   assert(model.right_arm.rotation.x < -2.20)
   # Hit occurs on the real windup/recovery boundary, not halfway into recovery.
   boss.timer = 0.000001
   model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
   var contact := [model.right_arm.rotation.x,model.left_arm.rotation.x,model.body.rotation.x,model.right_arm.rotation.z,model.body.rotation.y,grip.rotation.x,grip.rotation.z]
   assert(absf(contact[0]) < 0.005)
   boss._resolve_windup([p])
   model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
   var recovery := [model.right_arm.rotation.x,model.left_arm.rotation.x,model.body.rotation.x,model.right_arm.rotation.z,model.body.rotation.y,grip.rotation.x,grip.rotation.z]
   for i in contact.size(): assert(absf(contact[i]-recovery[i]) < 0.005)
   p.hp = p.max_hp
   p.hit_invuln = 0
   p.invuln = 0
   var hp: float = p.hp
   zone._physics_process(zone.delay+0.001)
   assert(zone.exploded and p.hp < hp)
   zone.queue_free()
   await process_frame
 # The single-handed sweep also joins its real damage boundary smoothly.
 p.global_position = boss.global_position + Vector2(-50,0)
 boss.target = p
 boss._start_windup("melee")
 boss.timer = boss.windup_total*0.48
 model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
 assert(model.right_arm.rotation.x < -1.40 and model.right_arm.rotation.z < -0.30 and model.body.rotation.y < -0.16)
 boss.timer = 0.000001
 model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
 var melee_contact := [model.right_arm.rotation.x,model.right_arm.rotation.z,model.body.rotation.y,grip.rotation.x,grip.rotation.z]
 p.hp = p.max_hp
 p.hit_invuln = 0
 p.invuln = 0
 var melee_hp: float = p.hp
 boss._resolve_windup([p])
 assert(p.hp < melee_hp)
 model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
 var melee_recover := [model.right_arm.rotation.x,model.right_arm.rotation.z,model.body.rotation.y,grip.rotation.x,grip.rotation.z]
 for i in melee_contact.size(): assert(absf(melee_contact[i]-melee_recover[i]) < 0.005)
 # Charge does not snap between states and keeps its committed direction.
 boss.target = p
 boss._start_windup("charge")
 boss.timer = 0.000001
 model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
 var pre := [model.right_arm.rotation.x,model.left_arm.rotation.x,model.body.rotation.x,model.left_knee.rotation.x]
 boss._resolve_windup([p])
 model.sync(boss,exp.to_3d(boss.global_position),0.0,exp.camera)
 var post := [model.right_arm.rotation.x,model.left_arm.rotation.x,model.body.rotation.x,model.left_knee.rotation.x]
 for i in pre.size(): assert(absf(pre[i]-post[i]) < 0.005)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS Executioner actual impact/sentence contact in three phases, charge transition and top-down phase details")
 quit()
