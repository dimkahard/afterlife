extends Node2D
## Visual-only pickup. Its authoritative item and position live in main.gd.
var item: Dictionary = {}
var elapsed := 0.0
var burst := Vector2.ZERO
# A saved drop has already landed; do not replay a burst on continue.
var restored := false
# The chest opens briefly before the item becomes visible and collectible.
var visual_delay := 0.0
var pickup_delay := 0.0
var icon: Texture2D
var loot = preload("res://scripts/loot/loot_data.gd")
func _ready() -> void:
	z_index = 5
	if restored: elapsed = 1.0
	if loot.valid(item): icon = load(loot.icon_path(item))
func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()
func _draw() -> void:
	if not loot.valid(item): return
	var c: Color = loot.color(item)
	var pulse := 0.7 + 0.3 * sin(elapsed * 3.0)
	# A short rising burst settles onto a non-colliding ground marker.
	var progress := clampf(elapsed / 0.42,0.0,1.0)
	var lift := sin(progress * PI) * 28.0
	var flying := burst * (1.0 - progress)
	draw_circle(Vector2.ZERO,15,Color(c.r,c.g,c.b,0.09))
	draw_arc(Vector2.ZERO,12,0,TAU,24,Color(c.r,c.g,c.b,0.55),1.5)
	draw_line(Vector2(0,-4),Vector2(0,-35),Color(c.r,c.g,c.b,0.35*pulse*progress),3)
	if icon:
		var p := Vector2(-12,-33-lift+sin(elapsed*3.0)*2.0) + flying
		draw_texture_rect(icon,Rect2(p,Vector2(24,24)),false,c)
