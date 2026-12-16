extends Node2D
## One brief, bounded cosmetic swing at the actual resolved attack moment.
## Does not affect damage, save data or gameplay random numbers.
var weapon_id := "broken_blade"
var aim := 0.0
var reach := 62.0
var arc := 1.0
var heavy := false
var allegiance := "player" # player, echo or hostile
var elapsed := 0.0
const DURATION := 0.22
const COLORS := {
	"broken_blade": Color(0.91,0.85,0.72,0.90),
	"grave_sabre": Color(0.65,0.91,0.80,0.90),
	"hunter_fang": Color(1.0,0.72,0.48,0.90),
	"reaper": Color(0.78,0.66,0.91,0.90),
	"twin_daggers": Color(0.80,0.94,0.89,0.90),
	"abyssal_staff": Color(0.45,0.78,1.0,0.90),
}
func _ready() -> void:
	z_index = 7
	add_to_group("weapon_trail")
	var active := get_tree().get_nodes_in_group("weapon_trail").filter(func(n): return not n.is_queued_for_deletion())
	while active.size() > 24: active.pop_front().queue_free()
func _process(dt: float) -> void:
	elapsed += dt
	if elapsed >= DURATION:
		queue_free()
		return
	queue_redraw()
func color() -> Color:
	if allegiance == "echo": return Color(0.52,0.82,1.0,0.80)
	if allegiance == "hostile": return Color(1.0,0.33,0.31,0.86)
	return COLORS.get(weapon_id,COLORS.broken_blade)
func progress() -> float:
	return clampf(elapsed / DURATION,0.0,1.0)
func visual_radius() -> float:
	return clampf(reach * 0.72, 22.0, 90.0)
func half_arc() -> float:
	return clampf(arc * 0.80, 0.35, 1.35)
func _draw() -> void:
	var t := progress()
	var c := color()
	var fade := (1.0-t)*c.a
	if weapon_id == "abyssal_staff":
		# A brief casting flare at the muzzle, never a fake melee hitbox.
		var center := Vector2.from_angle(aim)*25.0
		draw_arc(center,5.0+11.0*t,0,TAU,24,Color(c.r,c.g,c.b,fade),2.0)
		for i in 4:
			var ray := Vector2.from_angle(aim+float(i)*PI/2.0)
			draw_line(center+ray*7.0,center+ray*(12.0+8.0*t),Color(c.r,c.g,c.b,fade),1.4)
		return
	var radius := visual_radius()
	var width := (4.5 if heavy else 3.0) if weapon_id != "reaper" else (6.0 if heavy else 4.0)
	var half := half_arc()
	var end := lerpf(aim-half,aim+half,0.35+0.65*t)
	var start := maxf(aim-half,end-half*(0.65+0.35*(1.0-t)))
	var soft := Color(c.r,c.g,c.b,fade*0.23)
	var edge := Color(c.r,c.g,c.b,fade)
	draw_arc(Vector2.ZERO,radius,start,end,32,soft,width+4.0)
	draw_arc(Vector2.ZERO,radius,start,end,32,edge,width)
	draw_arc(Vector2.ZERO,radius-5.0,start+0.05,end,32,Color(1,1,1,fade*0.55),1.0)
	if weapon_id == "twin_daggers":
		# The second short sweep makes the weapon recognisable at a glance.
		draw_arc(Vector2.ZERO,radius*0.78,2.0*aim-end,2.0*aim-start,24,edge,2.5)
	elif weapon_id == "reaper":
		draw_arc(Vector2.ZERO,radius-9.0,start+0.18,end,28,Color(c.r,c.g,c.b,fade*0.45),2.0)
