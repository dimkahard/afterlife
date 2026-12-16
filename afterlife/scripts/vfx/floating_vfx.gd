extends Node2D
## Floating VFX one-shots: spark, heal, puff, frost, blood, echo_ring, telegraph.

var kind := "spark"

var _t := 0.0

func _ready() -> void:
	z_index = 7
	var spr := Sprite2D.new()
	spr.name = "S"
	match kind:
		"spark":
			spr.texture = load("res://assets/vfx/spark0.png")
		"heal":
			spr.texture = load("res://assets/vfx/heal.png")
		"puff":
			spr.texture = load("res://assets/vfx/puff1.png")
		"frost":
			spr.texture = load("res://assets/vfx/frost.png")
		"blood":
			spr.texture = load("res://assets/vfx/blood.png")
		"echo_ring":
			spr.texture = load("res://assets/vfx/echo_ring.png")
		"shard":
			spr.texture = load("res://assets/vfx/shard.png")
		"telegraph":
			spr.texture = load("res://assets/vfx/telegraph_ring.png")
		_:
			spr.texture = load("res://assets/vfx/spark0.png")
	add_child(spr)
	var dur := 0.4
	match kind:
		"echo_ring": dur = 0.7
		"telegraph": dur = 0.5
		"blood": dur = 0.6
		"frost": dur = 0.5
	var tw := create_tween()
	tw.tween_property(spr, "modulate:a", 0.0, dur)
	tw.tween_callback(queue_free)
	if kind == "spark":
		spr.rotation = randf() * TAU
		spr.scale = Vector2.ONE * randf_range(0.8, 1.4)
	if kind == "echo_ring":
		spr.scale = Vector2(0.3, 0.3)
		var tw2 := create_tween()
		tw2.tween_property(spr, "scale", Vector2.ONE, dur * 0.8).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	_t += delta
	if kind == "shard":
		position.y += sin(_t * 6.0) * 0.3
	if kind == "spark": queue_redraw()

func _draw() -> void:
	if kind != "spark": return
	var t := clampf(_t / 0.4, 0.0, 1.0)
	var alpha := (1.0-t) * 0.75
	for i in 8:
		var angle := TAU * float(i) / 8.0 + 0.18
		var direction := Vector2.from_angle(angle)
		var inner := 6.0 + t * 15.0
		draw_line(direction * inner, direction * (inner + 4.0 + (1.0-t)*4.0), Color(1.0,0.77,0.42,alpha), 1.5)
