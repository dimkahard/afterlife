extends SceneTree
func _initialize(): call_deferred("run")
func first_mesh(n: Node) -> MeshInstance3D:
 if n is MeshInstance3D: return n
 for child in n.get_children():
  var m := first_mesh(child)
  if m: return m
 return null
func run():
 var settings = root.get_node("Settings")
 settings.blood_enabled = true
 settings.dismemberment_enabled = true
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
 player.aim_angle = 0.0
 player.weapon_id = "broken_blade"
 player.stats.crit = 0.0
 var hunter = load("res://scripts/enemies/fighter.gd").new()
 hunter.kind = "hunter"
 game.world.add_child(hunter)
 hunter.set_physics_process(false)
 hunter.global_position = Vector2(535,350)
 hunter.hp = 1.0
 exp._sync_actors(0.01)
 var model = exp.proxies[hunter.get_instance_id()].enemy_model
 assert(model.get_script() == load("res://scripts/experimental/hunter_25d.gd"))
 var originals: Array = [model.left_arm,model.right_arm,model.left_leg,model.right_leg]
 var mesh_refs: Array = []
 for limb in originals: mesh_refs.append(first_mesh(limb).mesh)
 player._try_heavy()
 assert(player.attacking and player.heavy_pending)
 player.attack_timer = 0.0001
 player._update_timers(0.001)
 assert(hunter.dead and hunter.dismembered)
 seed(1313)
 var expected := randi()
 seed(1313)
 exp._sync_actors(0.01)
 assert(randi() == expected and model.detached_limbs.size() == 4)
 for i in 4:
  assert(not originals[i].visible)
  var limb = model.detached_limbs[i]
  assert(is_instance_valid(limb) and not limb is PhysicsBody3D and first_mesh(limb.visual).mesh == mesh_refs[i])
  limb.set_process(false)
  var start: Vector3 = limb.global_position
  limb._process(0.5)
  assert(limb.global_position.distance_to(start) > 0.2)
  limb._process(1.5)
  var pose: Vector3 = limb.visual.rotation
  limb._process(0.1)
  assert(limb.visual.rotation.distance_to(pose) < 0.03)
 assert(is_instance_valid(model.dismember_sound) and model.dismember_sound.playing)
 settings.blood_enabled = false
 exp._sync_actors(0.01)
 for limb in originals: assert(limb.visible)
 for limb in model.detached_limbs: assert(limb.is_queued_for_deletion())
 assert(model.dismember_sound.is_queued_for_deletion())
 settings.blood_enabled = true
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS Hunter real lethal cut, four original shared limbs, stopped rotation, sound, toggle and RNG")
 quit()
