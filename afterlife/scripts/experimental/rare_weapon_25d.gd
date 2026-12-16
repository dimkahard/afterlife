extends RefCounted
## Two lightweight original held weapons. Shared meshes/materials; no light nodes.
static var cache := {}
static func material(key: String, color: Color, metal := 0.0, emission := false) -> StandardMaterial3D:
 if cache.has(key): return cache[key]
 var m := StandardMaterial3D.new()
 m.albedo_color = color
 m.metallic = metal
 m.roughness = 0.53
 if emission:
  m.emission_enabled = true
  m.emission = Color("d9a94f")
  m.emission_energy_multiplier = 0.8
 cache[key] = m
 return m
static func solid(key: String, outline: PackedVector2Array, depth: float) -> ArrayMesh:
 if cache.has(key): return cache[key]
 var triangles := Geometry2D.triangulate_polygon(outline)
 var surface := SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var count := outline.size()
 var front := []
 var back := []
 for p in outline:
  front.append(Vector3(p.x,p.y,depth))
  back.append(Vector3(p.x,p.y,-depth))
 for i in range(0,triangles.size(),3):
  var a: int = triangles[i]
  var b: int = triangles[i+1]
  var c: int = triangles[i+2]
  for p in [front[a],front[b],front[c],back[c],back[b],back[a]]: surface.add_vertex(p)
 for i in count:
  var j := (i+1)%count
  for p in [front[i],back[i],back[j],front[i],back[j],front[j]]: surface.add_vertex(p)
 surface.generate_normals()
 var result := surface.commit()
 cache[key] = result
 return result
static func halo(key: String, outline: PackedVector2Array, center_y: float, x_scale: float, y_scale: float) -> ArrayMesh:
 # Only a perimeter ring: its transparent outer vertices fade outward and no
 # triangles cover the inside of the blade. Meshes are cached per silhouette.
 if cache.has(key): return cache[key]
 var verts := PackedVector3Array()
 var colors := PackedColorArray()
 var normals := PackedVector3Array()
 var indices := PackedInt32Array()
 for p in outline:
  var outer := Vector2(p.x*x_scale,center_y+(p.y-center_y)*y_scale)
  verts.append(Vector3(p.x,p.y,0.065))
  verts.append(Vector3(outer.x,outer.y,0.065))
  colors.append(Color(1.0,0.68,0.24,0.62))
  colors.append(Color(1.0,0.48,0.12,0.0))
  normals.append(Vector3(0,0,1))
  normals.append(Vector3(0,0,1))
 for k in outline.size():
  var a := k*2
  var b := ((k+1)%outline.size())*2
  indices.append_array(PackedInt32Array([a,b,a+1,a+1,b,b+1]))
 var arrays := []
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX] = verts
 arrays[Mesh.ARRAY_COLOR] = colors
 arrays[Mesh.ARRAY_NORMAL] = normals
 arrays[Mesh.ARRAY_INDEX] = indices
 var mesh := ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 cache[key] = mesh
 return mesh
static func box(key: String, size: Vector3) -> BoxMesh:
 if cache.has(key): return cache[key]
 var m := BoxMesh.new()
 m.size = size
 cache[key] = m
 return m
static func part(parent: Node3D, name_: String, mesh: Mesh, mat: Material, pos := Vector3.ZERO) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = name_
 n.mesh = mesh
 n.material_override = mat
 n.position = pos
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n
static func build(kind: String) -> Node3D:
 var n := Node3D.new()
 n.name = "Weapon_"+kind
 var dark := material("weapon_dark_v2",Color("30272a"))
 var brass := material("weapon_brass_v2",Color("a99059"),0.50)
 var pale_brass := material("weapon_brass_edge_v2",Color("d6c593"),0.55)
 var steel := material("weapon_steel_v2",Color("788e97"),0.65)
 var bevel := material("weapon_bevel_v2",Color("c5d6ce"),0.65)
 var fuller := material("weapon_fuller_v2",Color("394e56"),0.55)
 var gem := material("weapon_gem_v2",Color("427c83"),0.40)
 var is_sabre := kind == "grave_sabre"
 # A narrow hand grip, four wrappings, and a faceted metal pommel.
 part(n,"Grip",box("grip_v2",Vector3(0.065,0.22,0.065)),dark,Vector3(0,0.025,0))
 for i in 4:
  var band := part(n,"Grip binding %d" % i,box("binding_v2",Vector3(0.072,0.012,0.072)),brass,Vector3(0,-0.045+float(i)*0.045,0))
  band.rotation.z = -0.20
 var pommel_shape := PackedVector2Array([Vector2(-0.06,-0.12),Vector2(-0.04,-0.18),Vector2(0,-0.205),Vector2(0.04,-0.18),Vector2(0.06,-0.12),Vector2(0.035,-0.075),Vector2(-0.035,-0.075)])
 part(n,"Pommel",solid("pommel_v2",pommel_shape,0.035),brass)
 part(n,"Pommel gem",box("pommel_gem_v2",Vector3(0.034,0.038,0.012)),gem,Vector3(0,-0.14,0.042))
 # Swept guard, not a rectangular crossbar; central socket covers the blade root.
 var guard_shape := PackedVector2Array([Vector2(-0.26,0.13),Vector2(-0.23,0.195),Vector2(-0.10,0.19),Vector2(-0.065,0.235),Vector2(0.065,0.235),Vector2(0.10,0.19),Vector2(0.23,0.195),Vector2(0.26,0.13),Vector2(0.20,0.145),Vector2(0.09,0.15),Vector2(0.055,0.115),Vector2(-0.055,0.115),Vector2(-0.09,0.15),Vector2(-0.20,0.145)])
 var guard := part(n,"Guard",solid("guard_v2",guard_shape,0.035),brass)
 if not is_sabre: guard.scale = Vector3(0.68,0.90,1.0)
 part(n,"Guard crest",solid("guard_crest_v2",PackedVector2Array([Vector2(-0.075,0.16),Vector2(0,0.27),Vector2(0.075,0.16),Vector2(0,0.10)]),0.014),pale_brass,Vector3(0,0,0.038))
 part(n,"Guard gem",solid("guard_gem_v2",PackedVector2Array([Vector2(-0.026,0.17),Vector2(0,0.205),Vector2(0.026,0.17),Vector2(0,0.14)]),0.012),gem,Vector3(0,0,0.055))
 # Deliberately straight axis; proportions and profile distinguish the two.
 var outline: PackedVector2Array
 var ridge: PackedVector2Array
 var edge_l: PackedVector2Array
 var edge_r: PackedVector2Array
 if is_sabre:
  outline = PackedVector2Array([Vector2(-0.072,0.21),Vector2(-0.082,0.40),Vector2(-0.068,0.94),Vector2(-0.042,1.15),Vector2(0,1.29),Vector2(0.042,1.15),Vector2(0.068,0.94),Vector2(0.082,0.40),Vector2(0.072,0.21)])
  ridge = PackedVector2Array([Vector2(-0.023,0.29),Vector2(-0.021,0.91),Vector2(0,1.13),Vector2(0.021,0.91),Vector2(0.023,0.29)])
  edge_l = PackedVector2Array([Vector2(-0.075,0.26),Vector2(-0.082,0.40),Vector2(-0.068,0.94),Vector2(0,1.29),Vector2(-0.033,1.00),Vector2(-0.048,0.40),Vector2(-0.042,0.26)])
  edge_r = PackedVector2Array([Vector2(0.075,0.26),Vector2(0.082,0.40),Vector2(0.068,0.94),Vector2(0,1.29),Vector2(0.033,1.00),Vector2(0.048,0.40),Vector2(0.042,0.26)])
 else:
  outline = PackedVector2Array([Vector2(-0.075,0.21),Vector2(-0.12,0.31),Vector2(-0.12,0.39),Vector2(-0.095,0.42),Vector2(-0.12,0.46),Vector2(-0.10,0.57),Vector2(-0.07,0.65),Vector2(0,0.92),Vector2(0.065,0.76),Vector2(0.13,0.55),Vector2(0.15,0.37),Vector2(0.11,0.25),Vector2(0.075,0.21)])
  ridge = PackedVector2Array([Vector2(-0.024,0.27),Vector2(-0.021,0.62),Vector2(0,0.82),Vector2(0.021,0.62),Vector2(0.024,0.27)])
  edge_l = PackedVector2Array([Vector2(-0.075,0.25),Vector2(-0.12,0.31),Vector2(-0.12,0.39),Vector2(-0.095,0.42),Vector2(-0.12,0.46),Vector2(-0.10,0.57),Vector2(0,0.92),Vector2(-0.045,0.58),Vector2(-0.055,0.32),Vector2(-0.045,0.25)])
  edge_r = PackedVector2Array([Vector2(0.075,0.25),Vector2(0.11,0.25),Vector2(0.15,0.37),Vector2(0.13,0.55),Vector2(0.065,0.76),Vector2(0,0.92),Vector2(0.075,0.52),Vector2(0.075,0.32),Vector2(0.045,0.25)])
 part(n,"Blade",solid("blade_v2_"+kind,outline,0.018),steel)
 part(n,"Left honed edge",solid("edge_l_v2_"+kind,edge_l,0.003),bevel,Vector3(0,0,0.019))
 part(n,"Right honed edge",solid("edge_r_v2_"+kind,edge_r,0.003),bevel,Vector3(0,0,0.019))
 part(n,"Dark fuller",solid("fuller_v2_"+kind,ridge,0.003),fuller,Vector3(0,0,0.020))
 # Raised engravings remain ordinary metal, not the glow.
 for i in 3:
  var mark := part(n,"Etched mark %d" % i,box("etch_v2",Vector3(0.052,0.008,0.005)),pale_brass,Vector3(0,0.28+float(i)*0.045,0.028))
  mark.rotation.z = -0.28 if i%2 == 0 else 0.28
 var aura: StandardMaterial3D
 if cache.has("weapon_outer_aura"):
  aura = cache["weapon_outer_aura"]
 else:
  aura = StandardMaterial3D.new()
  aura.albedo_color = Color.WHITE
  aura.vertex_color_use_as_albedo = true
  aura.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
  aura.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  aura.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
  aura.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
  aura.cull_mode = BaseMaterial3D.CULL_DISABLED
  cache["weapon_outer_aura"] = aura
 var aura_root := Node3D.new()
 aura_root.name = "RareGlow"
 n.add_child(aura_root)
 part(aura_root,"GoldenAura",halo("blade_aura_"+kind,outline,0.70 if is_sabre else 0.52,1.95,1.17),aura)
 var guard_outline := guard_shape.duplicate()
 if not is_sabre:
  for i in guard_outline.size(): guard_outline[i] = Vector2(guard_outline[i].x*0.68,guard_outline[i].y*0.90)
 part(aura_root,"GuardAura",halo("guard_aura_"+kind,guard_outline,0.16,1.30,1.65),aura)
 aura_root.visible = false
 return n
