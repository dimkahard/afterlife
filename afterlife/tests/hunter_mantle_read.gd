extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var state = root.get_node("GameState")
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 assert(game.has_checkpoint())
 game.continue_game()
 await process_frame
 assert(state.equipped_armor_index == 0 and game.player.visual_armor_id == "hunter_mantle")
 assert(game.recorder.events.any(func(e): return e[1] == "armor" and e[2].id == "hunter_mantle"))
 var echo = load("res://scripts/echo/echo_ghost.gd").new()
 echo.setup(game.recorder,0,Vector2.ZERO,state.stats)
 game.world.add_child(echo)
 echo.set_physics_process(false)
 for event in game.recorder.events:
  if event[1] == "armor": echo._fire_event(0,event)
 assert(echo.visual_armor_id == "hunter_mantle")
 print("PASS Hunter mantle appearance and Echo visual timeline restore from checkpoint")
 game.queue_free()
 await process_frame
 quit(0)
