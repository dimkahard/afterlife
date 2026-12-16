extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var snapshot := JSON.stringify(save.data)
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
 var all := []
 for kind in ["lost","hunter","wraith","brute","cultist","abomination"]:
  var enemy = load("res://scripts/enemies/fighter.gd").new()
  enemy.kind = kind
  game.world.add_child(enemy)
  enemy.set_physics_process(false)
  enemy.global_position = Vector2(260+100*all.size(),350)
  enemy.target = game.player
  all.append(enemy)
 var recording := JSON.stringify(game.recorder.to_dict())
 seed(73921)
 var expected := randi()
 seed(73921)
 exp._sync_actors(0.01)
 assert(randi() == expected and JSON.stringify(game.recorder.to_dict()) == recording)
 var models := []
 for enemy in all:
  var proxy: Dictionary = exp.proxies[enemy.get_instance_id()]
  assert(proxy.has("enemy_model") and not proxy.has("body"))
  assert(proxy.enemy_model.get_script().resource_path.ends_with("/"+enemy.kind+"_25d.gd"))
  assert(proxy.enemy_model.position.distance_to(exp.to_3d(enemy.global_position)) < 0.0001)
  models.append(proxy.enemy_model)
 for enemy in all: enemy.queue_free()
 await process_frame
 exp._sync_actors(0.01)
 for model in models: assert(model.is_queued_for_deletion())
 main.close_experimental_25d()
 await process_frame
 assert(JSON.stringify(save.data) == snapshot)
 print("PASS all six standard enemy kinds use 3D proxies with correct positions, cleanup and sandbox isolation")
 main.queue_free()
 await process_frame
 quit(0)
