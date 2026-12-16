extends Node3D
## Articulated Blender-authored low-poly model; visual only, no collision.
## The running 2D character owns movement, aim, attack timings and hit detection.
const AttackPose = preload("res://scripts/experimental/attack_pose_25d.gd")
var actor
var model_scene: PackedScene = preload("res://assets/models/ashen_hero.glb")
var model: Node3D
var roll_pivot: Node3D
var body: Node3D
var base_body_height := 0.70
var head: Node3D
var stance: Node3D
var weapon_pivot: Node3D
var offhand: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_knee: Node3D
var right_knee: Node3D
var weapons := {}
var armor_parts := {}
var displayed_armor := ""
var base_cloak: Node3D
var base_mantle: Node3D
var phase_time := 0.0
var last_state := -1
var animation_state := "idle"

func _ready() -> void:
	# Pivot near the centre of the body avoids orbiting around the feet in a roll.
	roll_pivot = Node3D.new()
	roll_pivot.position.y = 0.78
	add_child(roll_pivot)
	model = model_scene.instantiate()
	roll_pivot.add_child(model)
	model.position.y = -0.78
	body = model.find_child("BodyPivot", true, false)
	base_body_height = body.position.y
	head = model.find_child("HeadPivot", true, false)
	stance = model.find_child("AshenHero", true, false)
	base_cloak = model.find_child("Split travelling cloak",true,false)
	base_mantle = model.find_child("Mantle",true,false)
	weapon_pivot = model.find_child("WeaponPivot", true, false)
	# The grip must pass through the hand, not float in front of it.
	# Both are authored as children of the same arm pivot in the GLB.
	weapon_pivot.position = model.find_child("Right hand", true, false).position
	weapon_pivot.rotation.z = -0.56
	offhand = model.find_child("Weapon_offhand", true, false)
	offhand.position = model.find_child("Left hand", true, false).position
	offhand.rotation.z = 0.56
	add_child(preload("res://scripts/experimental/ground_shadow_25d.gd").new())
	left_arm = model.find_child("LeftArmPivot", true, false)
	right_arm = model.find_child("RightArmPivot", true, false)
	left_leg = model.find_child("LeftLegPivot", true, false)
	right_leg = model.find_child("RightLegPivot", true, false)
	left_knee = model.find_child("LeftKneePivot", true, false)
	right_knee = model.find_child("RightKneePivot", true, false)
	armor_parts = preload("res://scripts/experimental/armor_art_25d.gd").build(body,left_arm,right_arm)
	for weapon in ["blade", "scythe", "daggers", "staff"]:
		weapons[weapon] = model.find_child("Weapon_" + weapon, true, false)
	for weapon in ["grave_sabre", "hunter_fang"]:
		var rare_weapon := preload("res://scripts/experimental/rare_weapon_25d.gd").build(weapon)
		weapon_pivot.add_child(rare_weapon)
		weapons[weapon] = rare_weapon

func set_armor_visual(id: String) -> void:
	var next := id if armor_parts.has(id) else ""
	if displayed_armor == next: return
	displayed_armor = next
	# The Hunter cloak replaces the original cloth rather than fighting it for
	# the same space. Each model (including Echo) changes only its own meshes.
	if base_cloak: base_cloak.visible = next != "hunter_mantle"
	if base_mantle: base_mantle.visible = next != "hunter_mantle"
	for key in armor_parts:
		for node in armor_parts[key]: node.visible = key == next

func pose_armor(stride: float, tuck: float) -> void:
	if displayed_armor != "hunter_mantle": return
	var cloak: Node3D = armor_parts.hunter_mantle[0].get_node("Tattered green cloak")
	# A bounded cosmetic lift follows the real locomotion and roll pose.
	cloak.rotation.x = -0.025 - 0.10*absf(stride) - 0.15*clampf(tuck,0.0,1.0)
	cloak.rotation.z = 0.025*stride

# Cosmetic correction for sword and dagger blades. The simulation still chooses
# and damages targets; this aims the blade along the centre of that attack arc.
# Blend in before the real hit and out during the active animation, keeping the
# grip fixed at the hand. No target position or combat state is modified.
func align_blade_contact(pivot: Node3D, aim: float, strength: float) -> void:
	if strength <= 0.0: return
	var aim2 := Vector2.from_angle(aim)
	var destination := global_position + Vector3(aim2.x,0,aim2.y)*(45.0/64.0)
	var from_hand := destination - pivot.global_position
	from_hand.y = 0.0
	if from_hand.length_squared() < 0.0001: return
	var before := pivot.global_basis.orthonormalized()
	var correction := Quaternion(before.y.normalized(),from_hand.normalized())
	var final_basis := Basis(correction)*before
	pivot.global_basis = before.slerp(final_basis,clampf(strength,0.0,1.0)).orthonormalized()

# A scythe strikes with its curved crescent, not the pole. This contact
# pose is relative to the actor, so it rotates with the actual aim direction.
func pose_scythe_contact(weight: float) -> void:
	if weight <= 0.0: return
	right_arm.rotation.x = lerpf(right_arm.rotation.x,-0.168289,weight)
	right_arm.rotation.z = lerpf(right_arm.rotation.z,0.597926,weight)
	var start := weapon_pivot.basis.orthonormalized()
	var contact := Basis.from_euler(Vector3(0.403702,-1.588575,-0.450549))
	weapon_pivot.basis = start.slerp(contact,clampf(weight,0.0,1.0)).orthonormalized()

static func blade_contact_weight(attack_phase: String, progress: float) -> float:
	if attack_phase == "windup": return smoothstep(0.55,1.0,progress)
	if attack_phase == "active": return 1.0-smoothstep(0.0,0.45,progress)
	return 0.0

func sync(source, pos: Vector3, dt: float) -> void:
	if not is_instance_valid(source): return
	actor = source
	set_armor_visual(str(source.visual_armor_id))
	position = pos
	# Front of the Blender mesh is +Z after glTF conversion.
	var facing: Vector2 = source.dodge_dir if source.dodging and source.dodge_dir.length_squared() > 0.001 else Vector2.from_angle(source.parry_angle if source.state == source.S.PARRY else source.aim_angle)
	rotation.y = atan2(facing.x, facing.y)
	if source.state != last_state:
		phase_time = 0.0
		last_state = source.state
	else: phase_time += maxf(dt, 0.0)
	var w: String = {"broken_blade":"blade", "reaper":"scythe", "twin_daggers":"daggers", "abyssal_staff":"staff", "grave_sabre":"grave_sabre", "hunter_fang":"hunter_fang"}.get(source.weapon_id,"blade")
	for key in weapons: weapons[key].visible = key == w and not source.dead
	var equipped_index: int = GameState.equipped_weapon_index
	var rare_on: bool = equipped_index >= 0 and equipped_index < GameState.loot_bag.size() and preload("res://scripts/loot/loot_data.gd").is_weapon(GameState.loot_bag[equipped_index]) and GameState.loot_bag[equipped_index].weapon == source.weapon_id
	for key in ["grave_sabre", "hunter_fang"]:
		var aura = weapons[key].get_node("RareGlow")
		aura.visible = rare_on and key == w and not source.dead
		if aura.visible:
			var fade := 0.10 + 0.10*(0.5+0.5*sin(phase_time*2.2))
			for shape in aura.get_children(): shape.transparency = fade
	# Rotate the blade about its shaft toward the fixed camera: it preserves the
	# attack direction but avoids an unreadable edge-on silhouette in side aim.
	weapon_pivot.rotation = Vector3(0.0,-rotation.y if w != "staff" else 0.0,-0.56)
	offhand.rotation = Vector3(0.0,-rotation.y,0.56)
	offhand.visible = w == "daggers" and not source.dead
	var stride := 0.0
	var lean := 0.0
	var body_twist := 0.0
	var left_spread := 0.10
	var right_spread := -0.10
	var arm_swing := 0.0
	var weapon_swing := -0.22
	var tilt := 0.0
	var bob := 0.0
	var roll_angle := 0.0
	var tuck := 0.0
	animation_state = "idle"
	if source.dead:
		animation_state = "death"
		tilt = minf(phase_time * 3.0, 1.35)
	elif source.dodging:
		animation_state = "dodge"
		# Progress is tied to the actual dodge clock and direction, not render FPS.
		var progress: float = 1.0 - clampf(source.dodge_timer / source.DODGE_DURATION,0.0,1.0)
		roll_angle = TAU * smoothstep(0.0,1.0,progress)
		tuck = sin(progress * PI)
		arm_swing = -0.8*tuck
		weapon_swing = -0.22 - 0.8*tuck
	elif source.state == source.S.PARRY:
		animation_state = "parry"
		var t: float = 1.0-clampf(source.parry_timer/source.PARRY_DURATION,0.0,1.0)
		var strength: float = smoothstep(0.0,0.18,t) * (1.0-smoothstep(0.58,1.0,t))
		weapon_swing = lerpf(-0.22,-1.05,strength)
		arm_swing = lerpf(0.0,-0.45,strength)
		lean = -0.12*strength
		body_twist = 0.24*strength
		right_spread = -0.55*strength-0.10
	elif source.attacking:
		animation_state = "attack_" + source.attack_phase
		var weapon: Dictionary = source._wpn()
		var duration := 0.001
		match source.attack_phase:
			"windup": duration = (float(weapon.windup) + (0.22 if source.heavy_pending else 0.0)) / maxf(float(source.stats.get("atk_speed_mult",1.0)),0.001)
			"active": duration = float(weapon.active)
			"recover": duration = float(weapon.recover)
		var t: float = 1.0-clampf(source.attack_timer/maxf(duration,0.001),0.0,1.0)
		var pose: Dictionary = AttackPose.sample(w,source.attack_phase,t,source.combo_index,source.heavy_pending)
		weapon_swing = pose.right
		arm_swing = pose.left
		lean = pose.lean
		body_twist = pose.twist
		left_spread = pose.left_z
		right_spread = pose.right_z
	elif source.state == source.S.HURT:
		animation_state = "hurt"
		lean = -0.28
		arm_swing = -0.5
	elif source.state == source.S.CAST:
		animation_state = "cast"
		arm_swing = -1.15
		weapon_swing = -0.9
	elif source.velocity.length() > 8.0:
		animation_state = "run"
		stride = sin(phase_time*11.0)*0.65
		arm_swing = -stride * 0.7
		bob = absf(sin(phase_time*11.0))*0.045
		lean = 0.10
	else:
		bob = sin(phase_time*2.3)*0.012
	body.position.y = base_body_height + bob
	roll_pivot.rotation.x = roll_angle
	stance.rotation.x = tilt
	body.rotation = Vector3(lean,body_twist,0)
	head.rotation = Vector3(-lean*0.35,-body_twist*0.35,0)
	left_arm.rotation = Vector3(arm_swing,0,left_spread)
	right_arm.rotation = Vector3(weapon_swing + stride*0.35,0,right_spread)
	left_leg.rotation = Vector3(stride - 0.38*tuck,0,0)
	right_leg.rotation = Vector3(-stride - 0.38*tuck,0,0)
	left_knee.rotation.x = maxf(-stride,0.0)*0.75 + 0.95*tuck
	right_knee.rotation.x = maxf(stride,0.0)*0.75 + 0.95*tuck
	pose_armor(stride,tuck)
	if w in ["blade","grave_sabre","hunter_fang","daggers","scythe"] and source.attacking:
		var attack_duration := 0.001
		if source.attack_phase == "windup": attack_duration = (float(source._wpn().windup) + (0.22 if source.heavy_pending else 0.0)) / maxf(float(source.stats.get("atk_speed_mult",1.0)),0.001)
		elif source.attack_phase == "active": attack_duration = float(source._wpn().active)
		var attack_progress: float = 1.0-clampf(source.attack_timer/maxf(attack_duration,0.001),0.0,1.0)
		var is_left: bool = w == "daggers" and source.combo_index % 2 == 1 and not source.heavy_pending
		var pivot := offhand if is_left else weapon_pivot
		var contact_weight := blade_contact_weight(source.attack_phase,attack_progress)
		if w == "daggers":
			var striking_arm := left_arm if is_left else right_arm
			striking_arm.rotation.x = lerpf(striking_arm.rotation.x,-0.35,contact_weight)
			striking_arm.rotation.z = lerpf(striking_arm.rotation.z,0.5 if is_left else -0.5,contact_weight)
		if w == "scythe": pose_scythe_contact(contact_weight)
		else: align_blade_contact(pivot,source.aim_angle,contact_weight)
