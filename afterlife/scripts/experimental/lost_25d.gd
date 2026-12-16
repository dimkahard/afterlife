extends Node3D
## A 3D-only visual proxy for the Lost enemy. No collision, AI or damage here.
var model: Node3D
var body: Node3D
var head: Node3D
var stance: Node3D
var left_arm: Node3D
var right_arm: Node3D
var melee_grip: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_knee: Node3D
var right_knee: Node3D
var bar: Node3D
var bar_fill: MeshInstance3D
var animation_state := "chase"
var clock := 0.0
var state_clock := 0.0
var previous_state := ""
var last_angle := 0.0
var dismember_processed := false
var detached_limb: Node3D # First limb, kept for compatibility.
var detached_limbs: Array[Node3D] = []
var dismember_sound: AudioStreamPlayer

func _create_model() -> Node3D:
	return preload("res://assets/models/lost_enemy.glb").instantiate()

func _ready() -> void:
	model = _create_model()
	add_child(model)
	body = model.find_child("BodyPivot",true,false)
	head = model.find_child("HeadPivot",true,false)
	stance = model.find_child("LostRoot",true,false)
	var weapon_pivot: Node3D = model.find_child("WeaponPivot",true,false)
	melee_grip = weapon_pivot
	if weapon_pivot: weapon_pivot.rotation.z = -0.50
	# The original GLB has a shackle but no gripping hand. Add a palm at
	# the weapon origin, parented with the grip for every attack pose.
	var fist := MeshInstance3D.new()
	fist.name = "Gripping hand"
	var fist_mesh := SphereMesh.new()
	fist_mesh.radius = 0.055
	fist_mesh.height = 0.11
	fist.mesh = fist_mesh
	var fist_material := StandardMaterial3D.new()
	fist_material.albedo_color = Color(0.33,0.27,0.22)
	fist.material_override = fist_material
	weapon_pivot.add_child(fist)
	add_child(preload("res://scripts/experimental/ground_shadow_25d.gd").new())
	left_arm = model.find_child("LeftArmPivot",true,false)
	right_arm = model.find_child("RightArmPivot",true,false)
	left_leg = model.find_child("LeftLegPivot",true,false)
	right_leg = model.find_child("RightLegPivot",true,false)
	left_knee = model.find_child("LeftKneePivot",true,false)
	right_knee = model.find_child("RightKneePivot",true,false)
	bar = Node3D.new()
	bar.position.y = 1.48
	add_child(bar)
	var back := _bar_part(Vector2(0.63,0.065),Color(0.12,0.025,0.025))
	bar.add_child(back)
	bar_fill = _bar_part(Vector2(0.60,0.043),Color(0.8,0.18,0.16))
	bar_fill.position.z = 0.002
	bar.add_child(bar_fill)

func _bar_part(size_: Vector2, color: Color) -> MeshInstance3D:
	var mesh := QuadMesh.new()
	mesh.size = size_
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var result := MeshInstance3D.new()
	result.mesh = mesh
	result.material_override = material
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return result

# Correct only the pose of the indicated armed enemy. Source attack target,
# timing and collision remain in Fighter; the weapon never steers after warning.
func pose_melee_contact(source, contact_arm: Vector2, contact_grip: Vector3, rest_grip: Vector3) -> void:
	if not is_instance_valid(melee_grip): return
	melee_grip.rotation = rest_grip
	if source.dead or source.chosen_pattern != "melee": return
	var weight := 0.0
	if source.state == "windup":
		var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
		weight = smoothstep(0.52,1.0,t)
	elif source.state == "recover":
		var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
		weight = 1.0-smoothstep(0.0,0.25,t)
	else: return
	right_arm.rotation.x = lerpf(right_arm.rotation.x,contact_arm.x,weight)
	right_arm.rotation.z = lerpf(right_arm.rotation.z,contact_arm.y,weight)
	var initial := Basis.from_euler(rest_grip)
	var final := Basis.from_euler(contact_grip)
	melee_grip.basis = initial.slerp(final,weight).orthonormalized()

func sync(source, pos: Vector3, dt: float, camera: Camera3D) -> void:
	if not is_instance_valid(source): return
	position = pos
	clock += maxf(dt,0.0)
	var state: String = "death" if source.dead else source.state
	if state != previous_state:
		previous_state = state
		state_clock = 0.0
	else: state_clock += maxf(dt,0.0)
	animation_state = state
	# These are the model's real limb pivots, duplicated with shared meshes.
	# A lethal cutting blow is deliberately cosmetic; no limb has collision.
	var limbs: Array[Node3D] = [left_arm, right_arm, left_leg, right_leg]
	if source.dead and source.dismembered and not dismember_processed:
		dismember_processed = true
		if Settings.gore_visible() and get_parent():
			var offsets := [-0.65, 0.65, -1.15, 1.15]
			for i in limbs.size():
				var original := limbs[i]
				if not original: continue
				var part := preload("res://scripts/experimental/detached_limb_25d.gd").new()
				get_parent().add_child(part)
				part.setup(original,source.dismember_direction.rotated(offsets[i]))
				original.visible = false
				detached_limbs.append(part)
			if not detached_limbs.is_empty():
				detached_limb = detached_limbs[0]
				# Do not consume gameplay RNG for a cosmetic sound.
				var sound := AudioStreamPlayer.new()
				sound.bus = "SFX"
				sound.stream = load("res://assets/audio/sfx/dismember.ogg")
				sound.volume_db = -3.0
				get_parent().add_child(sound)
				dismember_sound = sound
				sound.finished.connect(sound.queue_free)
				sound.play()
	if not Settings.gore_visible() and dismember_processed:
		if is_instance_valid(dismember_sound): dismember_sound.queue_free()
		for original in limbs:
			if original: original.visible = true
		for part in detached_limbs:
			if is_instance_valid(part): part.queue_free()
	var direction: Vector2 = preload("res://scripts/experimental/enemy_facing_25d.gd").direction(source,state)
	if direction.length_squared() > 0.01:
		last_angle = atan2(direction.x,direction.y)
	model.rotation.y = last_angle
	# Keep the health indicator camera-facing independent of the character's yaw.
	bar.global_basis = camera.global_basis.orthonormalized()
	bar.visible = not source.dead
	var fraction: float = clampf(source.hp / maxf(source.max_hp,0.001),0.0,1.0)
	bar_fill.scale.x = fraction
	bar_fill.position.x = -0.30*(1.0-fraction)
	var stride := 0.0
	var right_pose := -0.28
	var left_pose := 0.12
	var lean := 0.0
	var fall := 0.0
	var bob := 0.0
	if state == "death":
		fall = minf(state_clock * 3.5,1.35)
	elif state == "windup":
		var t: float = 1.0-clampf(source.timer/maxf(source.windup_total,0.001),0.0,1.0)
		# The simulation applies melee damage at windup -> recover, so the
		# forward contact pose must be reached before that transition.
		if t < 0.52:
			var s := smoothstep(0.0,1.0,t / 0.52)
			right_pose = lerpf(-0.28,-1.48,s)
			lean = lerpf(0.0,-0.20,s)
		else:
			var s := smoothstep(0.0,1.0,(t-0.52)/0.48)
			right_pose = lerpf(-1.48,0.72,s)
			lean = lerpf(-0.20,0.20,s)
	elif state == "recover":
		var t: float = 1.0-clampf(source.timer/maxf(source.recover,0.001),0.0,1.0)
		if t < 0.25:
			var s := smoothstep(0.0,1.0,t / 0.25)
			right_pose = lerpf(0.72,1.02,s)
			lean = lerpf(0.20,0.13,s)
		else:
			var s := smoothstep(0.0,1.0,(t-0.25)/0.75)
			right_pose = lerpf(1.02,-0.28,s)
			lean = lerpf(0.13,0.0,s)
	elif state == "dash":
		lean = 0.4
		stride = sin(clock*14.0)*0.4
	elif source.velocity.length() > 5.0:
		stride = sin(clock*9.0)*0.50
		left_pose -= stride*0.5
		bob = absf(sin(clock*9.0))*0.025
	else:
		bob = sin(clock*2.0)*0.008
	body.position.y = 0.58 + bob
	stance.rotation.x = fall
	body.rotation = Vector3(lean,0,0)
	head.rotation = Vector3(-lean*0.3,0,0)
	left_arm.rotation = Vector3(left_pose,0,0.10)
	right_arm.rotation = Vector3(right_pose + stride*0.3,0,-0.10)
	left_leg.rotation = Vector3(stride,0,0)
	right_leg.rotation = Vector3(-stride,0,0)
	left_knee.rotation.x = maxf(-stride,0.0)*0.6
	right_knee.rotation.x = maxf(stride,0.0)*0.6
	if source.kind == "lost":
		pose_melee_contact(source,Vector2(-0.804689,-0.818426),Vector3(-1.093794,1.896190,1.388826),Vector3(0,0,-0.50))
