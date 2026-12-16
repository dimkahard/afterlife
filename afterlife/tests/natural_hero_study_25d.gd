extends SceneTree
## Study integration only: staged model and motion; not proof of art quality.
func _initialize(): call_deferred("run")
func run():
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var arena = main.experiment_25d
 arena.set_process(false)
 var player = arena.game.player
 player.set_physics_process(false)
 arena._sync_actors(0)
 var original = arena.proxies[player.get_instance_id()].model
 assert(original.model_scene.resource_path.ends_with("ashen_hero.glb"))
 assert(absf(original.base_body_height-.70)<.001)
 var study = load("res://scripts/experimental/hero_25d.gd").new()
 study.model_scene = load("res://assets/models/natural_hero_study.glb")
 arena.add_child(study)
 assert(absf(study.base_body_height-.78)<.001)
 assert(study.model.find_child("GEO-head_animation_realistic",true,false) != null)
 var tunic = study.model.find_child("Portrait fitted gambeson",true,false)
 assert(tunic is MeshInstance3D and tunic.mesh.surface_get_material(0).albedo_texture != null)
 var hand = study.model.find_child("Right hand",true,false)
 var left = study.model.find_child("Left hand",true,false)
 for weapon in ["broken_blade","reaper","twin_daggers","abyssal_staff","grave_sabre","hunter_fang"]:
  player.weapon_id = weapon
  for dir in 8:
   player.aim_angle = dir*TAU/8
   for pose in ["idle","windup","active","recover","dodge","parry"]:
    player.attacking = pose in ["windup","active","recover"]
    player.dodging = pose == "dodge"
    player.dodge_dir = Vector2.from_angle(player.aim_angle)
    player.dodge_timer = player.DODGE_DURATION*.5
    player.state = player.S.PARRY if pose == "parry" else player.S.IDLE
    player.parry_angle = player.aim_angle
    player.parry_timer = player.PARRY_DURATION*.5
    if player.attacking:
     player.attack_phase = pose
     player.attack_timer = float(player._wpn()[pose])*.5
    study.sync(player,arena.to_3d(player.global_position),0.0)
    assert(absf(study.body.position.y-study.base_body_height) < .05)
    assert(hand.global_position.distance_to(study.weapon_pivot.global_position) < .0001)
    assert(left.global_position.distance_to(study.offhand.global_position) < .0001)
 # Current original game model remains authoritative in the actual arena.
 assert(arena.proxies[player.get_instance_id()].model == original)
 study.queue_free()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS isolated study, original game model, six weapons, eight directions, six staged poses and hand anchors")
 quit()
