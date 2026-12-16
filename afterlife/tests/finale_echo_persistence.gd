extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var echoes: Array = save.get_echoes("fixed_room_11")
 assert(echoes.size() == 5 and save.data.run == null and save.data.meta.stats.wins == 1)
 for echo in echoes:
  assert(echo.room == "fixed_room_11" and echo.geometry == "arena_1280x720_v1" and echo.s.size() == 2)
 print("PASS five compatible stored Echo recordings survive finale and a fresh process")
 quit()
