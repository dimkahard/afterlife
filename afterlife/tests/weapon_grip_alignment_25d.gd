extends SceneTree
## Measures grip anchors on live visual proxies; not a full hitbox/3D clipping test.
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
 var player = game.player
 player.set_physics_process(false)
 for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
 exp._sync_actors(0)
 var hero = exp.proxies[player.get_instance_id()].model
 var rhand = hero.model.find_child("Right hand",true,false)
 var lhand = hero.model.find_child("Left hand",true,false)
 for weapon in ["broken_blade","reaper","twin_daggers","abyssal_staff","grave_sabre","hunter_fang"]:
  player.weapon_id = weapon
  for dir in 8:
   player.aim_angle = dir*TAU/8
   for pose in ["idle","windup","active","recover","dodge","parry"]:
    player.attacking = pose in ["windup","active","recover"]
    player.dodging = pose == "dodge"
    player.dodge_dir = Vector2.from_angle(player.aim_angle)
    player.dodge_timer = player.DODGE_DURATION*0.5
    player.state = player.S.PARRY if pose == "parry" else player.S.IDLE
    player.parry_angle = player.aim_angle
    player.parry_timer = player.PARRY_DURATION*0.5
    if player.attacking:
     player.attack_phase = pose
     player.attack_timer = float(player._wpn()[pose])*0.5
    hero.sync(player,exp.to_3d(player.global_position),0)
    assert(rhand.global_position.distance_to(hero.weapon_pivot.global_position) < 0.0001)
    assert(lhand.global_position.distance_to(hero.offhand.global_position) < 0.0001)
    assert(hero.right_arm.is_ancestor_of(hero.weapon_pivot) and hero.left_arm.is_ancestor_of(hero.offhand))
 # Check the seven visually armed enemy types that currently have 2.5D models.
 # The remaining enemies fight with claws or spells, not handheld weapons.
 for kind in ["lost","hunter","brute","cultist","executioner","hollow_knight","hollow_king"]:
  var enemy = load("res://scripts/enemies/fighter.gd").new()
  enemy.kind = kind
  enemy.boss = kind in ["executioner","hollow_knight","hollow_king"]
  game.world.add_child(enemy)
  enemy.set_physics_process(false)
  enemy.global_position = Vector2(650,350)
  enemy.target = player
  exp._sync_actors(0)
  var proxy = exp.proxies[enemy.get_instance_id()].enemy_model
  var grip = proxy.model.find_child("WeaponPivot",true,false)
  var hand_name: String = {"lost":"Gripping hand","hunter":"Right gripping hand","brute":"Right fist","cultist":"Right hand","executioner":"Right gauntlet","hollow_knight":"Right gauntlet","hollow_king":"Right gauntlet"}[kind]
  var hand = proxy.model.find_child(hand_name,true,false)
  assert(is_instance_valid(grip) and is_instance_valid(hand))
  for dir in 8:
   player.global_position = enemy.global_position + Vector2.from_angle(dir*TAU/8)*65
   enemy.target = player
   for attack in [false,true]:
    enemy.state = "chase"
    if attack:
     enemy._start_windup("melee")
     enemy.timer = enemy.windup_total*0.1
    proxy.sync(enemy,exp.to_3d(enemy.global_position),0,exp.camera)
    assert(grip.global_position.distance_to(hand.global_position) < 0.05)
  if kind == "hunter":
   var left = proxy.model.find_child("HunterOffhand",true,false)
   var left_hand = proxy.model.find_child("Left gripping hand",true,false)
   assert(left.global_position.distance_to(left_hand.global_position) < 0.001)
  enemy.queue_free()
  await process_frame
  exp._sync_actors(0)
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 print("PASS hero six weapons and seven armed enemy models: hand/grip alignment across 8 directions and combat poses")
 quit()
