extends Node3D
## Low, non-interactive boundary dressing. No collision, no physics and no RNG;
## kept away from spawns, hearth, altar, fog gate and the boss arena centre.
var room_index := -1
var box := BoxMesh.new()
var cylinder := CylinderMesh.new()
var sphere := SphereMesh.new()
var mats := {}
func _ready() -> void:
 name = "CatacombInterior"
 box.size = Vector3.ONE
 cylinder.top_radius = 0.5
 cylinder.bottom_radius = 0.5
 cylinder.height = 1.0
 cylinder.radial_segments = 9
 sphere.radius = 0.5
 sphere.height = 1.0
 sphere.radial_segments = 9
 sphere.rings = 5
 mats["stone"] = mat(Color("67605e"))
 mats["dark"] = mat(Color("393436"))
 mats["bone"] = mat(Color("c2b3a0"))
 mats["metal"] = mat(Color("8f7656"))
 mats["wood"] = mat(Color("5a4439"))
 mats["wax"] = mat(Color("cfb895"))
 mats["flame"] = mat(Color("ffa451"),true)
func mat(color: Color, glow := false) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = color
 m.roughness = 0.93
 if glow:
  m.emission_enabled = true
  m.emission = color
  m.emission_energy_multiplier = 0.7
 return m
func group(label: String, at: Vector3, angle := 0.0) -> Node3D:
 var n := Node3D.new()
 n.name = label
 n.position = at
 n.rotation.y = angle
 add_child(n)
 return n
func part(parent: Node3D, label: String, mesh: Mesh, pos: Vector3, scale_: Vector3, color: String, angle := 0.0) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 n.mesh = mesh
 n.position = pos
 n.scale = scale_
 n.rotation.y = angle
 n.material_override = mats[color]
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n
func candle(parent: Node3D, pos: Vector3, height: float) -> void:
 part(parent,"candle base",cylinder,pos+Vector3(0,0.02,0),Vector3(0.13,0.04,0.13),"metal")
 part(parent,"wax",cylinder,pos+Vector3(0,height/2+0.04,0),Vector3(0.07,height,0.07),"wax")
 part(parent,"flame",sphere,pos+Vector3(0,height+0.085,0),Vector3(0.05,0.11,0.05),"flame")
func candlelight(parent: Node3D, at: Vector3) -> void:
 var light := OmniLight3D.new()
 light.name = "Candlelight"
 light.position = at
 light.light_color = Color(1.0,0.55,0.27)
 light.light_energy = 0.48
 light.omni_range = 1.5
 light.shadow_enabled = false
 parent.add_child(light)
func tomb(at: Vector3, angle: float, cracked: bool) -> void:
 var n := group("Cracked grave" if cracked else "Sealed grave",at,angle)
 candlelight(n,Vector3(0,0.65,0.2))
 part(n,"foundation",box,Vector3(0,0.05,0),Vector3(1.80,0.10,0.86),"dark")
 part(n,"carved tomb",box,Vector3(0,0.20,0),Vector3(1.60,0.25,0.70),"stone")
 part(n,"tomb cap",box,Vector3(0,0.34,0),Vector3(1.72,0.08,0.80),"dark")
 part(n,"metal cross",box,Vector3(0,0.389,0),Vector3(0.62,0.02,0.04),"metal")
 part(n,"metal cross",box,Vector3(0.08,0.390,0),Vector3(0.045,0.02,0.34),"metal")
 if cracked:
  part(n,"broken stone",box,Vector3(0.78,0.09,0.58),Vector3(0.38,0.16,0.22),"stone",0.35)
  part(n,"loose stone",box,Vector3(0.45,0.07,0.65),Vector3(0.23,0.12,0.20),"dark",-0.5)
 candle(n,Vector3(-0.52,0.40,0.22),0.13)
 candle(n,Vector3(0.54,0.40,0.20),0.19)
func remains(at: Vector3, angle: float) -> void:
 var n := group("Scattered remains",at,angle)
 part(n,"skull",sphere,Vector3(-0.52,0.08,0),Vector3(0.21,0.15,0.19),"bone")
 part(n,"jaw",box,Vector3(-0.41,0.06,0),Vector3(0.16,0.07,0.14),"bone")
 part(n,"spine",cylinder,Vector3(0,0.045,0),Vector3(0.045,0.76,0.045),"bone").rotation.z = PI/2
 for x in [-0.22,-0.10,0.02,0.14,0.26]:
  for side in [-1.0,1.0]:
   part(n,"rib",box,Vector3(x,0.055,side*0.11),Vector3(0.045,0.045,0.25),"bone",side*0.27)
 for side in [-1.0,1.0]:
  part(n,"leg bone",box,Vector3(0.53,0.045,side*0.16),Vector3(0.40,0.055,0.055),"bone",side*0.30)
func debris(at: Vector3, angle: float) -> void:
 var n := group("Fallen timber and urns",at,angle)
 candlelight(n,Vector3(0.48,0.38,-0.25))
 part(n,"weathered plank",box,Vector3(0,0.05,0),Vector3(1.1,0.10,0.17),"wood",0.15)
 part(n,"splintered plank",box,Vector3(0.20,0.06,0.28),Vector3(0.68,0.11,0.13),"wood",-0.4)
 for x in [-0.48,-0.20]:
  part(n,"funerary urn",cylinder,Vector3(x,0.17,-0.20),Vector3(0.20,0.31,0.20),"stone")
  part(n,"urn lip",cylinder,Vector3(x,0.33,-0.20),Vector3(0.22,0.04,0.22),"metal")
 candle(n,Vector3(0.48,0.04,-0.25),0.12)
func reliquary(at: Vector3, variant: int) -> void:
 # A small funerary shrine at the boundary, never a simulation obstacle.
 var n := group("Ossuary reliquary",at)
 if variant != 2: candlelight(n,Vector3(0,0.65,0.1))
 part(n,"lower plinth",box,Vector3(0,0.08,0),Vector3(1.45,0.16,0.66),"dark")
 part(n,"carved shelf",box,Vector3(0,0.24,0),Vector3(1.24,0.18,0.52),"stone")
 part(n,"upper lip",box,Vector3(0,0.35,0),Vector3(1.34,0.07,0.60),"metal")
 for x in [-0.40,0.0,0.40]:
  part(n,"votive skull",sphere,Vector3(x,0.47,0),Vector3(0.23,0.22,0.20),"bone")
  for side in [-1.0,1.0]:
   part(n,"hollow eye",sphere,Vector3(x+side*0.05,0.49,0.095),Vector3(0.045,0.045,0.025),"dark")
 if variant != 2:
  candle(n,Vector3(-0.62,0.39,0.13),0.17)
  candle(n,Vector3(0.62,0.39,0.13),0.12)
 else:
  part(n,"iron mourning plaque",box,Vector3(0,0.76,-0.15),Vector3(0.42,0.57,0.08),"dark")
  part(n,"plaque cross",box,Vector3(0,0.78,-0.095),Vector3(0.06,0.35,0.03),"metal")
  part(n,"plaque cross",box,Vector3(0,0.84,-0.095),Vector3(0.22,0.05,0.03),"metal")
func set_room(index: int) -> void:
 if room_index == index: return
 room_index = index
 for child in get_children(): child.free()
 if index == 0:
  reliquary(Vector3(0,0,-3.9),0)
  tomb(Vector3(-6.2,0,-3.65),0.08,false)
  tomb(Vector3(6.4,0,3.6),-0.12,true)
  remains(Vector3(-2.5,0,-3.8),0.35)
  remains(Vector3(3.2,0,3.9),-0.30)
  debris(Vector3(3.0,0,-4.0),0.0)
  debris(Vector3(-3.0,0,4.1),0.2)
 elif index == 1:
  reliquary(Vector3(0,0,-3.9),1)
  tomb(Vector3(-3.3,0,-3.75),-0.05,true)
  tomb(Vector3(3.2,0,3.9),0.12,false)
  remains(Vector3(2.5,0,-4.0),0.28)
  remains(Vector3(-1.0,0,4.1),-0.36)
  debris(Vector3(-7.2,0,-3.7),0.15)
 elif index == 2:
  reliquary(Vector3(0,0,-3.9),2)
  remains(Vector3(-4.4,0,-4.05),0.25)
  remains(Vector3(4.0,0,-4.05),-0.25)
  remains(Vector3(-4.0,0,4.05),-0.20)
  remains(Vector3(4.4,0,4.05),0.20)
  debris(Vector3(-7.7,0,-3.8),0.0)
  debris(Vector3(7.7,0,3.8),PI)
