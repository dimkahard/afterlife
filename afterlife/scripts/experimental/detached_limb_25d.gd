extends Node3D
## Cosmetic detached copy of an actual model limb: no collision, damage or RNG.
## The source's mesh resources remain shared; the 2D fighter owns death and loot.
const LIFETIME := 2.8
const MAX_PARTS := 8
static var shared_stump_mesh: SphereMesh
static var shared_stump_material: StandardMaterial3D
var visual: Node3D
var origin := Vector3.ZERO
var direction := Vector2.RIGHT
var age := 0.0

func _ready() -> void:
 add_to_group("detached_limb_25d")
 var parts := get_tree().get_nodes_in_group("detached_limb_25d").filter(func(n): return not n.is_queued_for_deletion())
 while parts.size() > MAX_PARTS: parts.pop_front().queue_free()

func setup(source_limb: Node3D, push: Vector2) -> void:
 global_transform = source_limb.global_transform
 origin = global_position
 direction = push.normalized() if push.length_squared() > 0.0001 else Vector2.RIGHT
 visual = source_limb.duplicate() as Node3D
 add_child(visual)
 visual.transform = Transform3D.IDENTITY
 if shared_stump_mesh == null:
  shared_stump_mesh = SphereMesh.new()
  shared_stump_mesh.radius = 0.072
  shared_stump_mesh.height = 0.144
  shared_stump_mesh.radial_segments = 7
  shared_stump_mesh.rings = 4
 if shared_stump_material == null:
  shared_stump_material = StandardMaterial3D.new()
  shared_stump_material.albedo_color = Color("6f1820")
  shared_stump_material.roughness = 0.95
 var stump := MeshInstance3D.new()
 stump.mesh = shared_stump_mesh
 stump.material_override = shared_stump_material
 stump.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 visual.add_child(stump)

func _process(delta: float) -> void:
 if not Settings.gore_visible():
  queue_free()
  return
 age += maxf(delta,0.0)
 if age >= LIFETIME:
  queue_free()
  return
 # A short arc and decelerating roll, computed analytically: no physics body,
 # frame-rate-dependent random scatter, or infinite spinning on the ground.
 var flight := minf(age,0.62)
 var slide := 0.22 * (1.0-exp(-maxf(age-0.62,0.0)*5.0))
 var travel := 2.65*flight*(1.0-0.24*flight) + slide
 global_position = origin + Vector3(direction.x*travel,0,direction.y*travel)
 global_position.y = maxf(0.14,origin.y + 1.25*flight - 4.8*flight*flight)
 if visual:
  var turn := 3.25 * (1.0-exp(-age*3.2))
  visual.rotation = Vector3(0.24*sin(turn),0.18*turn,turn)
  var fade := 1.0-smoothstep(LIFETIME-0.6,LIFETIME,age)
  visual.scale = Vector3.ONE*fade
