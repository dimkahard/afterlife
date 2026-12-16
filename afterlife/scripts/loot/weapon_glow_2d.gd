extends Node2D
## Small cosmetic halo around the held icon, no new textures.
var icon: Texture2D
var rarity := "common"
var phase := 0.0
const COLORS := {"magic":Color("69b3e0"), "rare":Color("dbc075"), "legendary":Color("df8f55")}
func _ready() -> void:
 z_index = -1
 var mat := ShaderMaterial.new()
 mat.shader = preload("res://scripts/loot/weapon_glow_2d.gdshader")
 material = mat
func configure(texture: Texture2D, rarity_id: String) -> void:
 icon = texture
 rarity = rarity_id if COLORS.has(rarity_id) else "common"
 visible = icon != null and rarity != "common"
 queue_redraw()
func _process(delta: float) -> void:
 if not visible: return
 phase = fmod(phase + maxf(delta,0.0)*2.6,TAU)
 queue_redraw()
func _draw() -> void:
 if not visible or icon == null: return
 var color: Color = COLORS[rarity]
 var pulse := 0.8 + 0.2*sin(phase)
 var size := icon.get_size()
 var origin := -size/2.0
 # Layering the actual silhouette maintains its shape while hinting at bloom.
 for offset in [Vector2(-2,0),Vector2(2,0),Vector2(0,-2),Vector2(0,2),Vector2(-1,-1),Vector2(1,1)]:
  draw_texture(icon,origin+offset,Color(color.r,color.g,color.b,0.25*pulse))
