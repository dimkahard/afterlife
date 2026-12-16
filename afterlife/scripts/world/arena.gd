extends Node2D
var theme := "catacombs"
var variant := 0
var floor_textures: Array[Texture2D] = []
var wall_tex: Texture2D
var torch: Texture2D
var props: Array[Texture2D] = []
func _ready() -> void:
	z_index = -10
	for i in range(6): floor_textures.append(load("res://assets/tiles/%s_stone%d.png" % [theme, i]))
	wall_tex = load("res://assets/tiles/%s_wall.png" % theme)
	torch = load("res://assets/tiles/torch.png")
	for prop_name in ["bones", "pillar", "candle", "statue"]:
		props.append(load("res://assets/tiles/%s.png" % prop_name))
	queue_redraw()
	# Collision and room origin remain identical for saved Echo recordings.
	for rect in [Rect2(0,0,1280,32), Rect2(0,688,1280,32), Rect2(0,0,32,720), Rect2(1248,0,32,720)]:
		var wall := StaticBody2D.new()
		wall.collision_layer = 1
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		col.shape = shape
		col.position = rect.get_center()
		wall.add_child(col)
		add_child(wall)
func _draw() -> void:
	if floor_textures.size() != 6 or wall_tex == null: return
	for x in range(20):
		for y in range(12):
			var variation := posmod(x * 173 + y * 47 + x * y * 7 + variant * 31, 19)
			var index := variation % 6
			draw_texture_rect(floor_textures[index], Rect2(x * 64, y * 64, 64, 64), false)
	# Irregular worn flagstones and scattered cracks break up the repeated tiles.
	# Visual decoration only: no change to the fixed collision geometry.
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210 + variant * 73
	for i in 42:
		var x := float(rng.randi_range(80,1190))
		var y := float(rng.randi_range(95,630))
		var size_ := Vector2(float(rng.randi_range(16,42)),float(rng.randi_range(6,15)))
		draw_rect(Rect2(Vector2(x,y),size_),Color(0.018,0.016,0.024,rng.randf_range(0.08,0.20)))
		if i % 3 == 0:
			var crack := PackedVector2Array([Vector2(x,y),Vector2(x+5,y+3),Vector2(x+3,y+7),Vector2(x+10,y+12)])
			draw_polyline(crack,Color(0.05,0.04,0.055,0.32),1.0)
	_draw_theme_details()
	# Sunken, non-colliding architectural lines preserve gameplay geometry.
	var rim := Color(0.09,0.08,0.10,0.50)
	var edge := Color(0.66,0.58,0.49,0.22)
	for r in [Rect2(48,48,1184,624), Rect2(58,58,1164,604)]:
		draw_rect(r,rim,false,4.0)
		draw_rect(r.grow(-3),edge,false,1.0)
	# Faint pointed-arch reliefs run along the arena edges, outside combat focus.
	var arch_color := Color(0.64,0.55,0.44,0.22)
	for x in [150.0, 350.0, 550.0, 750.0, 950.0, 1150.0]:
		var arch := PackedVector2Array([Vector2(x-42,79),Vector2(x-42,61),Vector2(x,40),Vector2(x+42,61),Vector2(x+42,79)])
		draw_polyline(arch,arch_color,2.0)
		var lower := PackedVector2Array([Vector2(x-42,641),Vector2(x-42,659),Vector2(x,680),Vector2(x+42,659),Vector2(x+42,641)])
		draw_polyline(lower,arch_color,2.0)
	var center := Vector2(640,360)
	var ritual := Color(0.73,0.64,0.52,0.12)
	draw_arc(center,160,0,TAU,96,ritual,2.0)
	draw_arc(center,148,0,TAU,96,ritual,1.0)
	for i in 16:
		var angle := TAU * i / 16.0
		var direction := Vector2.from_angle(angle)
		draw_line(center + direction * 150,center + direction * 158,ritual,2)
	for x in range(40):
		for y in [0,22]: draw_texture_rect(wall_tex,Rect2(x*32,y*32,32,32),false)
	for y in range(1,22):
		for x in [0,39]: draw_texture_rect(wall_tex,Rect2(x*32,y*32,32,32),false)
	for p in [Vector2(100,100), Vector2(1180,100), Vector2(100,610), Vector2(1180,610)]:
		draw_circle(p + Vector2(16,16), 38, Color(1.0,0.48,0.18,0.055))
		draw_texture_rect(torch, Rect2(p, Vector2(32,32)), false)
	var positions := [Vector2(210,150), Vector2(520,130), Vector2(860,150), Vector2(1070,170), Vector2(310,540), Vector2(620,565), Vector2(940,530), Vector2(1110,560)]
	for i in range(positions.size()):
		var tex: Texture2D = props[(i + variant) % props.size()]
		draw_texture_rect(tex, Rect2(positions[i], Vector2(30,30)), false, Color(0.7,0.7,0.75,0.8))

func _draw_theme_details() -> void:
	# Distinct, subtle floor inlays: cosmetic only and deliberately below telegraphs.
	var c := Vector2(640,360)
	match theme:
		"catacombs":
			var dark := Color(0.075,0.07,0.08,0.48)
			var bone := Color(0.64,0.58,0.48,0.18)
			for p in [Vector2(315,170),Vector2(955,170),Vector2(315,550),Vector2(955,550)]:
				draw_rect(Rect2(p-Vector2(48,27),Vector2(96,54)),dark)
				draw_rect(Rect2(p-Vector2(43,22),Vector2(86,44)),bone,false,1.0)
				draw_line(p-Vector2(24,0),p+Vector2(24,0),bone,2.0)
				draw_line(p-Vector2(0,14),p+Vector2(0,14),bone,2.0)
		"temple":
			var jade := Color(0.39,0.70,0.65,0.20)
			var stone := Color(0.055,0.10,0.10,0.32)
			for p in [Vector2(310,185),Vector2(970,185),Vector2(310,535),Vector2(970,535)]:
				var diamond := PackedVector2Array([p+Vector2(0,-48),p+Vector2(48,0),p+Vector2(0,48),p+Vector2(-48,0),p+Vector2(0,-48)])
				draw_colored_polygon(PackedVector2Array([diamond[0],diamond[1],diamond[2],diamond[3]]),stone)
				draw_polyline(diamond,jade,2.0)
				draw_line(p-Vector2(16,0),p+Vector2(16,0),jade,2.0)
				draw_line(p-Vector2(0,16),p+Vector2(0,16),jade,2.0)
		"abyss":
			var shadow := Color(0.055,0.025,0.09,0.46)
			var violet := Color(0.65,0.40,0.9,0.24)
			for p in [Vector2(305,185),Vector2(975,185),Vector2(315,535),Vector2(965,535)]:
				var shard := PackedVector2Array([p+Vector2(-65,-8),p+Vector2(-30,-18),p+Vector2(-5,-5),p+Vector2(28,-22),p+Vector2(68,-6),p+Vector2(22,0),p+Vector2(5,18),p+Vector2(-28,5)])
				draw_colored_polygon(shard,shadow)
				draw_polyline(PackedVector2Array([p+Vector2(-64,-8),p+Vector2(-30,-12),p+Vector2(-4,2),p+Vector2(27,-15),p+Vector2(68,-6)]),violet,2.0)
				draw_line(p+Vector2(-4,2),p+Vector2(4,16),violet,1.0)
		"citadel":
			var carpet := Color(0.25,0.055,0.07,0.32)
			var seam := Color(0.77,0.57,0.36,0.28)
			draw_colored_polygon(PackedVector2Array([Vector2(580,56),Vector2(700,56),Vector2(700,664),Vector2(580,664)]),carpet)
			draw_line(Vector2(592,60),Vector2(592,660),seam,2.0)
			draw_line(Vector2(688,60),Vector2(688,660),seam,2.0)
			for y in [135,245,475,585]:
				var p := Vector2(c.x,y)
				draw_polyline(PackedVector2Array([p+Vector2(0,-22),p+Vector2(20,0),p+Vector2(0,22),p+Vector2(-20,0),p+Vector2(0,-22)]),seam,2.0)
