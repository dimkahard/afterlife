extends SceneTree
## Isolated UI only: no run completion, save mutation or final-room routing.
var selected := []
var returned := 0
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var settings = root.get_node("Settings")
 var before: Dictionary = save.data.duplicate(true)
 for language in ["ru","en"]:
  settings.language = language
  for ending in ["throne","release"]:
   var layer := CanvasLayer.new()
   root.add_child(layer)
   var screen = load("res://scripts/ui/ending_screen_25d.gd").new()
   layer.add_child(screen)
   await process_frame
   assert(screen.is_visible_in_tree() and screen.chosen == "")
   selected.clear()
   returned = 0
   screen.ending_chosen.connect(func(id): selected.append(id))
   screen.return_to_title.connect(func(): returned += 1)
   var buttons: Array = screen._content.get_children().filter(func(c): return c is Button)
   assert(buttons.size() == 2)
   # A rejected persistence attempt must keep the choice screen intact.
   screen.commit_choice = func(_id): return false
   buttons[0].pressed.emit()
   assert(selected.is_empty() and screen.chosen == "")
   screen.commit_choice = Callable()
   assert(buttons[0].text == ("ЗАНЯТЬ ТРОН" if language == "ru" else "TAKE THE THRONE"))
   buttons[0 if ending == "throne" else 1].pressed.emit()
   assert(selected == [ending] and screen.chosen == ending)
   screen._choose("release" if ending == "throne" else "throne")
   assert(selected == [ending])
   buttons = screen._content.get_children().filter(func(c): return c is Button)
   assert(buttons.size() == 1)
   buttons[0].pressed.emit()
   assert(returned == 1 and save.data == before)
   layer.queue_free()
   await process_frame
   var restored_layer := CanvasLayer.new()
   root.add_child(restored_layer)
   var restored = load("res://scripts/ui/ending_screen_25d.gd").new()
   restored_layer.add_child(restored)
   await process_frame
   assert(not restored.restore_ending("invalid"))
   assert(restored.restore_ending(ending) and restored.chosen == ending)
   assert(not restored.restore_ending(ending))
   assert(restored._content.get_children().filter(func(c): return c is Button).size() == 1)
   restored_layer.queue_free()
   await process_frame
 print("PASS isolated bilingual ending UI: both choices, no double selection, return signal and no save changes")
 quit()
