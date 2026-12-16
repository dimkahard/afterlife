extends RefCounted
## Original compact armor overlays, attached to the animated body/arm pivots.
## Purely cosmetic; materials and meshes are cached across hero and Echo copies.
static var meshes := {}
static var materials := {}
static func mat(key: String, color: Color, metallic := 0.0) -> StandardMaterial3D:
 if materials.has(key): return materials[key]
 var result := StandardMaterial3D.new()
 result.albedo_color = color
 result.metallic = metallic
 result.roughness = 0.82
 result.cull_mode = BaseMaterial3D.CULL_DISABLED
 materials[key] = result
 return result
static func shape(key: String, kind: String) -> Mesh:
 if meshes.has(key): return meshes[key]
 var mesh: Mesh
 if kind == "box":
  var box := BoxMesh.new()
  box.size = Vector3.ONE
  mesh = box
 elif kind == "sphere":
  var sphere := SphereMesh.new()
  sphere.radius = 0.5
  sphere.height = 1.0
  sphere.radial_segments = 10
  sphere.rings = 5
  mesh = sphere
 else:
  var st := SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  var v := [Vector3(-0.27,0.49,-0.16),Vector3(0.27,0.49,-0.16),Vector3(-0.32,-0.28,-0.27),Vector3(-0.11,-0.35,-0.29),Vector3(0,-0.23,-0.30),Vector3(0.11,-0.35,-0.29),Vector3(0.32,-0.28,-0.27),Vector3(0,0.16,-0.28)]
  for i in [0,7,1,0,2,3,0,3,7,7,3,4,7,4,5,7,5,6,7,6,1]: st.add_vertex(v[i])
  st.generate_normals()
  mesh = st.commit()
 meshes[key] = mesh
 return mesh
static func part(parent: Node3D, name_: String, mesh: Mesh, position_: Vector3, scale_: Vector3, material: Material) -> MeshInstance3D:
 var node := MeshInstance3D.new()
 node.name = name_
 node.mesh = mesh
 node.position = position_
 node.scale = scale_
 node.material_override = material
 node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(node)
 return node
static func group(parent: Node3D, name_: String) -> Node3D:
 var node := Node3D.new()
 node.name = name_
 parent.add_child(node)
 node.visible = false
 return node
static func build(body: Node3D, left: Node3D, right: Node3D) -> Dictionary:
 var iron := mat("brute_iron",Color("5f6769"),0.62)
 var dark_iron := mat("brute_dark",Color("343b3d"),0.50)
 var trim := mat("brute_trim",Color("ae8b53"),0.45)
 var cloth := mat("hunter_cloth",Color("344d3c"))
 var cloth_hi := mat("hunter_cloth_hi",Color("55725a"))
 var leather := mat("hunter_leather",Color("76563c"))
 var box := shape("box","box")
 var sph := shape("sphere","sphere")
 var cape := shape("cape","cape")
 var brute_body := group(body,"BrutePlateBody")
 part(brute_body,"Forged breastplate",sph,Vector3(0,0.30,0.005),Vector3(0.53,0.42,0.32),iron)
 part(brute_body,"Breastplate spine",box,Vector3(0,0.30,0.17),Vector3(0.075,0.34,0.035),dark_iron)
 part(brute_body,"Bronze collar",box,Vector3(0,0.40,0.105),Vector3(0.34,0.05,0.10),trim)
 for side in [-1,1]:
  var plate := part(brute_body,"Lower plate %d" % side,box,Vector3(float(side)*0.13,0.03,0.10),Vector3(0.22,0.16,0.16),dark_iron)
  plate.rotation.z = float(side)*0.10
  part(brute_body,"Gold rivet %d" % side,sph,Vector3(float(side)*0.15,0.34,0.165),Vector3(0.045,0.045,0.035),trim)
 var brute_l := group(left,"BrutePlateLeft")
 var brute_r := group(right,"BrutePlateRight")
 for node in [brute_l,brute_r]:
  part(node,"Layered pauldron",sph,Vector3(0,0.02,0),Vector3(0.31,0.19,0.31),iron)
  part(node,"Pauldron edge",box,Vector3(0,0.01,0.14),Vector3(0.24,0.045,0.045),trim)
  part(node,"Bracer",sph,Vector3(0,-0.25,0),Vector3(0.18,0.23,0.18),dark_iron)
 var hunter_body := group(body,"HunterMantleBody")
 part(hunter_body,"Tattered green cloak",cape,Vector3.ZERO,Vector3.ONE,cloth)
 part(hunter_body,"Hunter shoulder mantle",sph,Vector3(0,0.46,0),Vector3(0.61,0.18,0.36),cloth_hi)
 part(hunter_body,"Leather chest harness",box,Vector3(0,0.28,0.16),Vector3(0.07,0.37,0.035),leather).rotation.z = 0.48
 part(hunter_body,"Cloak clasp",sph,Vector3(0,0.45,0.18),Vector3(0.09,0.08,0.04),trim)
 var hunter_l := group(left,"HunterMantleLeft")
 var hunter_r := group(right,"HunterMantleRight")
 for node in [hunter_l,hunter_r]:
  part(node,"Leather shoulder",sph,Vector3(0,0.015,0),Vector3(0.26,0.15,0.25),leather)
  part(node,"Shoulder seam",box,Vector3(0,0.07,0.025),Vector3(0.18,0.022,0.17),cloth_hi)
 return {"brute_plate":[brute_body,brute_l,brute_r],"hunter_mantle":[hunter_body,hunter_l,hunter_r]}
