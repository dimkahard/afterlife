extends Node3D
## Non-interactive, deterministic sanctuary furnishings. They do not participate
## in simulation, cover warnings intentionally, or create collision shapes.
## Pieces are kept low and away from the centre, spawns, altar, and hearth.
var room_index := -1
var box := BoxMesh.new()
var cylinder := CylinderMesh.new()
var cone := CylinderMesh.new()
var sphere := SphereMesh.new()
var materials := {}
func _ready() -> void:
 name = "TempleInterior"
 box.size = Vector3.ONE
 cylinder.top_radius = 0.5
 cylinder.bottom_radius = 0.5
 cylinder.height = 1.0
 cylinder.radial_segments = 10
 cone.top_radius = 0.0
 cone.bottom_radius = 0.5
 cone.height = 1.0
 cone.radial_segments = 8
 sphere.radius = .5
 sphere.height = 1.0
 sphere.radial_segments = 10
 sphere.rings = 5
 materials["wood"] = mat(Color("513c32"))
 materials["wood_edge"] = mat(Color("8b6a4d"))
 materials["stone"] = mat(Color("667470"))
 materials["dark_stone"] = mat(Color("343f3d"))
 materials["gold"] = mat(Color("b99a60"))
 materials["cloth"] = mat(Color("493d3b"))
 materials["cloth_blue"] = mat(Color("344d4c"))
 materials["parchment"] = mat(Color("d7c5a0"))
 materials["wax"] = mat(Color("d8c49c"))
 materials["coal"] = mat(Color("241f1d"))
 materials["flame"] = mat(Color("ffb15d"), true)
func mat(color: Color, glow := false) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = color
 m.roughness = 0.88
 if glow:
  m.emission_enabled = true
  m.emission = color
  m.emission_energy_multiplier = 0.75
 return m
func item(parent: Node3D, label: String, mesh: Mesh, position_: Vector3, scale_: Vector3, material_key: String, yaw := 0.0) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 n.mesh = mesh
 n.position = position_
 n.scale = scale_
 n.rotation.y = yaw
 n.material_override = materials[material_key]
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n
func group(label: String, at: Vector3, angle := 0.0) -> Node3D:
 var n := Node3D.new()
 n.name = label
 n.position = at
 n.rotation.y = angle
 add_child(n)
 return n
func rug(label: String, at: Vector3, length: float, width: float, mat_key: String) -> void:
 # An irregular, frayed textile silhouette, not a closed UI-like rectangle.
 var n := group(label,at)
 var outline := PackedVector2Array([
  Vector2(-.50,-.40),Vector2(-.44,-.49),Vector2(-.15,-.47),
  Vector2(.08,-.49),Vector2(.35,-.45),Vector2(.49,-.48),
  Vector2(.46,-.23),Vector2(.50,.01),Vector2(.45,.19),
  Vector2(.49,.44),Vector2(.24,.47),Vector2(-.03,.44),
  Vector2(-.27,.48),Vector2(-.47,.42),Vector2(-.44,.19),Vector2(-.49,-.06)])
 var idx := Geometry2D.triangulate_polygon(outline)
 var verts := PackedVector3Array()
 var normals := PackedVector3Array()
 for point in outline:
  verts.append(Vector3(point.x*length,0.016,point.y*width))
  normals.append(Vector3.UP)
 var arrays := []
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX] = verts
 arrays[Mesh.ARRAY_NORMAL] = normals
 arrays[Mesh.ARRAY_INDEX] = idx
 var textile := ArrayMesh.new()
 textile.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var mat_copy: StandardMaterial3D = materials[mat_key].duplicate()
 mat_copy.cull_mode = BaseMaterial3D.CULL_DISABLED
 var cloth := MeshInstance3D.new()
 cloth.name = "Frayed prayer cloth"
 cloth.mesh = textile
 cloth.material_override = mat_copy
 cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 n.add_child(cloth)
 # Faint, interrupted embroidery reads as fabric, not an interaction frame.
 for x in [-0.38,0.0,0.34]:
  item(n,"faded embroidered motif",box,Vector3(x*length,0.022,0),Vector3(0.12,0.01,0.12),"wood_edge",PI/4)
func candlelight(parent: Node3D, at: Vector3) -> void:
 # One small light per candle arrangement, never one per individual flame.
 var light := OmniLight3D.new()
 light.name = "Candlelight"
 light.position = at
 light.light_color = Color(1.0,0.58,0.30)
 light.light_energy = 0.55
 light.omni_range = 1.7
 light.shadow_enabled = false
 parent.add_child(light)
func candle(parent: Node3D, at: Vector3, height: float) -> void:
 item(parent,"candle foot",cylinder,at+Vector3(0,0.025,0),Vector3(0.16,0.05,0.16),"gold")
 item(parent,"wax",cylinder,at+Vector3(0,height*0.5+0.05,0),Vector3(0.09,height,0.09),"wax")
 item(parent,"wick",cylinder,at+Vector3(0,height+0.07,0),Vector3(0.018,0.045,0.018),"coal")
 item(parent,"flame",cone,at+Vector3(0,height+0.13,0),Vector3(0.065,0.13,0.065),"flame")
func reliquary(at: Vector3, angle: float, opened: bool) -> void:
 var n := group("Reliquary and offerings",at,angle)
 candlelight(n,Vector3(0,0.45,0.20))
 # Low octagonal plinth, wooden cover and a little open scripture.
 item(n,"reliquary base",cylinder,Vector3(0,0.06,0),Vector3(1.20,0.12,0.86),"dark_stone")
 item(n,"stone foot",cylinder,Vector3(0,0.16,0),Vector3(0.96,0.12,0.70),"stone")
 item(n,"reliquary body",box,Vector3(0,0.36,0),Vector3(0.78,0.28,0.50),"wood")
 item(n,"gilt edge",box,Vector3(0,0.51,0),Vector3(0.82,0.04,0.54),"gold")
 item(n,"lid",box,Vector3(0,0.55,0),Vector3(0.74,0.05,0.46),"wood_edge")
 if opened:
  for side in [-1.0,1.0]:
   var page := item(n,"book page",box,Vector3(side*0.15,0.59,0),Vector3(0.29,0.025,0.28),"parchment")
   page.rotation.z = side*-0.08
   item(n,"ink line",box,Vector3(side*0.15,0.61,-0.04),Vector3(0.20,0.006,0.012),"wood")
 else:
  item(n,"sealed manuscript",box,Vector3(0,0.59,0),Vector3(0.40,0.06,0.27),"cloth")
  item(n,"manuscript clasp",box,Vector3(0,0.626,0),Vector3(0.04,0.012,0.25),"gold")
 for x in [-0.65,0.65]: candle(n,Vector3(x,0.02,0.28),0.22 if x < 0 else 0.15)
func bench(at: Vector3, angle: float, broken: bool) -> void:
 var n := group("Prayer bench" if not broken else "Fallen prayer bench",at,angle)
 var length := 1.35 if not broken else 0.95
 item(n,"seat",box,Vector3(0,0.28,0),Vector3(length,0.09,0.36),"wood")
 item(n,"seat inlay",box,Vector3(0,0.33,0),Vector3(length-0.10,0.015,0.035),"wood_edge")
 for x in [-0.38,0.38]: item(n,"bench leg",box,Vector3(x,0.14,0),Vector3(0.11,0.26,0.28),"wood_edge")
 if broken:
  item(n,"broken board",box,Vector3(0.75,0.035,0.30),Vector3(0.65,0.07,0.16),"wood",0.55)
func offerings(at: Vector3) -> void:
 var n := group("Candle offerings",at)
 candlelight(n,Vector3(0,0.50,0))
 item(n,"worn stone tray",cylinder,Vector3(0,0.035,0),Vector3(0.70,0.07,0.58),"stone")
 candle(n,Vector3(-0.20,0.08,0),0.18)
 candle(n,Vector3(0.08,0.08,-0.10),0.25)
 candle(n,Vector3(0.21,0.08,0.13),0.12)
 item(n,"small urn",cylinder,Vector3(-0.40,0.14,-0.18),Vector3(0.18,0.24,0.18),"wood_edge")
 item(n,"urn rim",cylinder,Vector3(-0.40,0.27,-0.18),Vector3(0.20,0.025,0.20),"gold")
func effigy(at: Vector3, damaged := false) -> void:
 # Low-slung stone shrine is an edge landmark; its group is hidden near actors
 # or live warning areas, and it adds no collision or gameplay obstacle.
 var n := group("Weathered sanctuary effigy",at,.12 if damaged else -.12)
 item(n,"Octagonal shrine plinth",cylinder,Vector3(0,.10,0),Vector3(1.55,.20,1.15),"dark_stone")
 item(n,"Worn plinth top",cylinder,Vector3(0,.24,0),Vector3(1.32,.10,.95),"stone")
 item(n,"Gilt plinth rim",cylinder,Vector3(0,.30,0),Vector3(1.14,.025,.80),"gold")
 item(n,"Ancient effigy pedestal",box,Vector3(0,.44,0),Vector3(.65,.26,.48),"dark_stone")
 item(n,"Robed statue",cone,Vector3(0,.81,0),Vector3(.56,.72,.48),"stone")
 item(n,"Statue head",sphere,Vector3(0,1.23,0),Vector3(.28,.34,.28),"stone")
 var arm := item(n,"Statue arm",box,Vector3(-.29,.84,0),Vector3(.11,.52,.12),"stone")
 arm.rotation.z = -.28
 if not damaged:
  var other := item(n,"Raised statue arm",box,Vector3(.29,.91,0),Vector3(.11,.48,.12),"stone")
  other.rotation.z = .40
 else:
  item(n,"Fallen statue fragment",box,Vector3(.57,.34,.18),Vector3(.42,.10,.15),"stone",.55)
 item(n,"Small devotional mark",box,Vector3(0,.66,.25),Vector3(.05,.30,.02),"gold")

func set_room(index: int) -> void:
 if room_index == index: return
 room_index = index
 for child in get_children(): child.free()
 if index == 3:
  rug("West prayer runner",Vector3(-6.4,0.0,-3.6),2.7,1.0,"cloth")
  rug("East prayer runner",Vector3(6.4,0.0,3.6),2.7,1.0,"cloth_blue")
  reliquary(Vector3(-6.4,0,-3.6),0.0,true)
  reliquary(Vector3(6.4,0,3.6),PI,false)
  effigy(Vector3(0,0,-4.05))
  bench(Vector3(-2.6,0,-4.15),0.0,false)
  bench(Vector3(2.6,0,-4.15),0.0,true)
  offerings(Vector3(-2.5,0,4.1))
  offerings(Vector3(2.5,0,4.1))
 elif index == 4:
  rug("North sanctuary runner",Vector3(0,0,-3.7),3.4,1.0,"cloth_blue")
  reliquary(Vector3(0,0,-3.7),0.0,false)
  effigy(Vector3(3.0,0,-4.05),true)
  bench(Vector3(-5.1,0,-4.15),0.0,true)
  bench(Vector3(5.1,0,-4.15),0.0,false)
  offerings(Vector3(-2.8,0,4.0))
  offerings(Vector3(3.2,0,4.0))
  offerings(Vector3(8.0,0,-3.6))
 elif index == 5:
  # Boss sanctuary: the centre remains clear for telegraphs and dodges.
  rug("Knight sanctuary runner",Vector3(0,0,-4.0),3.0,0.8,"cloth")
  effigy(Vector3(0,0,-4.0),true)
  bench(Vector3(-3.5,0,-4.1),0.0,true)
  bench(Vector3(3.5,0,-4.1),0.0,true)
  offerings(Vector3(-7.3,0,-3.9))
  offerings(Vector3(7.3,0,-3.9))
  offerings(Vector3(-4.2,0,4.0))
  offerings(Vector3(4.2,0,4.0))
