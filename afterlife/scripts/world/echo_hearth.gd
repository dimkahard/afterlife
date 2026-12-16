extends Node2D
## Decorative, non-colliding checkpoint. Authority is owned by main.gd.
var active := false
var used := false
var age := 0.0
var tick := 0.0
func _ready() -> void: z_index = -1
func _process(delta: float) -> void:
	age += delta
	tick += delta
	if tick >= 0.08:
		tick = 0.0
		queue_redraw()
func _draw() -> void:
	var rim := Color(0.68,0.61,0.48,0.9)
	var ember := Color(0.96,0.47,0.22,0.92) if active and not used else Color(0.23,0.28,0.31,0.8)
	draw_set_transform(Vector2(0,8),0,Vector2(1.0,0.42))
	draw_circle(Vector2.ZERO,36,Color(0.04,0.035,0.04,0.8))
	draw_arc(Vector2.ZERO,34,0,TAU,48,rim,2.0)
	draw_arc(Vector2.ZERO,27,0,TAU,48,Color(0.43,0.4,0.38,0.8),2.0)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	# A reliquary of ash and three upright shards, not a sword in a fire.
	draw_colored_polygon(PackedVector2Array([Vector2(-21,7),Vector2(-14,18),Vector2(14,18),Vector2(21,7)]),Color(0.22,0.20,0.22))
	draw_line(Vector2(-20,7),Vector2(20,7),rim,2.0)
	for shard in [PackedVector2Array([Vector2(-12,7),Vector2(-15,-12),Vector2(-7,-4)]),PackedVector2Array([Vector2(-3,7),Vector2(0,-23),Vector2(6,7)]),PackedVector2Array([Vector2(8,7),Vector2(15,-12),Vector2(13,8)])]:
		draw_colored_polygon(shard,Color(0.48,0.47,0.49,0.9))
	if active and not used:
		draw_circle(Vector2(0,-3),22,Color(1,0.34,0.10,0.05))
		var flicker := sin(age*8.0)*2.0
		draw_colored_polygon(PackedVector2Array([Vector2(-7,7),Vector2(-5,-5),Vector2(0,-15+flicker),Vector2(6,-4),Vector2(7,7)]),ember)
		draw_colored_polygon(PackedVector2Array([Vector2(-3,6),Vector2(0,-6+flicker),Vector2(4,6)]),Color(1,0.85,0.45,0.95))
		for i in 4:
			var y := -10.0 - fmod(age*12.0+i*9.0,38.0)
			var x := sin(age*2.0+i*2.0)*8.0
			draw_circle(Vector2(x,y),1.2,Color(1.0,0.6,0.3,0.65))
