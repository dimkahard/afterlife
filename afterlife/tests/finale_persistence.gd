extends SceneTree
## Three independent processes, forced room-11 victory: not a full playthrough.
const Flow = preload("res://scripts/game/finale_flow.gd")
func _initialize(): call_deferred("run")
func run():
 var args := OS.get_cmdline_user_args()
 assert(args.size() == 2)
 var phase: String = args[0]
 var id: String = args[1]
 assert(id in ["throne","release"])
 var save = root.get_node("SaveSys")
 if phase == "prepare":
  save.reset_all()
  var main = load("res://scenes/main.tscn").instantiate()
  root.add_child(main)
  await process_frame
  main.confirm_new_game()
  var arena = main.experiment_25d
  arena.set_process(false)
  var game = arena.game
  game.player.set_physics_process(false)
  game.room_index = 11
  game.make_room()
  game.player.set_physics_process(false)
  var bosses = get_nodes_in_group("bosses")
  assert(bosses.size() == 1 and bosses[0].kind == "hollow_king")
  var king = bosses[0]
  king.set_physics_process(false)
  # A scripted victory intentionally does not exercise a whole boss fight.
  king.take_damage(king.hp+10000,game.player,{})
  await process_frame
  await process_frame
  assert(game.room_cleared and not game.pending_rewards.is_empty())
  assert(not Flow.prepare(save.data))
  game.choose_room_reward(game.pending_rewards[0])
  assert(save.data.run.room_index == 11 and save.data.run.cleared and save.data.run.pending_rewards.is_empty())
  assert(Flow.prepare(save.data))
  save.save_game()
  assert(save._read_json(save.SAVE_PATH).finale.phase == "choice")
  main.close_experimental_25d()
  main.queue_free()
  await process_frame
  print("PASS staged King victory and reward, durable pending choice")
 elif phase == "choose":
  assert(save.data.finale.phase == "choice" and save.data.run.room_index == 11)
  var prior_wins: int = save.data.meta.stats.wins
  var screen = load("res://scripts/ui/ending_screen_25d.gd").new()
  var layer := CanvasLayer.new()
  root.add_child(layer)
  layer.add_child(screen)
  await process_frame
  screen.commit_choice = func(choice):
   var previous: Dictionary = save.data
   var candidate := previous.duplicate(true)
   if not Flow.choose(candidate,choice): return false
   save.data = candidate
   if not save.save_game():
    save.data = previous
    return false
   var disk = save._read_json(save.SAVE_PATH)
   return disk is Dictionary and disk.get("finale",{}).get("ending","") == choice
  # Refuse the visual transition if saving is disabled; keep checkpoint in RAM.
  save.writes_suspended = true
  screen._choose(id)
  assert(screen.chosen == "" and save.data.finale.phase == "choice" and save.data.run is Dictionary)
  save.writes_suspended = false
  screen._choose(id)
  assert(screen.chosen == id and Flow.choose(save.data,id))
  assert(save._read_json(save.SAVE_PATH).finale.ending == id)
  layer.queue_free()
  await process_frame
  assert(save.data.meta.stats.wins == prior_wins+1 and save.data.run == null)
  print("PASS restarted process commits ",id," once and preserves epilogue")
 elif phase == "restore":
  assert(save.data.run == null and save.data.finale.phase == "epilogue" and save.data.finale.ending == id)
  assert(save.data.meta.stats.wins == 1 and save.data.meta.endings == [id])
  var layer := CanvasLayer.new()
  root.add_child(layer)
  var screen = load("res://scripts/ui/ending_screen_25d.gd").new()
  layer.add_child(screen)
  await process_frame
  assert(screen.restore_ending(id) and screen.chosen == id)
  assert(Flow.choose(save.data,id) and save.data.meta.stats.wins == 1)
  layer.queue_free()
  await process_frame
  assert(Flow.dismiss(save.data))
  save.save_game()
  assert(not save._read_json(save.SAVE_PATH).has("finale"))
  print("PASS fresh process restores ",id," and safely dismisses epilogue")
 elif phase == "verify":
  assert(save.data.run == null and not save.data.has("finale"))
  assert(save.data.meta.stats.wins == 1 and save.data.meta.endings == [id])
  print("PASS fresh process retains single victory and ending ",id)
 else:
  assert(false)
 quit()
