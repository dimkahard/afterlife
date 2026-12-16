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
 var game = exp.game
 var bolts := []
 for i in 3:
  var bolt = load("res://scripts/player/soul_bolt.gd").new()
  bolt.from_player = i != 2
  bolt.from_echo = i == 1
  bolt.dir = [Vector2.RIGHT,Vector2.UP,Vector2.LEFT][i]
  game.world.add_child(bolt)
  bolt.set_physics_process(false)
  bolt.global_position = Vector2(400+i*50,350)
  bolts.append(bolt)
 var positions := [bolts[0].global_position, bolts[1].global_position, bolts[2].global_position]
 var life: float = bolts[0].life
 var rec := JSON.stringify(game.recorder.to_dict())
 seed(49235)
 var expected := randi()
 seed(49235)
 exp._sync_projectiles()
 assert(randi() == expected and JSON.stringify(game.recorder.to_dict()) == rec)
 assert(bolts[0].life == life and bolts[0].global_position == positions[0])
 var models := []
 for i in 3:
  var model = exp.effect_proxies[bolts[i].get_instance_id()]
  assert(model.get_script() == load("res://scripts/experimental/soul_bolt_25d.gd"))
  assert(model.position.distance_to(exp.to_3d(positions[i],0.35)) < 0.0001)
  assert(model.allegiance == ["player","echo","hostile"][i])
  assert(model.core.mesh == models[0].core.mesh if i > 0 else model.core.mesh != null)
  models.append(model)
 assert(absf(models[0].rotation.y-PI/2)<0.001 and absf(absf(models[1].rotation.y)-PI)<0.001)
 assert(models[0].core.material_override != models[1].core.material_override)
 assert(models[2].core.material_override.albedo_color.r > models[2].core.material_override.albedo_color.b)
 bolts[0].global_position += Vector2(23,17)
 bolts[0].dir = Vector2.DOWN
 exp._sync_projectiles()
 assert(models[0].position.distance_to(exp.to_3d(bolts[0].global_position,0.35)) < 0.0001)
 assert(absf(models[0].rotation.y) < 0.001)
 var id: int = bolts[0].get_instance_id()
 bolts[0].queue_free()
 await process_frame
 exp._sync_projectiles()
 assert(not exp.effect_proxies.has(id) and models[0].is_queued_for_deletion())
 print("PASS 3D bolt allegiance, pose, shared resources, RNG/recording isolation, tracking and cleanup")
 main.close_experimental_25d()
 await process_frame
 main.queue_free()
 await process_frame
 quit(0)
