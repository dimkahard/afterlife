extends Node2D
## Cosmetic lighting and dust. No collisions, no gameplay RNG or Echo changes.
var theme := "catacombs"
var variant := 0
var age := 0.0
var accumulator := 0.0
var glow: Texture2D
var motes: Array[Dictionary] = []
const TORCHES := [Vector2(116,116),Vector2(1196,116),Vector2(116,626),Vector2(1196,626)]
func _ready() -> void:
	z_index = -3
	glow = load("res://assets/vfx/lantern_glow.png")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7321 + variant * 83
	for i in 32:
		motes.append({"x":rng.randf_range(70,1210), "y":rng.randf_range(80,640), "speed":rng.randf_range(2.5,8.0), "phase":rng.randf_range(0,TAU), "size":rng.randf_range(1.0,2.4)})
func _process(delta: float) -> void:
	age += delta
	accumulator += delta
	if accumulator >= 0.08:
		accumulator = 0.0
		queue_redraw()
func _draw() -> void:
	if glow == null: return
	# Dim edge light shafts frame the action without tinting the combat centre.
	var beam_color := Color(0.82,0.70,0.56,0.035)
	if theme == "temple": beam_color = Color(0.60,0.83,0.79,0.045)
	elif theme == "abyss": beam_color = Color(0.65,0.51,0.87,0.035)
	elif theme == "citadel": beam_color = Color(0.90,0.58,0.42,0.035)
	for x in [200.0, 1010.0]:
		var beam := PackedVector2Array([Vector2(x-22,34),Vector2(x+22,34),Vector2(x+80,330),Vector2(x+16,330)])
		draw_colored_polygon(beam,beam_color)
	for i in TORCHES.size():
		var pulse := 0.82 + sin(age*3.0+i*2.7)*0.08 + sin(age*7.1+i)*0.035
		var size_ := 168.0 * pulse
		draw_texture_rect(glow,Rect2(TORCHES[i]-Vector2.ONE*size_/2,Vector2.ONE*size_),false,Color(1.0,0.65,0.30,0.28))
	var color := Color(0.82,0.71,0.54,0.33)
	if theme == "abyss": color = Color(0.62,0.51,0.86,0.38)
	elif theme == "temple": color = Color(0.59,0.78,0.76,0.32)
	elif theme == "citadel": color = Color(0.9,0.54,0.38,0.35)
	for mote in motes:
		var y := wrapf(float(mote.y)-age*float(mote.speed),75,650)
		var x := float(mote.x)+sin(age*0.6+float(mote.phase))*7.0
		var fade := 0.55 + 0.45*sin(age+float(mote.phase))
		draw_circle(Vector2(x,y),float(mote.size),Color(color.r,color.g,color.b,color.a*fade))
