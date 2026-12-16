extends Node3D
## Visual-only border of the Dead Citadel. No gameplay collision or RNG.
var box := BoxMesh.new()
var column := CylinderMesh.new()
func mat(color: String, emissive := false) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = Color(color)
 m.roughness = 0.88
 if emissive:
  m.emission_enabled = true
  m.emission = m.albedo_color
  m.emission_energy_multiplier = 0.8
 return m
func part(label: String, mesh: Mesh, at: Vector3, size_: Vector3, material: Material) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 n.mesh = mesh
 n.position = at
 n.scale = size_
 n.material_override = material
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 return n
func _ready() -> void:
 name = "CitadelArchitecture"
 box.size = Vector3.ONE
 column.top_radius = 0.5
 column.bottom_radius = 0.5
 column.height = 1.0
 column.radial_segments = 8
 var stone := mat("39353a")
 var edge := mat("756963")
 var dark := mat("211f27")
 var gold := mat("a0825c")
 var ember := mat("d67b45",true)
 # Floor motifs are room-specific and painted on the flat surface.
 for z in [-5.62,5.62]:
  part("Citadel wall",box,Vector3(0,0.44,z),Vector3(20.5,0.88,0.48),stone)
  part("Wall coping",box,Vector3(0,0.92,z),Vector3(20.5,0.12,0.58),edge)
  part("Brass floor border",box,Vector3(0,0.02,z-signf(z)*0.85),Vector3(19.0,0.02,0.045),gold)
 for x in [-10.0,10.0]:
  part("Side rampart",box,Vector3(x,0.44,0),Vector3(0.48,0.88,11.25),stone)
 for x in [-8.7,-5.8,-2.9,0.0,2.9,5.8,8.7]:
  part("Pier foundation",box,Vector3(x,0.22,-5.12),Vector3(0.88,0.44,0.74),dark)
  part("Octagonal pier",column,Vector3(x,1.1,-5.2),Vector3(0.56,1.65,0.56),edge)
  part("Pier capital",box,Vector3(x,1.96,-5.2),Vector3(0.78,0.15,0.72),stone)
  part("Gilded inset",box,Vector3(x,1.08,-4.89),Vector3(0.07,1.15,0.026),gold)
 for x in [-7.25,-1.45,4.35]:
  part("Torn banner",box,Vector3(x,1.35,-5.26),Vector3(1.0,1.18,0.035),mat("653d3b"))
  part("Banner sigil",box,Vector3(x,1.33,-5.22),Vector3(0.075,0.70,0.02),gold)
  var cross := part("Sigil arms",box,Vector3(x,1.44,-5.21),Vector3(0.52,0.065,0.02),gold)
  cross.rotation.z = 0.18
 for x in [-8.5,8.5]:
  for z in [-4.8,4.8]:
   part("Brazier pedestal",box,Vector3(x,0.25,z),Vector3(0.58,0.50,0.58),dark)
   part("Ember bowl",column,Vector3(x,0.57,z),Vector3(0.75,0.16,0.75),gold)
   part("Embers",column,Vector3(x,0.69,z),Vector3(0.45,0.13,0.45),ember)
