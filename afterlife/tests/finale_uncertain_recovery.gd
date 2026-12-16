extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 # Verified backup contains the fully cleared checkpoint from before prepare.
 assert(save.data.run is Dictionary and save.data.run.room_index == 11 and save.data.run.cleared)
 assert(save.data.meta.stats.wins == 0)
 print("PASS fresh process recovers cleared checkpoint from backup after missing main")
 quit()
