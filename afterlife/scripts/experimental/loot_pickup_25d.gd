extends Node3D
## Non-interactive visual projection. The 2D LootDrop owns the item, pickup,
## final position and persistence; these effects never affect simulation RNG.
const Loot = preload("res://scripts/loot/loot_data.gd")
const FLIGHT_SECONDS := 0.72
const UNIT := 64.0
static var ring_mesh: TorusMesh
static var beam_mesh: QuadMesh
static var spark_mesh: QuadMesh
static var materials := {}
var source
var icon: Sprite3D
var halo: Sprite3D
var rarity_label: Label3D
var beam: MeshInstance3D
var ring: MeshInstance3D
var sparks: Array[MeshInstance3D] = []
var elapsed := 0.0
var origin_offset := Vector2.ZERO
var settled_on_load := false
var label_lane := 0

static func mat_for(rarity: String, billboard := false) -> StandardMaterial3D:
 var key := rarity + ("_beam" if billboard else "_ground")
 if materials.has(key): return materials[key]
 var col: Color = Loot.RARITIES[rarity].color
 var m := StandardMaterial3D.new()
 m.albedo_color = Color(col.r,col.g,col.b,0.55)
 m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 m.cull_mode = BaseMaterial3D.CULL_DISABLED
 m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
 if billboard: m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
 materials[key] = m
 return m

func setup(drop) -> void:
 source = drop
 var rarity: String = str(drop.item.rarity)
 origin_offset = drop.burst / UNIT
 settled_on_load = bool(drop.restored)
 elapsed = FLIGHT_SECONDS if settled_on_load else -maxf(0.0,float(drop.visual_delay))
 if ring_mesh == null:
  ring_mesh = TorusMesh.new()
  ring_mesh.inner_radius = 0.21
  ring_mesh.outer_radius = 0.24
  ring_mesh.rings = 24
  ring_mesh.ring_segments = 5
 if beam_mesh == null:
  beam_mesh = QuadMesh.new()
  beam_mesh.size = Vector2(0.035,0.90) # keep the intentionally thin rarity beam
 if spark_mesh == null:
  spark_mesh = QuadMesh.new()
  spark_mesh.size = Vector2(0.09,0.09)
 ring = MeshInstance3D.new()
 ring.name = "GroundRing"
 ring.mesh = ring_mesh
 ring.material_override = mat_for(rarity)
 ring.position.y = 0.035
 ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(ring)
 beam = MeshInstance3D.new()
 beam.name = "RarityBeam"
 beam.mesh = beam_mesh
 beam.material_override = mat_for(rarity,true)
 beam.position.y = 0.55
 beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(beam)
 halo = Sprite3D.new()
 halo.name = "RarityHalo"
 halo.texture = load("res://assets/ui/loot_halo_%s.png" % rarity)
 halo.modulate = Loot.color(drop.item)
 halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 halo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
 halo.pixel_size = 0.0085
 halo.shaded = false
 halo.double_sided = true
 halo.render_priority = -1
 add_child(halo)
 rarity_label = Label3D.new()
 rarity_label.name = "RarityLabel"
 rarity_label.font = load("res://assets/fonts/DejaVuSerif.ttf")
 rarity_label.font_size = 36
 rarity_label.pixel_size = 0.004
 rarity_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 rarity_label.modulate = Loot.color(drop.item)
 rarity_label.outline_modulate = Color(0.025,0.018,0.025,0.96)
 rarity_label.outline_size = 10
 rarity_label.no_depth_test = false
 add_child(rarity_label)
 icon = Sprite3D.new()
 icon.name = "ItemIcon"
 icon.texture = load(Loot.icon_path(drop.item))
 icon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
 icon.pixel_size = 0.012
 icon.shaded = false
 icon.double_sided = true
 add_child(icon)
 # Small, short-lived non-physical flecks; count is bounded per item.
 var count := 4 if rarity == "common" else (6 if rarity == "magic" else 8)
 for i in count:
  var spark := MeshInstance3D.new()
  spark.name = "BurstSpark%02d" % i
  spark.mesh = spark_mesh
  spark.material_override = mat_for(rarity,true)
  spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(spark)
  sparks.append(spark)
 _update_visual()

func sync(at: Vector3, dt: float) -> void:
 position = at
 elapsed += maxf(dt,0.0)
 _update_visual()

func _update_visual() -> void:
 var waiting := elapsed < 0.0
 var t := clampf(elapsed/FLIGHT_SECONDS,0.0,1.0)
 icon.visible = not waiting
 halo.visible = not waiting
 rarity_label.visible = not waiting and elapsed >= FLIGHT_SECONDS*0.70
 rarity_label.text = Loot.rarity_name(source.item,Settings.language == "ru")
 var travel := 1.0-pow(1.0-t,2.0)
 var arc := sin(PI*t)
 var ox := origin_offset.x*(1.0-travel)
 var oz := origin_offset.y*(1.0-travel)
 # Flight starts at the true source and lands at the authoritative pickup.
 # The rarity ray appears only at landing; it never widens.
 var initial_y := 0.42
 icon.position = Vector3(ox,lerpf(initial_y,0.78,t)+arc*1.05,oz)
 icon.scale = Vector3.ONE * lerpf(0.78,1.0,smoothstep(0.0,0.8,t))
 if t < 1.0:
  icon.rotation.z = sin(t*PI*2.0)*0.18*(1.0-t)
 else:
  icon.rotation.z = 0.0
  icon.position.y = 0.78+sin((elapsed-FLIGHT_SECONDS)*2.4)*0.045
 halo.position = icon.position
 rarity_label.position = icon.position + Vector3(0,0.31+0.20*float(label_lane),0)
 beam.visible = t >= 0.82
 ring.visible = t >= 0.78
 var land := smoothstep(0.78,1.0,t)
 ring.scale = Vector3(lerpf(0.55,1.0,land),1.0,lerpf(0.55,1.0,land))
 beam.scale.y = lerpf(0.12,1.0,smoothstep(0.82,1.0,t))
 for i in sparks.size():
  var spark := sparks[i]
  spark.visible = not waiting and t < 0.72 and not settled_on_load
  if not spark.visible: continue
  var angle := TAU * float(i)/float(sparks.size()) + 0.35
  var radius := 0.12 + 0.85*t
  spark.position = Vector3(origin_offset.x + cos(angle)*radius,0.30+sin(PI*t)*0.42,origin_offset.y + sin(angle)*radius)
  spark.scale = Vector3.ONE * maxf(0.05,1.0-t/0.72)
