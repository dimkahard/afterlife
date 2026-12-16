extends SceneTree
## Test teardown while real delayed death/defeat/zone callbacks are pending.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.shards = 389
 save.save_game()
 var baseline: Dictionary = save.data.duplicate(true)
 var disk := FileAccess.get_file_as_string("user://save.json")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 for scenario in ["death","victory","both"]:
  main.open_experimental_25d_beast()
  await process_frame
  var exp = main.experiment_25d
  exp.set_process(false)
  var game = exp.game
  var player = game.player
  player.set_physics_process(false)
  var boss = get_nodes_in_group("bosses")[0]
  boss.set_physics_process(false)
  # Leave a real delayed zone behind when the sandbox is detached.
  boss.target = player
  boss._start_windup("leap")
  if scenario in ["victory","both"]: boss.take_damage(boss.hp+1,player,{})
  if scenario in ["death","both"]: player._die()
  main.close_experimental_25d()
  # Wait beyond Player._die's 1.6-second timer and boss cleanup delay.
  await create_timer(2.0).timeout
  assert(save.data == baseline and FileAccess.get_file_as_string("user://save.json") == disk and not save.writes_suspended)
  assert(main.mode == "menu")
 main.queue_free()
 await process_frame
 print("PASS sandbox isolation after immediate death, boss defeat, simultaneous death/defeat and delayed leap zones")
 quit()
