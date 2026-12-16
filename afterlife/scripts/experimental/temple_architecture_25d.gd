extends Node3D
## Purely visual temple architecture. No physics bodies, no random numbers.
## Border columns sit outside the fixed playable arena; floor inlays are below
## warnings and don't change Echo geometry or attack targeting.
var box_mesh := BoxMesh.new()
var shaft_mesh := CylinderMesh.new()
var ring_mesh := TorusMesh.new()
func material(c: Color, emission := false) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = c
 m.roughness = 0.82
 if emission:
  m.emission_enabled = true
  m.emission = c
  m.emission_energy_multiplier = 0.65
 return m
func piece(label: String, mesh: Mesh, pos: Vector3, size_: Vector3, mat: Material, rotation_y := 0.0) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 n.mesh = mesh
 n.position = pos
 n.scale = size_
 n.rotation.y = rotation_y
 n.material_override = mat
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 return n
func _ready() -> void:
 name = "TempleArchitecture"
 box_mesh.size = Vector3.ONE
 shaft_mesh.top_radius = 0.5
 shaft_mesh.bottom_radius = 0.5
 shaft_mesh.height = 1.0
 shaft_mesh.radial_segments = 12
 ring_mesh.inner_radius = 0.95
 ring_mesh.outer_radius = 1.0
 ring_mesh.rings = 48
 ring_mesh.ring_segments = 5
 var stone := material(Color("354b4a"))
 var dark := material(Color("1b2c30"))
 var edge := material(Color("718078"))
 var gold := material(Color("a38d5e"))
 var jade := material(Color("4da495"),true)
 for z in [-5.62,5.62]:
  piece("Boundary wall",box_mesh,Vector3(0,0.45,z),Vector3(20.5,0.9,0.45),stone)
  piece("Boundary coping",box_mesh,Vector3(0,0.93,z),Vector3(20.5,0.10,0.55),edge)
 for x in [-10.0,10.0]: piece("Side wall",box_mesh,Vector3(x,0.45,0),Vector3(0.45,0.9,11.25),stone)
 # Raised piers and layered capitals on the perimeter only.
 for x in [-9.3,-5.6,-1.9,1.9,5.6,9.3]:
  for z in [-5.56,5.56]:
   piece("Pier foot",box_mesh,Vector3(x,0.16,z),Vector3(0.82,0.30,0.58),dark)
   piece("Pier plinth",box_mesh,Vector3(x,0.34,z),Vector3(0.72,0.12,0.52),edge)
   piece("Carved column",shaft_mesh,Vector3(x,1.12,z),Vector3(0.48,1.5,0.48),stone)
   piece("Capital",shaft_mesh,Vector3(x,1.9,z),Vector3(0.72,0.15,0.72),edge)
   piece("Gold band",shaft_mesh,Vector3(x,1.99,z),Vector3(0.74,0.045,0.74),gold)
 # Tall framed recesses and pointed metallic arch reliefs, far edge.
 for x in [-7.45,-3.75,0.0,3.75,7.45]:
  piece("Dark sanctuary niche",box_mesh,Vector3(x,1.05,-5.34),Vector3(2.75,1.75,0.055),dark)
  for side in [-1.0,1.0]:
   piece("Niche border",box_mesh,Vector3(x+side*1.34,1.07,-5.29),Vector3(0.07,1.75,0.07),gold)
   var roof := piece("Gothic lintel",box_mesh,Vector3(x+side*0.68,2.12,-5.29),Vector3(1.52,0.10,0.1),edge)
   roof.rotation.z = side*-0.44
  piece("Vertical jade inset",box_mesh,Vector3(x,1.0,-5.26),Vector3(0.09,1.0,0.04),jade)
  piece("Horizontal jade inset",box_mesh,Vector3(x,1.05,-5.25),Vector3(0.48,0.08,0.04),jade)
 # The full-room floor mosaics supply the sanctuary inlays without repeated
 # raised rings and identical glowing markers. No collision is added.
