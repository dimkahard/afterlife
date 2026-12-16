extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 save.data.meta.erase("story_flags")
 assert(save.save_game())
 save.load_game()
 assert(save.meta().story_flags is Dictionary and save.meta().story_flags.is_empty())
 var entries = load("res://scripts/game/chronicle_entries.gd")
 var flags: Dictionary = {"unrelated":true}
 entries.unlock_through(flags,9)
 assert(flags.unrelated and flags.size() == 5)
 for entry in entries.ENTRIES:
  assert(entries.is_unlocked(flags,entry))
 var before = flags.duplicate(true)
 entries.unlock_through(flags,0)
 assert(flags == before)
 flags["chronicle_temple"] = "true"
 assert(not entries.is_unlocked(flags,entries.ENTRIES[1]))
 print("PASS old saves get flags, monotone region unlock and strict boolean validation")
 quit()
