extends SceneTree
## Staged 2.5D sandbox; real combat cast, visible proxy and Echo event.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var before: Dictionary = save.data.duplicate(true)
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main._open_experimental_room(false)
 await process_frame
 var exp = main.experiment_25d
 exp.set_process(false)
 var game = exp.game
 var p = game.player
 p.set_physics_process(false)
 var state = root.get_node("GameState")
 state.abilities.e = "soul_drain"
 var enemies = get_nodes_in_group("enemies")
 assert(not enemies.is_empty())
 for e in enemies:
  e.set_physics_process(false)
  e.global_position = p.global_position+Vector2(300,0)
 var target = enemies[0]
 target.global_position = p.global_position+Vector2(70,0)
 exp._sync_actors(0)
 assert(exp.proxies.has(target.get_instance_id()))
 var hp_before: float = target.hp
 p.hp = 40
 var stamina: float = p.stamina
 var event_count: int = game.recorder.events.size()
 p._try_ability("e")
 assert(target.hp < hp_before and p.hp > 40 and p.stamina < stamina)
 assert(game.recorder.events.size() == event_count+1 and game.recorder.events.back()[2].id == "soul_drain")
 main.close_experimental_25d()
 await create_timer(.5).timeout
 assert(save.data == before and not save.writes_suspended)
 main.queue_free()
 await process_frame
 print("PASS Soul Drain cast in isolated 2.5D simulation, visible enemy proxy and recorded event; save restored")
 quit()
