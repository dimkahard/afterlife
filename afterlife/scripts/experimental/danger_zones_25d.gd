extends MeshInstance3D
## Pure presentation of existing 2D danger zones. Hit detection, timing and
## radius remain owned by danger_zone.gd; no random numbers or physics here.
const SEGMENTS := 48
const TICKS := 12
const HEIGHT := 0.038 # above the ground, below the existing 0.05 line markers
var geometry := ImmediateMesh.new()
var material := StandardMaterial3D.new()
var visible_zones := 0

func _ready() -> void:
 name = "DangerZones3D"
 mesh = geometry
 material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 material.vertex_color_use_as_albedo = true
 material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 material.cull_mode = BaseMaterial3D.CULL_DISABLED
 material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
 material_override = material
 cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _triangle(a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
 geometry.surface_set_color(color)
 geometry.surface_add_vertex(a)
 geometry.surface_add_vertex(b)
 geometry.surface_add_vertex(c)

func rebuild(arena) -> void:
 visible_zones = 0
 geometry.clear_surfaces()
 geometry.surface_begin(Mesh.PRIMITIVE_TRIANGLES,material)
 if is_instance_valid(arena.game) and is_instance_valid(arena.game.world):
  for zone in arena.game.world.get_children():
   if zone.is_queued_for_deletion() or zone.get_script() != preload("res://scripts/enemies/danger_zone.gd") or zone.exploded: continue
   # Ignore invalidated sources even before a deferred free is processed.
   if zone.source != null and (not is_instance_valid(zone.source) or ("dead" in zone.source and zone.source.dead)): continue
   _add_zone(zone,arena)
   visible_zones += 1
 _triangle(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Color.TRANSPARENT)
 geometry.surface_end()

func _add_zone(zone, arena) -> void:
 var center: Vector2 = zone.global_position
 var radius: float = maxf(zone.radius,0.0)
 var progress: float = clampf(zone.elapsed/maxf(zone.delay,0.1),0.0,1.0)
 var c: Color = zone.warning_color
 var fill := Color(c.r,c.g,c.b,0.07+0.11*progress)
 var rim := Color(c.r,c.g,c.b,0.65)
 var tick := Color(c.r,c.g,c.b,0.60)
 var origin: Vector3 = arena.to_3d(center,HEIGHT)
 # The whole fill and rim are on or inside the real 2D hit radius.
 for i in SEGMENTS:
  var a := TAU*float(i)/SEGMENTS
  var b := TAU*float(i+1)/SEGMENTS
  var va := Vector2.from_angle(a)
  var vb := Vector2.from_angle(b)
  var outer_a: Vector3 = arena.to_3d(center+va*radius,HEIGHT)
  var outer_b: Vector3 = arena.to_3d(center+vb*radius,HEIGHT)
  _triangle(origin,outer_a,outer_b,fill)
  var inner: float = maxf(radius-2.0,0.0)
  var inner_a: Vector3 = arena.to_3d(center+va*inner,HEIGHT+0.001)
  var inner_b: Vector3 = arena.to_3d(center+vb*inner,HEIGHT+0.001)
  _triangle(inner_a,outer_a,outer_b,rim)
  _triangle(inner_a,outer_b,inner_b,rim)
 # Twelve short notches provide shape information beyond colour alone.
 for i in TICKS:
  var angle := TAU*float(i)/TICKS
  var dir := Vector2.from_angle(angle)
  var side := dir.orthogonal()
  var outer: Vector2 = center + dir*radius*0.97
  var inner: Vector2 = center + dir*radius*0.87
  var half_width: float = minf(1.2,radius*0.02)
  var p: Vector3 = arena.to_3d(outer-side*half_width,HEIGHT+0.002)
  var q: Vector3 = arena.to_3d(outer+side*half_width,HEIGHT+0.002)
  var r: Vector3 = arena.to_3d(inner+side*half_width,HEIGHT+0.002)
  var s: Vector3 = arena.to_3d(inner-side*half_width,HEIGHT+0.002)
  _triangle(p,q,r,tick)
  _triangle(p,r,s,tick)
