extends Node2D
## Short-lived hit confirmation; visual only, never consumes gameplay RNG.
var tint := Color(1.0,0.78,0.48,0.95)
var direction := Vector2.RIGHT
var age := 0.0
const DURATION := 0.30
func _ready() -> void:
	z_index = 8
	add_to_group("impact_feedback")
	var active := get_tree().get_nodes_in_group("impact_feedback").filter(func(n): return not n.is_queued_for_deletion())
	while active.size() > 24:
		active.pop_front().queue_free()
func _process(delta: float) -> void:
	age += delta
	if age >= DURATION:
		queue_free()
		return
	queue_redraw()
func _draw() -> void:
	var t := clampf(age / DURATION,0.0,1.0)
	var alpha := (1.0-t) * tint.a
	var color := Color(tint.r,tint.g,tint.b,alpha)
	var dir := direction.normalized() if direction.length_squared() > 0.001 else Vector2.RIGHT
	var base := dir.angle()
	var distance := 7.0 + 13.0*t
	for i in 7:
		var a := base + TAU * float(i)/7.0
		var ray := Vector2.from_angle(a)
		draw_line(ray * distance,ray * (distance + 3.0 + 6.0*(1.0-t)),color,2.0 if i % 2 == 0 else 1.0)
	if t < 0.5:
		draw_arc(Vector2.ZERO,4.0 + 8.0*t,0,TAU,20,Color(tint.r,tint.g,tint.b,alpha*0.65),1.5)
