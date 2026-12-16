extends SceneTree
func _initialize(): call_deferred("run")
func first_mesh(node: Node) -> MeshInstance3D:
 if node is MeshInstance3D: return node
 for child in node.get_children():
  var result := first_mesh(child)
  if result: return result
 return null
func run():
 var settings = root.get_node("Settings")
 settings.blood_enabled = true
 settings.dismemberment_enabled = true
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 301
 save.save_game()
 var disk_before := FileAccess.get_file_as_string("user://save.json")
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
 var lost = load("res://scripts/enemies/fighter.gd").new()
 lost.kind = "lost"
 game.world.add_child(lost)
 lost.set_physics_process(false)
 lost.global_position = Vector2(535,350)
 lost.hp = 1.0
 exp._sync_actors(0.01)
 var model = exp.proxies[lost.get_instance_id()].enemy_model
 var actual_mesh := first_mesh(model.left_arm)
 assert(actual_mesh and actual_mesh.mesh and model.left_arm.visible)
 # Real heavy action -> active attack -> real lethal melee damage.
 player._try_heavy()
 assert(player.attacking and player.heavy_pending)
 player.attack_timer = 0.0001
 player._update_timers(0.001)
 assert(lost.dead and lost.dismembered)
 var recording_after_hit := JSON.stringify(game.recorder.to_dict())
 seed(87120)
 var expected := randi()
 seed(87120)
 exp._sync_actors(0.01)
 assert(randi() == expected and JSON.stringify(game.recorder.to_dict()) == recording_after_hit)
 assert(not model.left_arm.visible and is_instance_valid(model.detached_limb))
 var limb = model.detached_limb
 var copied := first_mesh(limb.visual)
 assert(copied and copied.mesh == actual_mesh.mesh)
 assert(not limb is PhysicsBody3D and get_nodes_in_group("detached_limb_25d").size() == 4)
 assert(model.detached_limbs.size() == 4)
 for original in [model.left_arm,model.right_arm,model.left_leg,model.right_leg]: assert(not original.visible)
 for piece in model.detached_limbs: assert(is_instance_valid(piece) and not piece is PhysicsBody3D)
 assert(is_instance_valid(model.dismember_sound) and model.dismember_sound.stream != null and model.dismember_sound.bus == "SFX" and model.dismember_sound.playing)
 var origin: Vector3 = limb.global_position
 limb._process(0.20)
 assert(limb.global_position.x > origin.x)
 # Parent actor/proxy can disappear; the limb is an independent effect.
 lost.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 assert(is_instance_valid(limb) and not limb.is_queued_for_deletion())
 limb._process(3.0)
 assert(limb.is_queued_for_deletion())
 # Non-cut attacks and different enemy types never detach geometry.
 var magic = load("res://scripts/enemies/fighter.gd").new()
 magic.kind = "lost"
 game.world.add_child(magic)
 magic.set_physics_process(false)
 magic.hp = 1.0
 magic.take_damage(10,player,{"heavy":true,"nova":true})
 assert(magic.dead and not magic.dismembered)
 var spectral = load("res://scripts/enemies/fighter.gd").new()
 spectral.kind = "wraith"
 game.world.add_child(spectral)
 spectral.set_physics_process(false)
 spectral.age = 1.5
 spectral.hp = 1.0
 spectral.take_damage(10,player,{"heavy":true,"dismember_cut":true})
 assert(spectral.dead and not spectral.dismembered)
 var boss = load("res://scripts/enemies/fighter.gd").new()
 boss.kind = "executioner"
 boss.boss = true
 game.world.add_child(boss)
 boss.set_physics_process(false)
 boss.hp = 1.0
 boss.take_damage(10,player,{"heavy":true,"dismember_cut":true})
 assert(boss.dead and not boss.dismembered)
 # Blood disabled before a qualifying kill means no dismemberment.
 settings.blood_enabled = false
 var clean = load("res://scripts/enemies/fighter.gd").new()
 clean.kind = "lost"
 game.world.add_child(clean)
 clean.set_physics_process(false)
 clean.hp = 1.0
 clean.take_damage(10,player,{"heavy":true,"dismember_cut":true})
 exp._sync_actors(0.01)
 var clean_model = exp.proxies[clean.get_instance_id()].enemy_model
 assert(clean.dead and not clean.dismembered and clean_model.left_arm.visible and not is_instance_valid(clean_model.detached_limb))
 settings.blood_enabled = true
 # The independent option also blocks a new effect, without disabling blood.
 settings.dismemberment_enabled = false
 var no_gore = load("res://scripts/enemies/fighter.gd").new()
 no_gore.kind = "lost"
 game.world.add_child(no_gore)
 no_gore.set_physics_process(false)
 no_gore.hp = 1
 no_gore.take_damage(10,player,{"heavy":true,"dismember_cut":true})
 exp._sync_actors(0.01)
 var no_gore_model = exp.proxies[no_gore.get_instance_id()].enemy_model
 assert(no_gore.dead and not no_gore.dismembered and no_gore_model.left_arm.visible and not is_instance_valid(no_gore_model.detached_limb))
 settings.dismemberment_enabled = true
 # A resolved heavy cut from a real friendly Echo can also sever Lost.
 var target = load("res://scripts/enemies/fighter.gd").new()
 target.kind = "lost"
 game.world.add_child(target)
 target.set_physics_process(false)
 target.global_position = Vector2(535,350)
 target.hp = 1.0
 var ev = [0.0,"attack",{"weapon":"reaper","aim":0.0,"heavy":true,"resolved":true,"resolved_damage":100.0,"actual_reach":80.0,"windup":0.2,"arc":1.2}]
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":1.0,"s":[[0,500,350,0,"idle"]],"e":[ev]})
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(rec,0,Vector2.ZERO,root.get_node("GameState").stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 echo.global_position = Vector2(500,350)
 echo._fire_event(0,ev)
 echo._swing_timer = 0.05
 echo._update_swing_hit()
 assert(target.dead and target.dismembered)
 exp._sync_actors(0.01)
 var target_model = exp.proxies[target.get_instance_id()].enemy_model
 assert(not target_model.left_arm.visible and is_instance_valid(target_model.detached_limb))
 # Turning blood off immediately hides an existing detached limb and restores
 # the unsevered source model while it is still present.
 settings.dismemberment_enabled = false
 exp._sync_actors(0.01)
 assert(target_model.left_arm.visible and target_model.detached_limb.is_queued_for_deletion())
 for original in [target_model.left_arm,target_model.right_arm,target_model.left_leg,target_model.right_leg]: assert(original.visible)
 for piece in target_model.detached_limbs: assert(piece.is_queued_for_deletion())
 assert(target_model.dismember_sound.is_queued_for_deletion())
 settings.dismemberment_enabled = true
 # Limit visual parts and share their geometry; they never create colliders.
 for i in 12:
  var part = load("res://scripts/experimental/detached_limb_25d.gd").new()
  exp.add_child(part)
  part.setup(clean_model.left_arm,Vector2.RIGHT)
 var parts = get_nodes_in_group("detached_limb_25d").filter(func(n): return not n.is_queued_for_deletion())
 assert(parts.size() == 8)
 for part in parts: assert(not part is PhysicsBody3D)
 main.close_experimental_25d()
 await process_frame
 assert(FileAccess.get_file_as_string("user://save.json") == disk_before and not save.writes_suspended)
 print("PASS Lost lethal heavy cut, actual shared limb, Echo, magic/boss exclusions, blood toggle, cap, expiry, RNG and save isolation")
 main.queue_free()
 await process_frame
 quit()
