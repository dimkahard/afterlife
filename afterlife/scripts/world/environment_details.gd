extends Node2D
## Non-colliding artwork beneath actors; all positions are fixed per room.
## Does not consume the gameplay RNG or change the arena/echo coordinates.
var theme := "catacombs"
var variant := 0
var art: Array[Texture2D] = []
const ART := {
	"catacombs": ["catacombs_ossuary", "catacombs_tomb", "catacombs_bones"],
	"temple": ["temple_window", "temple_shrine", "temple_mosaic"],
	"abyss": ["abyss_crystals", "abyss_rift", "abyss_monolith"],
	"citadel": ["citadel_banner", "citadel_crown", "citadel_candelabra"],
}
const POSITIONS := [Vector2(180,105), Vector2(520,104), Vector2(970,105), Vector2(175,580), Vector2(545,584), Vector2(974,580)]
const PATTERN := [0,1,2,2,0,1]
func _ready() -> void:
	z_index = -8
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var assets: Array = ART.get(theme,ART.catacombs)
	for filename in assets:
		art.append(load("res://assets/environment/%s.png" % filename))
	queue_redraw()

func _draw() -> void:
	if art.size() != 3: return
	for i in POSITIONS.size():
		var index := posmod(PATTERN[i] + variant,3)
		var p: Vector2 = POSITIONS[i]
		var extent := Vector2(86,86) if i % 3 == 0 else Vector2(76,76)
		# Anchor each decal in a subtle floor recess rather than a solid obstacle.
		var c := p + extent * 0.5
		draw_set_transform(c + Vector2(0,extent.y*0.28),0,Vector2(1,0.40))
		draw_circle(Vector2.ZERO,extent.x*0.42,Color(0.015,0.012,0.018,0.22))
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		draw_texture_rect(art[index],Rect2(p,extent),false,Color(0.75,0.73,0.71,0.70))
