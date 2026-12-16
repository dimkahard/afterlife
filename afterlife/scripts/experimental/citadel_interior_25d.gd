extends Node3D
## Decorative group roots are hidden by the host near actors and hazards.
var room_index := -1
var box := BoxMesh.new()
var pole := CylinderMesh.new()
var materials := {}
func _ready() -> void:
 name = "CitadelInterior"
 box.size = Vector3.ONE
 pole.top_radius = 0.5
 pole.bottom_radius = 0.5
 pole.height = 1.0
 pole.radial_segments = 8
 for pair in [["stone","51484a"],["dark","26232b"],["metal","aa8a61"],["cloth","613b3c"],["bone","ac9e8b"]]:
  var m := StandardMaterial3D.new()
  m.albedo_color = Color(pair[1])
  m.roughness = 0.9
  materials[pair[0]] = m
func item(parent: Node3D, label: String, mesh: Mesh, at: Vector3, size_: Vector3, color: String) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 n.mesh = mesh
 n.position = at
 n.scale = size_
 n.material_override = materials[color]
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n
func group(label: String, at: Vector3) -> Node3D:
 var n := Node3D.new()
 n.name = label
 n.position = at
 add_child(n)
 return n
func fallen_standard(at: Vector3, reverse: bool) -> void:
 var n := group("Fallen royal standard",at)
 var r := -1.0 if reverse else 1.0
 var staff := item(n,"Standard shaft",pole,Vector3(0,0.1,0),Vector3(0.07,1.55,0.07),"metal")
 staff.rotation.z = PI/2
 item(n,"Faded hanging cloth",box,Vector3(r*0.35,0.07,0.26),Vector3(0.68,0.05,0.52),"cloth").rotation.y = r*0.14
 item(n,"Broken finial",box,Vector3(r*0.82,0.13,0),Vector3(0.18,0.11,0.18),"metal").rotation.y = PI/4
 item(n,"Stone fragments",box,Vector3(-r*0.45,0.08,-0.28),Vector3(0.35,0.16,0.25),"stone").rotation.y = 0.3
func reliquary(at: Vector3, variant: int) -> void:
 var n := group("Abandoned royal reliquary",at)
 item(n,"Plinth",box,Vector3(0,0.10,0),Vector3(1.35,0.20,0.7),"dark")
 item(n,"Casket",box,Vector3(0,0.30,0),Vector3(1.05,0.30,0.50),"stone")
 item(n,"Casket rim",box,Vector3(0,0.46,0),Vector3(1.08,0.05,0.54),"metal")
 var lid := item(n,"Displaced lid",box,Vector3(0.15,0.54,-0.04),Vector3(0.92,0.10,0.44),"dark")
 lid.rotation.z = 0.12 if variant == 0 else -0.12
 item(n,"Ivory relic",box,Vector3(-0.18,0.54,0.16),Vector3(0.32,0.07,0.09),"bone").rotation.y = 0.3
func armour_stand(at: Vector3, facing: float) -> void:
 var n := group("Abandoned armour stand",at)
 n.rotation.y = facing
 item(n,"Stone foot",box,Vector3(0,0.10,0),Vector3(1.0,0.20,0.62),"dark")
 item(n,"Stand post",pole,Vector3(0,0.56,0),Vector3(0.12,0.90,0.12),"metal")
 item(n,"Breastplate",box,Vector3(0,0.70,0),Vector3(0.57,0.52,0.25),"stone")
 item(n,"Armour collar",box,Vector3(0,0.99,0),Vector3(0.38,0.09,0.3),"metal")
 item(n,"Empty helm",box,Vector3(0,1.16,0),Vector3(0.31,0.27,0.26),"dark")
 item(n,"Visor slit",box,Vector3(0,1.17,0.139),Vector3(0.22,0.025,0.012),"metal")
 for x in [-0.38,0.38]:
  item(n,"Shoulder plate",box,Vector3(x,0.81,0),Vector3(0.23,0.15,0.32),"metal")
func candle_table(at: Vector3) -> void:
 var n := group("Vigil table",at)
 item(n,"Base",box,Vector3(0,0.10,0),Vector3(1.35,0.20,0.64),"dark")
 item(n,"Stone table",box,Vector3(0,0.40,0),Vector3(1.18,0.40,0.52),"stone")
 item(n,"Covering",box,Vector3(0,0.62,0),Vector3(1.24,0.05,0.58),"cloth")
 for x in [-0.40,0.0,0.40]:
  item(n,"Candlestick",pole,Vector3(x,0.72,0),Vector3(0.09,0.20,0.09),"metal")
  item(n,"Pale candle",pole,Vector3(x,0.86,0),Vector3(0.065,0.12,0.065),"bone")
func memorial(at: Vector3, ruined: bool) -> void:
 # Edge-only royal memorial; visual dressing is hidden near actors and hazards.
 var n := group("Royal memorial",at)
 item(n,"Memorial base",box,Vector3(0,.10,0),Vector3(1.10,.20,.62),"dark")
 item(n,"Carved slab",box,Vector3(0,.65,0),Vector3(.78,1.00,.20),"stone")
 item(n,"Memorial crown",box,Vector3(0,1.18,0),Vector3(.89,.10,.25),"metal")
 item(n,"Royal sword relief",box,Vector3(0,.66,.115),Vector3(.055,.75,.025),"metal")
 item(n,"Royal sword guard",box,Vector3(0,.52,.13),Vector3(.34,.055,.025),"metal")
 if ruined:
  var fragment := item(n,"Broken finial",box,Vector3(.57,.12,.12),Vector3(.36,.18,.18),"stone")
  fragment.rotation.y = .4
 else:
  item(n,"Finial",box,Vector3(0,1.32,0),Vector3(.20,.20,.20),"metal").rotation.y = PI/4
func throne(at: Vector3) -> void:
 var n := group("The empty throne",at)
 item(n,"Throne dais",box,Vector3(0,0.11,0),Vector3(1.55,0.22,0.78),"dark")
 item(n,"Throne seat",box,Vector3(0,0.42,0.02),Vector3(0.92,0.40,0.55),"stone")
 item(n,"Throne back",box,Vector3(0,1.08,-0.24),Vector3(1.05,1.65,0.16),"dark")
 item(n,"Royal upholstery",box,Vector3(0,0.98,-0.13),Vector3(0.72,1.02,0.06),"cloth")
 for side in [-1.0,1.0]:
  item(n,"Carved throne post",box,Vector3(side*.53,1.13,-.24),Vector3(.16,1.85,.20),"stone")
  item(n,"Throne arm",box,Vector3(side*.5,.65,0),Vector3(.14,.17,.62),"metal")
  var tip := item(n,"Throne peak",box,Vector3(side*.53,2.12,-.24),Vector3(.16,.24,.18),"metal")
  tip.rotation.z = side*-.3
 item(n,"Throne crown crest",box,Vector3(0,1.85,-.10),Vector3(.43,.09,.06),"metal")
func set_room(index: int) -> void:
 if index == room_index: return
 room_index = index
 for child in get_children(): child.free()
 if index == 9:
  memorial(Vector3(-2.8,0,-4.10),false)
  fallen_standard(Vector3(-6.9,0,-4.0),false)
  reliquary(Vector3(6.9,0,-4.0),0)
  reliquary(Vector3(-5.8,0,4.0),1)
  fallen_standard(Vector3(5.8,0,4.0),true)
  reliquary(Vector3(0,0,-4.15),1)
 elif index == 10:
  memorial(Vector3(2.8,0,-4.10),true)
  armour_stand(Vector3(-6.9,0,-4.0),0.0)
  candle_table(Vector3(6.9,0,-4.0))
  reliquary(Vector3(-5.8,0,4.0),0)
  fallen_standard(Vector3(5.8,0,4.0),false)
  armour_stand(Vector3(0,0,-4.15),0.22)
 elif index == 11:
  throne(Vector3(0,0,-4.15))
  armour_stand(Vector3(-6.9,0,-4.0),0.0)
  armour_stand(Vector3(6.9,0,-4.0),0.0)
  reliquary(Vector3(-5.8,0,4.1),0)
  reliquary(Vector3(5.8,0,4.1),1)
