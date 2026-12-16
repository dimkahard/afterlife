extends "res://scripts/experimental/lost_25d.gd"
## Original procedural 3D Hunter. The inherited proxy only observes the real
## fighter's state; these meshes have no collision, attack logic or gameplay RNG.
static var shared_materials := {}
static var shared_meshes := {}

func _mat(key: String, color: Color, metal := 0.0) -> StandardMaterial3D:
	if shared_materials.has(key): return shared_materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = 0.88
	shared_materials[key] = m
	return m

func _unit_box() -> BoxMesh:
	if not shared_meshes.has("box"):
		var m := BoxMesh.new()
		m.size = Vector3.ONE
		shared_meshes.box = m
	return shared_meshes.box

func _unit_sphere() -> SphereMesh:
	if not shared_meshes.has("sphere"):
		var m := SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 8
		m.rings = 4
		shared_meshes.sphere = m
	return shared_meshes.sphere

func _taper() -> CylinderMesh:
	if not shared_meshes.has("taper"):
		var m := CylinderMesh.new()
		m.top_radius = 0.37
		m.bottom_radius = 0.5
		m.height = 1.0
		m.radial_segments = 8
		shared_meshes.taper = m
	return shared_meshes.taper

func _hook() -> ArrayMesh:
	if shared_meshes.has("hook"): return shared_meshes.hook
	# One concave silhouette, triangulated without overlapping coplanar faces.
	var outline := PackedVector2Array([
		Vector2(-0.04,0), Vector2(-0.04,0.25), Vector2(0.04,0.35),
		Vector2(0.18,0.40), Vector2(0.26,0.29), Vector2(0.18,0.315),
		Vector2(0.13,0.30), Vector2(0.07,0.22), Vector2(0.04,0)])
	var triangles := Geometry2D.triangulate_polygon(outline)
	var vertices := PackedVector3Array()
	for p in outline: vertices.append(Vector3(p.x,p.y,0.012))
	for p in outline: vertices.append(Vector3(p.x,p.y,-0.012))
	var faces: Array = []
	var count := outline.size()
	for i in range(0,triangles.size(),3):
		var a: int = triangles[i]
		var b: int = triangles[i+1]
		var c: int = triangles[i+2]
		faces.append([a,b,c])
		faces.append([c+count,b+count,a+count])
	for i in count:
		var j := (i+1) % count
		faces.append([i,j,j+count])
		faces.append([i,j+count,i+count])
	return _faceted("hook",vertices,faces)

func _faceted(key: String, vertices: PackedVector3Array, faces: Array) -> ArrayMesh:
	if shared_meshes.has(key): return shared_meshes[key]
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in faces:
		for index in face: builder.add_vertex(vertices[int(index)])
	builder.generate_normals()
	var result := builder.commit()
	shared_meshes[key] = result
	return result

func _hood_mesh() -> ArrayMesh:
	# Sloped cowl rather than a round head with a separate cone.
	var verts := PackedVector3Array([
		Vector3(0,0.34,-0.08), Vector3(-0.14,0.20,0.07), Vector3(0.14,0.20,0.07),
		Vector3(-0.19,0.02,0.06), Vector3(0.19,0.02,0.06),
		Vector3(-0.14,-0.10,0.02), Vector3(0.14,-0.10,0.02),
		Vector3(-0.14,0.14,-0.16), Vector3(0.14,0.14,-0.16),
		Vector3(-0.13,-0.10,-0.13), Vector3(0.13,-0.10,-0.13)])
	return _faceted("hood_shaped",verts,[[0,2,1],[0,1,7],[0,8,2],[0,7,8],
		[1,3,7],[3,9,7],[2,8,4],[4,8,10],[7,9,10],[7,10,8],
		[3,5,9],[4,10,6],[5,6,10],[5,10,9]])

func _cape_mesh() -> ArrayMesh:
	# Broad shoulders, split jagged hem; facets shade independently.
	var v := PackedVector3Array([
		Vector3(-0.22,0.36,-0.10),Vector3(0.22,0.36,-0.10),Vector3(0,0.35,-0.16),
		Vector3(-0.35,-0.42,-0.27),Vector3(-0.19,-0.36,-0.29),Vector3(-0.10,-0.48,-0.26),
		Vector3(0.03,-0.37,-0.31),Vector3(0.13,-0.46,-0.27),Vector3(0.23,-0.36,-0.29),Vector3(0.34,-0.41,-0.26),
		Vector3(0,-0.10,-0.26)])
	return _faceted("cloak_torn",v,[[0,10,2],[2,10,1],[0,3,4],[0,4,5],[0,5,10],
		[10,5,6],[10,6,7],[10,7,8],[10,8,9],[10,9,1]])

func _boot_mesh() -> ArrayMesh:
	var v := PackedVector3Array([
		Vector3(-0.085,-0.06,-0.08),Vector3(0.085,-0.06,-0.08),Vector3(0.10,-0.06,0.11),Vector3(0.065,-0.06,0.15),
		Vector3(-0.065,-0.06,0.15),Vector3(-0.10,-0.06,0.11),
		Vector3(-0.065,0.06,-0.065),Vector3(0.065,0.06,-0.065),Vector3(0.073,0.025,0.10),Vector3(-0.073,0.025,0.10)])
	return _faceted("hunter_boot",v,[[0,1,2],[0,2,3],[0,3,4],[0,4,5],[6,8,7],[6,9,8],
		[0,6,7],[0,7,1],[1,7,8],[1,8,2],[2,8,3],[3,8,9],[3,9,4],[4,9,5],[5,9,6],[5,6,0]])

func _pivot(n: String, parent: Node3D, p: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = n
	node.position = p
	parent.add_child(node)
	return node

func _part(n: String, parent: Node3D, mesh: Mesh, p: Vector3, s: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = n
	item.mesh = mesh
	item.material_override = material
	item.position = p
	item.scale = s
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(item)
	return item

func _create_model() -> Node3D:
	var cloak := _mat("cloak",Color("24352f"))
	var hood := _mat("hood",Color("465d49"))
	var cape_mat := _mat("cape",Color("334a3c"))
	cape_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var leather := _mat("leather",Color("675039"))
	var trim := _mat("trim",Color("b2975f"),0.3)
	var dark := _mat("dark",Color("1d2627"))
	var metal := _mat("blade",Color("85918a"),0.5)
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	var cloth_wrap := _mat("wrap",Color("a18b64"))
	var pale_edge := _mat("edge",Color("bdc3af"),0.45)
	var eyes := _mat("eyes",Color("e8ac52"))
	eyes.emission_enabled = true
	eyes.emission = Color("e8ac52")
	eyes.emission_energy_multiplier = 0.5
	var wrapper := Node3D.new()
	wrapper.name = "HunterModel"
	var root := Node3D.new()
	root.name = "LostRoot"
	wrapper.add_child(root)
	var torso := _pivot("BodyPivot",root,Vector3(0,0.58,0))
	_part("Torn hunter cloak",torso,_cape_mesh(),Vector3.ZERO,Vector3.ONE,cape_mat)
	_part("Split coat",torso,_taper(),Vector3(0,-0.02,-0.015),Vector3(0.53,0.58,0.39),cloak)
	_part("Leather jerkin",torso,_taper(),Vector3(0,0.25,0.005),Vector3(0.40,0.39,0.29),leather)
	_part("Sash",torso,_unit_box(),Vector3(0,0.02,0.16),Vector3(0.39,0.075,0.045),leather)
	_part("Belt buckle",torso,_unit_box(),Vector3(0,0.02,0.19),Vector3(0.10,0.07,0.025),trim)
	_part("Hunter satchel",torso,_unit_box(),Vector3(-0.22,-0.04,0.09),Vector3(0.15,0.18,0.12),leather)
	_part("Satchel flap",torso,_unit_box(),Vector3(-0.22,0.03,0.16),Vector3(0.15,0.05,0.03),trim)
	for side in [-1.0,1.0]:
		var panel := _part("Layered split coat",torso,_taper(),Vector3(side*0.12,-0.19,0.16),Vector3(0.21,0.38,0.07),hood)
		panel.rotation.z = side*0.08
		_part("Hem stitching",torso,_unit_box(),Vector3(side*0.12,-0.31,0.20),Vector3(0.12,0.02,0.015),cloth_wrap)
	var sash := _part("Cross strap",torso,_unit_box(),Vector3(0,0.25,0.155),Vector3(0.055,0.42,0.035),dark)
	sash.rotation.z = 0.62
	var head_ := _pivot("HeadPivot",torso,Vector3(0,0.51,0))
	_part("Faceted hood",head_,_hood_mesh(),Vector3.ZERO,Vector3.ONE,hood)
	_part("Shadow beneath hood",head_,_unit_sphere(),Vector3(0,0.07,0.04),Vector3(0.27,0.27,0.19),dark)
	_part("Mask wrap",head_,_taper(),Vector3(0,-0.035,0.145),Vector3(0.26,0.13,0.09),leather)
	_part("Mask seam",head_,_unit_box(),Vector3(0,-0.03,0.195),Vector3(0.16,0.015,0.012),cloth_wrap)
	for x in [-0.065,0.065]:
		_part("Amber eye",head_,_unit_box(),Vector3(x,0.105,0.145),Vector3(0.042,0.018,0.016),eyes)
		var brow := _part("Hood brow",head_,_unit_box(),Vector3(x,0.16,0.13),Vector3(0.12,0.035,0.065),hood)
		brow.rotation.z = signf(x)*0.22
		var cheek := _part("Hood cheek",head_,_unit_box(),Vector3(x*2.1,0.03,0.11),Vector3(0.055,0.20,0.08),hood)
		cheek.rotation.z = signf(x)*-0.22
	for side in [-1,1]:
		var label := "Left" if side < 0 else "Right"
		var arm := _pivot(label+"ArmPivot",torso,Vector3(side*0.20,0.35,0))
		_part(label+" pauldron",arm,_unit_sphere(),Vector3.ZERO,Vector3(0.23,0.16,0.24),leather if side > 0 else hood)
		_part(label+" pauldron ridge",arm,_unit_box(),Vector3(0,0.07,0.02),Vector3(0.17,0.025,0.20),trim if side > 0 else cloth_wrap)
		_part(label+" sleeve",arm,_taper(),Vector3(0,-0.15,0),Vector3(0.13,0.30,0.14),cloak)
		_part(label+" wrist",arm,_unit_box(),Vector3(0,-0.32,0.01),Vector3(0.11,0.10,0.12),leather)
		for band in [0,1]:
			_part(label+" forearm binding",arm,_unit_box(),Vector3(0,-0.20-float(band)*0.06,0.073),Vector3(0.13,0.022,0.02),cloth_wrap)
		var hand := _pivot("WeaponPivot" if side > 0 else "HunterOffhand",arm,Vector3(0,-0.35,0.04))
		_part(label+" gripping hand",hand,_unit_sphere(),Vector3.ZERO,Vector3(0.12,0.12,0.12),leather)
		_part(label+" hilt",hand,_unit_box(),Vector3(0,0.035,0),Vector3(0.035,0.16,0.035),leather)
		_part(label+" guard",hand,_unit_box(),Vector3(0,0.12,0),Vector3(0.16,0.035,0.05),trim)
		var hook := _part(label+" hooked blade",hand,_hook(),Vector3(0,0.12,0),Vector3(side*1.40,1.40,1.0),metal)
		hook.rotation.x = -0.18
		var blade_ridge := _part(label+" blade ridge",hand,_unit_box(),Vector3(side*0.018,0.31,0.028),Vector3(0.018,0.27,0.012),pale_edge)
		blade_ridge.rotation.x = -0.18
	for side in [-1,1]:
		var label := "Left" if side < 0 else "Right"
		var leg := _pivot(label+"LegPivot",root,Vector3(side*0.09,0.48,0))
		_part(label+" thigh",leg,_taper(),Vector3(0,-0.09,0),Vector3(0.14,0.20,0.15),cloak)
		var knee := _pivot(label+"KneePivot",leg,Vector3(0,-0.18,0))
		_part(label+" knee",knee,_unit_sphere(),Vector3.ZERO,Vector3(0.14,0.11,0.14),leather)
		_part(label+" shin",knee,_taper(),Vector3(0,-0.10,0),Vector3(0.13,0.22,0.14),dark)
		var boot := _part(label+" boot",knee,_boot_mesh(),Vector3(0,-0.23,0.025),Vector3.ONE,dark)
		boot.rotation.x = 0.10
		_part(label+" boot band",knee,_unit_box(),Vector3(0,-0.18,0.08),Vector3(0.14,0.035,0.025),leather)
	return wrapper

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
	super.sync(source,pos,dt,camera)
	if not is_instance_valid(source) or source.dead: return
	if source.kind == "hunter":
		pose_melee_contact(source,Vector2(-0.263203,-1.081567),Vector3(-1.284181,-1.249018,-1.054933),Vector3.ZERO)
	# Charge has its own continuous visual curve. Real damage still belongs to
	# fighter._execute_dash; its direction and timing are not modified here.
	if source.chosen_pattern != "charge": return
	var prepare := 0.0
	var launch := 0.0
	var decay := 0.0
	if source.state == "windup":
		var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
		prepare = smoothstep(0.0,0.55,t)
		launch = smoothstep(0.55,1.0,t)
	elif source.state == "dash":
		prepare = 1.0
		launch = 1.0
		# A charge is locked to its warning direction, not a moving target.
		if source.dash_direction.length_squared() > 0.001:
			last_angle = atan2(source.dash_direction.x,source.dash_direction.y)
			model.rotation.y = last_angle
	elif source.state == "recover":
		prepare = 1.0
		launch = 1.0
		# The Hunter may pass the old target point; do not flip during recovery.
		if source.dash_direction.length_squared() > 0.001:
			last_angle = atan2(source.dash_direction.x,source.dash_direction.y)
			model.rotation.y = last_angle
		var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
		decay = smoothstep(0.0,1.0,t)
	else:
		return
	var body_pose := lerpf(-0.35*prepare,0.62,launch)
	var left_pose := lerpf(0.12+(-0.85-0.12)*prepare,-1.15,launch)
	var right_pose := lerpf(-0.28+(-0.90+0.28)*prepare,-1.15,launch)
	var leg_pose := lerpf(-0.20*prepare,-0.42,launch)
	var knee_pose := lerpf(0.65*prepare,0.35,launch)
	body.rotation.x = lerpf(body_pose,0.0,decay)
	head.rotation.x = -body.rotation.x*0.30
	left_arm.rotation.x = lerpf(left_pose,0.12,decay)
	right_arm.rotation.x = lerpf(right_pose,-0.28,decay)
	left_leg.rotation.x = lerpf(leg_pose,0.0,decay)
	right_leg.rotation.x = -left_leg.rotation.x
	left_knee.rotation.x = lerpf(knee_pose,0.0,decay)
	right_knee.rotation.x = left_knee.rotation.x
