extends SceneTree
## Tests actual OS keyboard events against the standalone UI, not a finished run.
var chosen := ""
var returned := false
func _initialize(): call_deferred("run")
func run():
 root.get_node("Settings").language = "ru"
 var layer := CanvasLayer.new()
 root.add_child(layer)
 var screen = load("res://scripts/ui/ending_screen_25d.gd").new()
 layer.add_child(screen)
 screen.ending_chosen.connect(func(id): chosen = id)
 screen.return_to_title.connect(func(): returned = true)
 await process_frame
 print("READY_ENDING_CHOICE")
 var deadline := Time.get_ticks_msec()+12000
 while chosen == "" and Time.get_ticks_msec() < deadline: await process_frame
 if chosen != "release":
  print("FAIL_ENDING_CHOICE actual=",chosen)
  quit(1); return
 print("READY_ENDING_RETURN")
 deadline = Time.get_ticks_msec()+12000
 while not returned and Time.get_ticks_msec() < deadline: await process_frame
 if not returned:
  print("FAIL_ENDING_RETURN")
  quit(1); return
 print("PASS_ENDING_INPUT keyboard down, enter, epilogue and return")
 quit()
