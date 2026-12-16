extends Control
## Lightweight decorative overlay: all interaction remains on the underlying button.
var rarity_color := Color("b8b5ad")
var occupied := false
var selected := false
var equipped := false
var hovered := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var w := size.x
	var h := size.y
	var points := PackedVector2Array([
		Vector2(9, h * 0.5), Vector2(17, 8), Vector2(w * 0.33, 8),
		Vector2(w * 0.37, 3), Vector2(w * 0.63, 3), Vector2(w * 0.67, 8),
		Vector2(w - 17, 8), Vector2(w - 9, h * 0.5),
		Vector2(w - 17, h - 8), Vector2(w * 0.67, h - 8),
		Vector2(w * 0.63, h - 3), Vector2(w * 0.37, h - 3),
		Vector2(w * 0.33, h - 8), Vector2(17, h - 8)])
	var fill := Color("17151b") if occupied else Color("0d0c11")
	if selected: fill = Color("29221e")
	elif hovered: fill = Color("211d20")
	draw_colored_polygon(points, fill)
	var edge := Color("5c4b38") if occupied else Color("594e45")
	if occupied: edge = edge.lerp(rarity_color, 0.45)
	if selected: edge = Color("f0d18a")
	elif hovered: edge = Color("c4a771")
	for i in points.size():
		draw_line(points[i], points[(i + 1) % points.size()], edge, 1.5 if selected else 1.0, true)
	# Inset rails and tiny diamond clasps keep empty spaces visibly intentional.
	var subdued := Color(edge, 0.42)
	draw_line(Vector2(22,15),Vector2(30,h * 0.5),subdued,1.0,true)
	draw_line(Vector2(30,h * 0.5),Vector2(22,h-15),subdued,1.0,true)
	draw_line(Vector2(w-22,15),Vector2(w-30,h * 0.5),subdued,1.0,true)
	draw_line(Vector2(w-30,h * 0.5),Vector2(w-22,h-15),subdued,1.0,true)
	if not occupied:
		var c := Vector2(w * 0.5,h * 0.5)
		draw_line(c + Vector2(0,-7), c + Vector2(0,7), subdued, 1.0)
		draw_line(c + Vector2(-7,0), c + Vector2(7,0), subdued, 1.0)
	else:
		# A rarity swatch remains visible even when the outer edge turns gold.
		draw_rect(Rect2(20,h-16,12,4),rarity_color)
	if occupied and equipped:
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.5, h-13), Vector2(w * 0.5+4,h-9), Vector2(w * 0.5,h-5), Vector2(w * 0.5-4,h-9)]), Color("e2c482"))
