extends Node3D
## Deterministic border-only visual architecture for the Abyss.
## It contains no collision, does not use RNG and keeps the fixed arena intact.
var box := BoxMesh.new()
var shard := CylinderMesh.new()
var ring := TorusMesh.new()
func material(color: Color, glow := false) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = color
 m.roughness = 0.86
 if glow:
  m.emission_enabled = true
  m.emission = color
  m.emission_energy_multiplier = 0.65
 return m
func piece(label: String, mesh: Mesh, pos: Vector3, scale_: Vector3, mat: Material) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 n.mesh = mesh
 n.position = pos
 n.scale = scale_
 n.material_override = mat
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 return n
func _ready() -> void:
 name = "AbyssArchitecture"
 box.size = Vector3.ONE
 shard.top_radius = 0.0
 shard.bottom_radius = 0.5
 shard.height = 1.0
 shard.radial_segments = 5
 ring.inner_radius = 0.96
 ring.outer_radius = 1.0
 ring.rings = 48
 ring.ring_segments = 4
 var rock := material(Color("272a3b"))
 var pale := material(Color("50586b"))
 var shadow := material(Color("141a2a"))
 var fissure := material(Color("4b939e"),true)
 var metal := material(Color("665d65"))
 for z in [-5.62,5.62]:
  piece("Stratified boundary",box,Vector3(0,0.45,z),Vector3(20.5,0.9,0.45),rock)
  piece("Broken parapet edge",box,Vector3(0,0.94,z),Vector3(20.5,0.08,0.53),pale)
 for x in [-10.0,10.0]:
  piece("Chasm sidewall",box,Vector3(x,0.45,0),Vector3(0.45,0.9,11.25),rock)
 # Staggered facets along the border, never in the walkable centre.
 for i in 8:
  var x := -9.15+float(i)*2.6
  for side in [-1.0,1.0]:
   var z: float = side*5.43
   var base := piece("Basalt root",box,Vector3(x,0.27,z),Vector3(1.02,0.54,0.60),shadow)
   base.rotation.y = (float(i%3)-1.0)*0.12
   var spine := piece("Fractured basalt spine",shard,Vector3(x,0.98,z),Vector3(0.75,1.48,0.55),rock)
   spine.rotation.z = (float(i%3)-1.0)*0.16
   piece("Mineral seam",box,Vector3(x,0.58,z-side*0.31),Vector3(0.075,0.78,0.028),fissure)
 for x in [-8.9,-4.45,0.0,4.45,8.9]:
  var base := piece("Rift monument foot",box,Vector3(x,0.19,-5.05),Vector3(1.15,0.38,0.55),shadow)
  base.rotation.y = 0.13
  var needle := piece("Rift obelisk",shard,Vector3(x,0.78,-5.06),Vector3(0.62,1.20,0.42),pale)
  needle.rotation.z = 0.13 if x < 0 else -0.13
  piece("Obelisk glint",box,Vector3(x,0.55,-4.83),Vector3(0.065,0.52,0.025),fissure)
 # No repeated central ritual ring: this biome is natural bedrock, not a hall.
 # Thin metal fragments on the edge remain visual only.
 for side in [-1.0,1.0]:
  piece("Border seam",box,Vector3(0,0.014,side*4.62),Vector3(18.4,0.015,0.025),metal)
