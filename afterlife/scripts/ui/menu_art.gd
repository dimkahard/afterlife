extends Control
## An original backdrop plus quiet deterministic particles and gold framing.
var backdrop: Texture2D
var age := 0.0
var ambient := true
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop = load("res://assets/ui/menu_citadel.jpg")
	set_process(ambient)
	queue_redraw()
func _process(delta: float) -> void:
	age += delta
	queue_redraw()
func _draw() -> void:
	if backdrop: draw_texture_rect(backdrop, Rect2(Vector2.ZERO, Vector2(1280,720)), false)
	# Darkens text side while retaining the artwork on the right.
	for i in 32:
		var x := float(i) * 25.0
		var alpha := maxf(0.0, 0.67 * (1.0 - float(i) / 32.0))
		draw_rect(Rect2(x,0,25,720), Color(0.015,0.014,0.026,alpha))
	draw_rect(Rect2(0,0,1280,720), Color(0.01,0.01,0.02,0.18))
	draw_line(Vector2(39,36), Vector2(1241,36), Color(0.69,0.56,0.38,0.42),1)
	draw_line(Vector2(39,684), Vector2(1241,684), Color(0.69,0.56,0.38,0.42),1)
	for p in [Vector2(39,36), Vector2(1241,36), Vector2(39,684), Vector2(1241,684)]:
		draw_circle(p, 2.0, Color(0.85,0.72,0.5,0.8))
	for i in 28:
		var x := fmod(float(i * 193 + 91) + sin(age * 0.22 + i)*12.0,1280.0)
		var y := fposmod(float(i * 131) - age * (3.0 + i % 4), 680.0) + 20.0
		draw_rect(Rect2(x,y,1.5,1.5),Color(0.75,0.70,0.56,0.13+0.12*sin(age*0.7+i)))
