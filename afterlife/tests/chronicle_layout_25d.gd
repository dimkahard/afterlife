extends SceneTree
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1280,720)
 var data = load("res://scripts/game/chronicle_entries.gd")
 var flags = {}
 data.unlock_through(flags,9)
 for language in ["ru","en"]:
  root.get_node("Settings").language = language
  var screen = load("res://scripts/ui/chronicle_screen.gd").new()
  screen.flags = flags
  root.add_child(screen)
  await process_frame
  for i in 4:
   screen.get_node("Entry%d" % i).pressed.emit()
   await process_frame
   var title: Label = screen.get_node("EntryTitle")
   var body: Label = screen.get_node("EntryBody")
   assert(not title.text.is_empty() and not body.text.is_empty())
   assert(title.get_minimum_size().x <= title.size.x)
   assert(body.get_line_count() <= body.get_visible_line_count())
  screen.queue_free()
  await process_frame
 print("PASS all four chronicle entries fit RU/EN at 1280x720")
 quit()
