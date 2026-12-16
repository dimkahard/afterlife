extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var source = load("res://scripts/experimental/treasure_chest_25d.gd")
 var visual = source.new()
 root.add_child(visual)
 await process_frame
 var origin := Vector3(1,0,2)
 visual.sync(origin,false,0.0)
 assert(visual.initialized and visual.visual_open == 0.0 and visual.lid.rotation.x == 0.0)
 var previous: float = visual.lid.rotation.x
 for i in 13:
  visual.sync(origin,true,0.05)
  assert(visual.lid.rotation.x <= previous + .00001)
  assert(visual.lid.rotation.x >= visual.OPEN_ANGLE - .00001)
  if i < 12: assert(visual.lid.rotation.x > visual.OPEN_ANGLE)
  previous = visual.lid.rotation.x
 assert(is_equal_approx(visual.lid.rotation.x,visual.OPEN_ANGLE))
 for i in 3: visual.sync(origin,true,1.0)
 assert(is_equal_approx(visual.lid.rotation.x,visual.OPEN_ANGLE))
 var restored = source.new()
 root.add_child(restored)
 await process_frame
 restored.sync(origin,true,0.0)
 assert(is_equal_approx(restored.lid.rotation.x,restored.OPEN_ANGLE))
 # A new closed room starts shut, negative dt does not advance it.
 var reset = source.new()
 root.add_child(reset)
 await process_frame
 reset.sync(origin,false,0)
 reset.sync(origin,true,-1.0)
 assert(reset.lid.rotation.x == 0.0)
 visual.queue_free()
 restored.queue_free()
 reset.queue_free()
 await process_frame
 print("PASS eased chest hinge animation, fixed duration and already-open restoration")
 quit()
