extends "res://scripts/experimental/hero_25d.gd"
## A visual-only 3D projection of the real EchoGhost. It never owns hit detection,
## the playback clock, saves, or a duplicate simulation.
var spectral_materials: Array[StandardMaterial3D] = []
var spectral_tint := Color.WHITE
var configured := false
var visual_aim := 0.0
var echo_was_swinging := false
var echo_recover_remaining := 0.0
var echo_last_combo := 0
var echo_last_heavy := false
const ECHO_RECOVERY := 0.12

func _tint_meshes(node: Node) -> void:
	if node is MeshInstance3D and node.mesh:
		for i in node.mesh.get_surface_count():
			var original: Material = node.get_active_material(i)
			if not original is StandardMaterial3D: continue
			var material: StandardMaterial3D = original.duplicate()
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			material.cull_mode = BaseMaterial3D.CULL_DISABLED
			material.albedo_color = Color(
				lerpf(material.albedo_color.r, spectral_tint.r, 0.72),
				lerpf(material.albedo_color.g, spectral_tint.g, 0.72),
				lerpf(material.albedo_color.b, spectral_tint.b, 0.72), 0.62)
			material.emission_enabled = true
			material.emission = spectral_tint
			material.emission_energy_multiplier = 0.32
			if node.material_override != null:
				node.material_override = material
			else:
				node.set_surface_override_material(i, material)
			spectral_materials.append(material)
	for child in node.get_children(): _tint_meshes(child)

func _setup_spectral(source) -> void:
	if configured: return
	configured = true
	spectral_tint = Color(1.0,0.23,0.28) if source.is_in_group("hostile_echoes") else source.tint_color
	_tint_meshes(model)
	# Ethereal actors do not have an opaque physical ground shadow.
	for child in get_children():
		if child.get_script() == preload("res://scripts/experimental/ground_shadow_25d.gd"): child.visible = false

func _recorded_aim(source) -> float:
	if source._parry_timer > 0.0: return source._parry_angle
	if source._swing_active: return source._swing_aim
	if source.recording == null or source.recording.samples.is_empty(): return visual_aim
	var samples: Array = source.recording.samples
	var index := clampi(source._sample_idx,0,samples.size()-1)
	var a: Array = samples[index]
	var b: Array = samples[mini(index+1,samples.size()-1)]
	var f: float = clampf((source._time-float(a[0]))/maxf(float(b[0])-float(a[0]),0.001),0.0,1.0)
	return lerp_angle(float(a[3]),float(b[3]),f)

func sync_echo(source, pos: Vector3, dt: float) -> void:
	if not is_instance_valid(source): return
	_setup_spectral(source)
	actor = source
	set_armor_visual(str(source.visual_armor_id))
	position = pos
	visual_aim = _recorded_aim(source)
	rotation.y = atan2(cos(visual_aim),sin(visual_aim))
	phase_time += maxf(dt,0.0) * maxf(float(source.replay_speed),0.0)
	var weapon: String = {"broken_blade":"blade", "reaper":"scythe", "twin_daggers":"daggers", "abyssal_staff":"staff", "grave_sabre":"grave_sabre", "hunter_fang":"hunter_fang"}.get(source._swing_weapon,"blade")
	for key in weapons: weapons[key].visible = key == weapon and not source.dead
	weapon_pivot.rotation = Vector3(0.0,-rotation.y if weapon != "staff" else 0.0,-0.56)
	offhand.rotation = Vector3(0.0,-rotation.y,0.56)
	offhand.visible = weapon == "daggers" and not source.dead
	var stride := 0.0
	var arm := 0.0
	var swing := -0.22
	var lean := 0.0
	var body_twist := 0.0
	var left_spread := 0.10
	var right_spread := -0.10
	var tuck := 0.0
	var roll := 0.0
	var bob := sin(phase_time*2.3)*0.012
	animation_state = "idle"
	if source._swing_active:
		echo_was_swinging = true
		echo_recover_remaining = 0.0
	elif echo_was_swinging:
		echo_was_swinging = false
		echo_recover_remaining = ECHO_RECOVERY
	else:
		echo_recover_remaining = maxf(0.0,echo_recover_remaining-maxf(dt,0.0)*maxf(float(source.replay_speed),0.0))
	# A recorded dodge or dispersal interrupts the cosmetic recovery, just as it
	# interrupts the visible strike. Never delay the real replay state.
	if source.dead or source._finished or source.dispersed or source._current_state == "dodge":
		echo_was_swinging = false
		echo_recover_remaining = 0.0
	if source.dead or source._finished:
		animation_state = "death"
	elif source.dispersed:
		animation_state = "dispersed"
	elif source._parry_timer > 0.0:
		animation_state = "parry"
		var t: float = 1.0-clampf(source._parry_timer/source.ParryRules.DURATION,0.0,1.0)
		var strength: float = smoothstep(0.0,0.18,t) * (1.0-smoothstep(0.58,1.0,t))
		swing = lerpf(-0.22,-1.05,strength)
		arm = lerpf(0.0,-0.45,strength)
		lean = -0.12*strength
		body_twist = 0.24*strength
		right_spread = -0.55*strength-0.10
	elif source._swing_active:
		animation_state = "attack_active" if source._swing_timer <= 0.05 else "attack_windup"
		var windup := 0.09
		if source.recording and source._swing_event_idx >= 0 and source._swing_event_idx < source.recording.events.size():
			var attack_data: Dictionary = source.recording.events[source._swing_event_idx][2]
			windup = maxf(float(attack_data.get("windup",0.09)),0.001)
			echo_last_combo = maxi(int(attack_data.get("combo",0)),0)
			echo_last_heavy = bool(attack_data.get("heavy",false))
		var attack_phase := "windup" if source._swing_timer > 0.05 else "active"
		var progress: float = 1.0-clampf((source._swing_timer-0.05)/windup,0.0,1.0) if attack_phase == "windup" else 1.0-clampf(source._swing_timer/0.05,0.0,1.0)
		var pose: Dictionary = AttackPose.sample(weapon,attack_phase,progress,echo_last_combo,echo_last_heavy)
		swing = pose.right
		arm = pose.left
		lean = pose.lean
		body_twist = pose.twist
		left_spread = pose.left_z
		right_spread = pose.right_z
	elif source._current_state == "dodge" or (source.anim.animation == "dodge" and source.anim.is_playing()):
		animation_state = "dodge"
		var count := maxi(source.anim.sprite_frames.get_frame_count("dodge"),1)
		var progress: float = clampf((float(source.anim.frame) + source.anim.frame_progress)/float(count),0.0,1.0)
		roll = TAU * smoothstep(0.0,1.0,progress)
		tuck = sin(progress*PI)
		arm = -0.8*tuck
		swing = -0.22-0.8*tuck
	elif echo_recover_remaining > 0.0:
		animation_state = "attack_recover"
		var pose: Dictionary = AttackPose.sample(weapon,"recover",1.0-echo_recover_remaining/ECHO_RECOVERY,echo_last_combo,echo_last_heavy)
		swing = pose.right
		arm = pose.left
		lean = pose.lean
		body_twist = pose.twist
		left_spread = pose.left_z
		right_spread = pose.right_z
	elif source._current_state == "run":
		animation_state = "run"
		stride = sin(phase_time*11.0)*0.65
		arm = -stride*0.7
		bob = absf(sin(phase_time*11.0))*0.045
		lean = 0.1
	body.position.y = 0.70+bob
	roll_pivot.rotation.x = roll
	stance.rotation.x = 0.0
	body.rotation = Vector3(lean,body_twist,0)
	head.rotation = Vector3(-lean*0.35,-body_twist*0.35,0)
	left_arm.rotation = Vector3(arm,0,left_spread)
	right_arm.rotation = Vector3(swing+stride*0.35,0,right_spread)
	left_leg.rotation = Vector3(stride-0.38*tuck,0,0)
	right_leg.rotation = Vector3(-stride-0.38*tuck,0,0)
	left_knee.rotation.x = maxf(-stride,0.0)*0.75+0.95*tuck
	right_knee.rotation.x = maxf(stride,0.0)*0.75+0.95*tuck
	pose_armor(stride,tuck)
	if weapon in ["blade","grave_sabre","hunter_fang","daggers","scythe"] and source._swing_active and not source.dead and not source.dispersed:
		var attack_phase := "windup" if source._swing_timer > 0.05 else "active"
		var windup := 0.09
		if source.recording and source._swing_event_idx >= 0 and source._swing_event_idx < source.recording.events.size():
			windup = maxf(float(source.recording.events[source._swing_event_idx][2].get("windup",0.09)),0.001)
		var attack_progress: float = 1.0-clampf((source._swing_timer-0.05)/windup,0.0,1.0) if attack_phase == "windup" else 1.0-clampf(source._swing_timer/0.05,0.0,1.0)
		var is_left: bool = weapon == "daggers" and echo_last_combo % 2 == 1 and not echo_last_heavy
		var pivot := offhand if is_left else weapon_pivot
		var contact_weight := blade_contact_weight(attack_phase,attack_progress)
		if weapon == "daggers":
			var striking_arm := left_arm if is_left else right_arm
			striking_arm.rotation.x = lerpf(striking_arm.rotation.x,-0.35,contact_weight)
			striking_arm.rotation.z = lerpf(striking_arm.rotation.z,0.5 if is_left else -0.5,contact_weight)
		if weapon == "scythe": pose_scythe_contact(contact_weight)
		else: align_blade_contact(pivot,source._swing_aim,contact_weight)
	var alpha: float = clampf(float(source.modulate.a) * (0.12 if source.dispersed else 0.62),0.0,0.62)
	for mat in spectral_materials: mat.albedo_color.a = alpha
