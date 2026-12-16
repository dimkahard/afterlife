extends Control
## Visual guidance for threats outside the camera or behind the top HUD.
## It does not alter targeting, simulation, hit detection or Echo recording.
var indicators: Array[Dictionary] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func update_threats(camera: Camera3D, arena, sources: Array) -> void:
	indicators.clear()
	if not is_instance_valid(camera) or not is_instance_valid(arena):
		queue_redraw()
		return
	var dimensions: Vector2 = get_viewport_rect().size
	# Reserve top HUD and lower status strip; clamp gracefully for small views.
	var margin_x := minf(32.0, dimensions.x * 0.1)
	var top := minf(112.0, dimensions.y * 0.24)
	var bottom := minf(65.0, dimensions.y * 0.16)
	var safe := Rect2(Vector2(margin_x,top),Vector2(maxf(dimensions.x-2.0*margin_x,1.0),maxf(dimensions.y-top-bottom,1.0)))
	var center := safe.get_center()
	for enemy in sources:
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion() or not arena.simulation.is_ancestor_of(enemy): continue
		if enemy.dead: continue
		var screen: Vector2 = camera.unproject_position(arena.to_3d(enemy.global_position,0.45))
		if safe.has_point(screen): continue
		var direction := (screen-center).normalized()
		if direction.length_squared() < 0.001: continue
		var half := safe.size * 0.5
		var tx := half.x / absf(direction.x) if absf(direction.x) > 0.0001 else 1.0e10
		var ty := half.y / absf(direction.y) if absf(direction.y) > 0.0001 else 1.0e10
		var edge := center + direction * minf(tx,ty)
		var urgent: bool = enemy.state in ["windup", "dash"] if "state" in enemy else bool(enemy._swing_active) if "_swing_active" in enemy else false
		indicators.append({"position":edge,"direction":direction,"urgent":urgent})
	queue_redraw()

func _draw() -> void:
	for hint in indicators:
		var p: Vector2 = hint.position
		var d: Vector2 = hint.direction
		var n := d.orthogonal()
		var color := Color("ed6847") if hint.urgent else Color("beaa82")
		draw_colored_polygon(PackedVector2Array([p+d*5.0,p-d*7.0+n*4.5,p-d*7.0-n*4.5]),color)
		draw_line(p-d*8.0+n*5.0,p-d*8.0-n*5.0,Color(0.08,0.06,0.06,0.8),1.2,true)
