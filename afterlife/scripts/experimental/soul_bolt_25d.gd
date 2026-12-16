extends Node3D
## Pure visual proxy for existing soul_bolt.gd: never deals damage or moves it.
static var meshes := {}
static var materials := {}
var core: MeshInstance3D
var flame: MeshInstance3D
var halo: MeshInstance3D
var allegiance := ""
var last_direction := Vector2.RIGHT

func _sphere() -> SphereMesh:
 if not meshes.has("sphere"):
  var shape := SphereMesh.new()
  shape.radius = 0.5
  shape.height = 1.0
  shape.radial_segments = 8
  shape.rings = 4
  meshes.sphere = shape
 return meshes.sphere

func _cone() -> CylinderMesh:
 if not meshes.has("cone"):
  var shape := CylinderMesh.new()
  shape.top_radius = 0.0
  shape.bottom_radius = 0.5
  shape.height = 1.0
  shape.radial_segments = 8
  meshes.cone = shape
 return meshes.cone

func _material(side: String, layer: String) -> StandardMaterial3D:
 var key := side+"_"+layer
 if materials.has(key): return materials[key]
 var base: Color = {"player":Color("e7ddaf"),"echo":Color("91d8ef"),"hostile":Color("ef7b60")}[side]
 var m := StandardMaterial3D.new()
 m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_color = base.lightened(0.35) if layer == "core" else base
 m.emission_enabled = true
 m.emission = base
 m.emission_energy_multiplier = 0.7
 if layer == "halo":
  m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
  m.albedo_color.a = 0.23
 m.cull_mode = BaseMaterial3D.CULL_DISABLED
 materials[key] = m
 return m

func _part(part_name: String, mesh_: Mesh, p: Vector3, s: Vector3) -> MeshInstance3D:
 var node := MeshInstance3D.new()
 node.name = part_name
 node.mesh = mesh_
 node.position = p
 node.scale = s
 node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(node)
 return node

func _ready() -> void:
 core = _part("Soul core",_sphere(),Vector3.ZERO,Vector3(0.20,0.20,0.28))
 flame = _part("Trailing shard",_cone(),Vector3(0,0,-0.24),Vector3(0.15,0.54,0.15))
 flame.rotation.x = -PI/2
 halo = _part("Outer aura",_sphere(),Vector3.ZERO,Vector3(0.33,0.33,0.40))

func sync(source, pos: Vector3) -> void:
 if not is_instance_valid(source): return
 position = pos
 if source.dir.length_squared() > 0.0001:
  last_direction = source.dir.normalized()
 rotation.y = atan2(last_direction.x,last_direction.y)
 var side := "hostile" if not source.from_player else ("echo" if source.from_echo else "player")
 if side != allegiance:
  allegiance = side
  core.material_override = _material(side,"core")
  flame.material_override = _material(side,"flame")
  halo.material_override = _material(side,"halo")
