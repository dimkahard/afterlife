extends Node3D
## Original floating Wraith projection. The 2D fighter remains authoritative for
## vulnerability, attack windows, movement, health, collision and Echo damage.
static var meshes := {}
static var materials := {}
var figure: Node3D
var hood: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_tail: Node3D
var right_tail: Node3D
var pieces: Array[Dictionary] = []
var bar: Node3D
var bar_fill: MeshInstance3D
var bar_fill_mat: StandardMaterial3D
var ethereal := false
var animation_state := "chase"
var previous_state := ""
var state_clock := 0.0
var last_angle := 0.0

func _sphere() -> SphereMesh:
	if not meshes.has("orb"):
		var shape := SphereMesh.new()
		shape.radius = 0.5
		shape.height = 1.0
		shape.radial_segments = 8
		shape.rings = 4
		meshes.orb = shape
	return meshes.orb

func _box() -> BoxMesh:
	if not meshes.has("box"):
		var shape := BoxMesh.new()
		shape.size = Vector3.ONE
		meshes.box = shape
	return meshes.box

func _mantle() -> ArrayMesh:
	if meshes.has("mantle"): return meshes.mantle
	# Faceted tapered volume with an irregular suspended hem.
	var vertices := PackedVector3Array()
	const SIDES := 8
	for ring in 3:
		for i in SIDES:
			var angle := TAU*float(i)/SIDES
			var r: float = [0.19,0.35,0.38][ring]
			var y: float = [1.07,0.72,0.12 + (0.09 if i%2 == 0 else -0.07)][ring]
			vertices.append(Vector3(cos(angle)*r,y,sin(angle)*r*0.66))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in 2:
		for i in SIDES:
			var j := (i+1)%SIDES
			var a := ring*SIDES+i
			var b := ring*SIDES+j
			var c := (ring+1)*SIDES+j
			var d := (ring+1)*SIDES+i
			for index in [a,c,b,a,d,c]: st.add_vertex(vertices[index])
	st.generate_normals()
	var result := st.commit()
	meshes.mantle = result
	return result

func _taper() -> CylinderMesh:
	if not meshes.has("taper"):
		var shape := CylinderMesh.new()
		shape.top_radius = 0.12
		shape.bottom_radius = 0.50
		shape.height = 1.0
		shape.radial_segments = 6
		meshes.taper = shape
	return meshes.taper

func _material(kind: String, ghost: bool) -> StandardMaterial3D:
	var key := kind + ("_ethereal" if ghost else "_solid")
	if materials.has(key): return materials[key]
	var base := {"robe":Color("66949f"),"hood":Color("456d80"),"face":Color("152c38"),"rune":Color("b9ece1"),"bones":Color("95c6c4")}[kind] as Color
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(base.r,base.g,base.b,0.25 if ghost else 1.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if ghost else BaseMaterial3D.TRANSPARENCY_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED if ghost else BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	m.emission_enabled = kind in ["rune","bones"]
	if m.emission_enabled:
		m.emission = base
		m.emission_energy_multiplier = 0.10 if ghost else 0.40
	materials[key] = m
	return m

func _part(parent: Node3D, name_: String, mesh_: Mesh, p: Vector3, s: Vector3, kind: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = name_
	node.mesh = mesh_
	node.position = p
	node.scale = s
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.material_override = _material(kind,false)
	parent.add_child(node)
	pieces.append({"node":node,"kind":kind})
	return node

func _pivot(parent: Node3D, name_: String, p: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = name_
	node.position = p
	parent.add_child(node)
	return node

func _ready() -> void:
	figure = _pivot(self,"FloatingFigure",Vector3(0,0.18,0))
	_part(figure,"Torn spectral mantle",_mantle(),Vector3.ZERO,Vector3.ONE,"robe")
	left_tail = _pivot(figure,"LeftWisp",Vector3(-0.20,0.32,-0.08))
	right_tail = _pivot(figure,"RightWisp",Vector3(0.20,0.32,-0.08))
	for tail in [left_tail,right_tail]:
		var wisp := _part(tail,"Trailing wisp",_taper(),Vector3(0,-0.14,0),Vector3(0.14,0.45,0.12),"bones")
		wisp.rotation.x = PI
		wisp.rotation.z = 0.12 if tail == left_tail else -0.12
	hood = _pivot(figure,"Hood",Vector3(0,1.04,0))
	_part(hood,"Hood shell",_sphere(),Vector3(0,0.08,0),Vector3(0.50,0.48,0.41),"hood")
	var peak := _part(hood,"Hood peak",_taper(),Vector3(0,0.31,-0.02),Vector3(0.25,0.26,0.24),"hood")
	peak.rotation.x = -0.25
	_part(hood,"Dark face",_sphere(),Vector3(0,0.07,0.23),Vector3(0.29,0.28,0.08),"face")
	for x in [-0.075,0.075]:
		_part(hood,"Pale eye",_box(),Vector3(x,0.11,0.276),Vector3(0.055,0.025,0.02),"rune")
	# Chest markings distinguish a hostile wraith from a blue friendly Echo.
	for side in [-1,1]:
		var mark := _part(figure,"Chest rune",_box(),Vector3(side*0.11,0.78,0.26),Vector3(0.035,0.25,0.025),"rune")
		mark.rotation.z = side*0.65
		var arm := _pivot(figure,"LeftArm" if side < 0 else "RightArm",Vector3(side*0.27,0.92,0))
		if side < 0: left_arm = arm
		else: right_arm = arm
		var upper := _part(arm,"Spectral forearm",_taper(),Vector3(side*0.20,-0.11,0.03),Vector3(0.11,0.44,0.11),"bones")
		upper.rotation.z = side*0.90
		var hand := _pivot(arm,"Claw",Vector3(side*0.36,-0.21,0.04))
		_part(hand,"Palm",_sphere(),Vector3.ZERO,Vector3(0.12,0.10,0.10),"bones")
		for i in 3:
			var finger := _part(hand,"Claw tip",_taper(),Vector3(side*(0.02+0.02*i),-0.04,0.042*(i-1)),Vector3(0.03,0.15,0.03),"rune")
			finger.rotation.x = PI
			finger.rotation.z = side*0.45
	bar = Node3D.new()
	bar.position.y = 1.68
	add_child(bar)
	bar.add_child(_bar_part(Vector2(0.63,0.065),Color(0.12,0.025,0.025)))
	bar_fill = _bar_part(Vector2(0.60,0.043),Color(0.8,0.18,0.16))
	bar_fill.position.z = 0.002
	bar_fill_mat = bar_fill.material_override
	bar.add_child(bar_fill)

func _bar_part(size_: Vector2, color: Color) -> MeshInstance3D:
	var shape := QuadMesh.new()
	shape.size = size_
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
	if not is_instance_valid(source): return
	position = pos
	var state: String = "death" if source.dead else source.state
	if state != previous_state:
		previous_state = state
		state_clock = 0.0
	else: state_clock += maxf(dt,0.0)
	animation_state = state
	# Exactly the same predicate the fighter uses to reject incoming damage.
	var next_ethereal: bool = source._is_ethereal() and not source.dead
	if next_ethereal != ethereal:
		ethereal = next_ethereal
		for part in pieces: part.node.material_override = _material(part.kind,ethereal)
	bar.global_basis = camera.global_basis.orthonormalized()
	bar.visible = not source.dead
	var fraction: float = clampf(source.hp/maxf(source.max_hp,0.001),0.0,1.0)
	bar_fill.scale.x = fraction
	bar_fill.position.x = -0.30*(1.0-fraction)
	bar_fill_mat.albedo_color = Color(0.40,0.64,0.72) if ethereal else Color(0.8,0.18,0.16)
	var direction: Vector2 = preload("res://scripts/experimental/enemy_facing_25d.gd").direction(source,state)
	if direction.length_squared() > 0.01: last_angle = atan2(direction.x,direction.y)
	figure.rotation.y = last_angle
	figure.position.y = 0.18 + sin(float(source.age)*3.4)*0.045
	left_tail.rotation.z = 0.18*sin(float(source.age)*2.4)
	right_tail.rotation.z = -0.18*sin(float(source.age)*2.4+0.7)
	var attack := 0.0
	if state == "windup": attack = -1.0+clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
	elif state == "recover": attack = clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
	left_arm.rotation.x = attack*0.65
	right_arm.rotation.x = attack*0.65
	left_arm.rotation.z = -0.12-absf(attack)*0.20
	right_arm.rotation.z = 0.12+absf(attack)*0.20
	hood.rotation.x = -attack*0.12
	var vanish := clampf(state_clock/0.6,0.0,1.0) if state == "death" else 0.0
	for part in pieces: part.node.transparency = vanish
