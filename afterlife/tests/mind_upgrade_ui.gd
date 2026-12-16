extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var settings = root.get_node("Settings")
 save.reset_all()
 save.data.meta.shards = 100
 settings.language = "ru"
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.show_upgrades()
 await process_frame
 var found: Button = null
 for node in main.ui.get_children():
  if node is Button and node.text.contains("РАЗУМ"):
   found = node
   break
 assert(found != null and found.text.contains("[0/5]"))
 found.pressed.emit()
 await process_frame
 assert(root.get_node("GameState").upgrade_level("mind") == 1 and save.data.meta.shards == 60)
 root.get_node("GameState").recompute_stats()
 assert(root.get_node("GameState").stats.max_mana == 87)
 main.queue_free()
 await process_frame
 print("PASS Russian Mind upgrade button buys real maximum mana")
 quit()
