extends CharacterBody2D
## Readable telegraphed enemy. Bosses reuse the controller with phase scaling.
var kind := "lost"
var boss := false
var dead := false
# Visual death metadata only. It never changes hitboxes, loot, or Echo timing.
var dismembered := false
var dismember_direction := Vector2.RIGHT
# Stable per-room spawn index used for deterministic loot; -1 means no drop.
var loot_ticket := -1
var hp := 1.0
var max_hp := 1.0
var damage := 10.0
var move_speed := 70.0
var reach := 45.0
var windup := 0.5
var recover := 0.5
var timer := 0.0
var windup_total := 0.0
var state := "chase"
var target = null
var attack_point := Vector2.ZERO
# Beast leap uses a fixed warned destination and continuous actual movement.
var leap_origin := Vector2.ZERO
var leap_destination := Vector2.ZERO
var leap_progress := 0.0
var sprite: AnimatedSprite2D
var phase := 1
var stagger := 0.0
var attack_count := 0
var chosen_pattern := "melee"
var summons := 0
var age := 0.0
var mirror_created := false
var dash_direction := Vector2.ZERO
var dash_time := 0.0
var dash_hits: Array = []
var recent_attack_kind := ""
var repeated_attacks := 0
var counter_ready := false
signal defeated(enemy)

func _ready() -> void:
	add_to_group("bosses" if boss else "enemies")
	collision_layer = 0
	collision_mask = 1
	var data: Dictionary = DB.BOSSES[kind] if boss else DB.ENEMIES[kind]
	max_hp = float(data["hp"]) * (1.0 if boss else float(GameState.stats.get("enemy_hp_mult", 1.0)))
	hp = max_hp
	damage = float(data["dmg"])
	move_speed = float(data["speed"])
	reach = 85.0 if boss else float(data["attack_range"])
	windup = 0.8 if boss else float(data["windup"])
	recover = 0.9 if boss else float(data["recover"])
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 15 if boss else 8
	col.shape = shape
	add_child(col)
	sprite = AnimatedSprite2D.new()
	sprite.scale = Vector2.ONE * (1.55 if boss else 1.25)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var folder := "bosses" if boss else "enemies"
	var animations := ["idle", "attack", "death"]
	if boss: animations.append_array(["idle_p2", "idle_p3"])
	for animation in animations:
		var file := "res://assets/sprites/%s/%s_%s.png" % [folder, kind, animation]
		var tex: Texture2D = load(file)
		if tex == null: continue
		frames.add_animation(animation)
		var count := 5 if boss and animation == "death" else 4
		frames.set_animation_speed(animation, 7.0)
		frames.set_animation_loop(animation, animation.begins_with("idle"))
		for i in count:
			var part := AtlasTexture.new()
			part.atlas = tex
			part.region = Rect2(i * tex.get_width() / count, 0, tex.get_width() / count, tex.get_height())
			frames.add_frame(animation, part)
	sprite.sprite_frames = frames
	sprite.play("idle")
	if kind == "wraith": sprite.modulate.a = 0.30
	# Grounding shadow is independent of the silhouette and never hides telegraphs.
	var shadow := Polygon2D.new()
	var radius_x := 43.0 if boss else 16.0
	var radius_y := 11.0 if boss else 5.0
	var points := PackedVector2Array()
	for i in 20:
		var angle := TAU * float(i) / 20.0
		points.append(Vector2(cos(angle) * radius_x, sin(angle) * radius_y))
	shadow.polygon = points
	shadow.color = Color(0.01, 0.008, 0.015, 0.42)
	shadow.position = Vector2(0, 24 if boss else 15)
	shadow.z_index = -1
	add_child(shadow)
	add_child(sprite)
	if boss and kind == "hollow_knight":
		var hero = get_tree().get_first_node_in_group("player")
		if hero and hero.has_signal("attacked"): hero.attacked.connect(_observe_player_attack)
	queue_redraw()

# Single source of truth for both the melee hit and the warning glyph.
# Only basic melee from standard enemies and the Executioner is parryable.
# No projectile, charge, counter, area or other boss attack is parryable yet.
func melee_is_parryable() -> bool:
	return chosen_pattern == "melee" and (not boss or kind == "executioner")

# Shared geometry describes the actual combat rules and the rendered warnings.
func melee_warning_arc() -> float:
	return 1.35 if kind == "lost" else (0.75 if kind == "hunter" else 1.0)

func dash_duration() -> float:
	return 0.22 if kind == "hunter" else (0.38 if kind == "abomination" else 0.32)

func dash_speed() -> float:
	return 740.0 if kind == "hunter" else (500.0 if kind == "abomination" else 650.0)

# The final fixed physics tick can overshoot nominal dash time by one step.
# Warn conservatively; a wall can stop the real dash sooner.
func dash_warning_distance() -> float:
	return dash_speed() * (dash_duration() + 1.0 / maxf(1.0, float(Engine.physics_ticks_per_second)))

func projectile_angles() -> Array[float]:
	var result: Array[float] = []
	var angle := (attack_point - global_position).angle()
	var count := 1 if chosen_pattern == "shot" else (5 if phase >= 3 else 3)
	for i in count: result.append(angle + (i - (count - 1) / 2.0) * 0.24)
	return result

func _draw() -> void:
	if state == "windup":
		var direction := (attack_point - global_position).normalized()
		if direction.length_squared() < 0.001: direction = Vector2.RIGHT
		var progress := 1.0 - clampf(timer / maxf(windup_total,0.001),0.0,1.0)
		if chosen_pattern == "charge":
			var end := direction * dash_warning_distance()
			var side := direction.orthogonal() * 38.0
			var fill := PackedVector2Array([-side,side,end+side,end-side])
			draw_colored_polygon(fill,Color(0.82,0.17,0.10,0.08 + progress * 0.08))
			draw_line(-side,end-side,Color(1.0,0.48,0.24,0.75),2.0)
			draw_line(side,end+side,Color(1.0,0.48,0.24,0.75),2.0)
			draw_arc(Vector2.ZERO,38.0,direction.angle()+PI/2.0,direction.angle()+3.0*PI/2.0,24,Color(1.0,0.48,0.24,0.75),2.0)
			draw_arc(end,38.0,direction.angle()-PI/2.0,direction.angle()+PI/2.0,24,Color(1.0,0.48,0.24,0.75),2.0)
			# Filled progress line is a timer, not a moving hitbox.
			draw_line(Vector2.ZERO,end*progress,Color(1.0,0.72,0.40,0.75),2.0)
		elif chosen_pattern in ["volley", "shot"]:
			for angle in projectile_angles():
				var ray := Vector2.from_angle(angle)
				var side := ray.orthogonal() * 18.0
				var end := ray * 1018.0
				draw_line(-side,end-side,Color(1.0,0.35,0.29,0.20),1.0)
				draw_line(side,end+side,Color(1.0,0.35,0.29,0.20),1.0)
				draw_line(Vector2.ZERO,end,Color(1.0,0.35,0.29,0.50+progress*0.30),2.0)
		elif chosen_pattern in ["melee", "counter"]:
			var arc := melee_warning_arc()
			var radius := reach + 12.0
			var start := direction.angle()-arc
			var end := direction.angle()+arc
			var shape := PackedVector2Array([Vector2.ZERO])
			for i in 33: shape.append(Vector2.from_angle(lerpf(start,end,float(i)/32.0))*radius)
			draw_colored_polygon(shape,Color(0.85,0.19,0.12,0.08+progress*0.08))
			var edge := Color(1.0,0.40,0.24,0.88)
			draw_arc(Vector2.ZERO,radius,start,end,32,edge,2.5)
			draw_line(Vector2.ZERO,Vector2.from_angle(start)*radius,Color(edge.r,edge.g,edge.b,0.48),1.5)
			draw_line(Vector2.ZERO,Vector2.from_angle(end)*radius,Color(edge.r,edge.g,edge.b,0.48),1.5)
			# A distinct diamond marks only attacks that the same hit logic allows
			# the player to parry; colour alone is never the only distinction.
			if melee_is_parryable():
				var tip := direction * (radius + 12.0)
				var side := direction.orthogonal()
				var points := [tip-direction*7.0,tip+side*6.0,tip+direction*7.0,tip-side*6.0]
				for i in 4: draw_line(points[i],points[(i+1)%4],Color(0.72,0.92,1.0,0.98),2.0)
				draw_line(tip-direction*3.0,tip+direction*3.0,Color(0.72,0.92,1.0,0.98),1.5)
	if not dead and not boss:
		draw_rect(Rect2(-20, -28, 40, 3), Color(0.14,0.07,0.08))
		draw_rect(Rect2(-20, -28, 40 * maxf(0.0, hp/max_hp), 3), Color(0.8,0.2,0.2))

func _observe_player_attack(_combo: int, _aim: float, heavy: bool) -> void:
	if dead or phase < 3: return
	var attack_type := "heavy" if heavy else "light"
	if attack_type == recent_attack_kind: repeated_attacks += 1
	else:
		recent_attack_kind = attack_type
		repeated_attacks = 1
	if repeated_attacks >= 3: counter_ready = true

func _physics_process(delta: float) -> void:
	if dead: return
	age += delta
	if kind in ["wraith", "cultist"]: sprite.position.y = sin(age * (3.4 if kind == "wraith" else 2.2)) * (3.0 if kind == "wraith" else 1.0)
	if kind == "wraith": sprite.modulate.a = 0.30 if _is_ethereal() else 0.90
	if stagger > 0:
		stagger -= delta
		return
	timer -= delta
	var choices := get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("echoes")
	if state == "dash":
		_execute_dash(delta, choices)
		queue_redraw()
		return
	var nearest := INF
	target = null
	for candidate in choices:
		if not is_instance_valid(candidate) or candidate.dead or (candidate.is_in_group("echoes") and candidate.dispersed): continue
		var d: float = global_position.distance_to(candidate.global_position)
		if d < nearest:
			nearest = d
			target = candidate
	if target == null: return
	sprite.flip_h = target.global_position.x < global_position.x
	match state:
		"chase":
			# The cultist yields ground before casting, but can fight from a wall.
			if kind == "cultist" and nearest < 115.0:
				velocity = (global_position - target.global_position).normalized() * move_speed
				move_and_slide()
				if get_slide_collision_count() == 0:
					queue_redraw()
					return
			var next_pattern := _choose_pattern(nearest)
			var required_range := reach
			if boss:
				required_range = preload("res://scripts/bosses/patterns.gd").initiation_range(next_pattern, reach)
			elif next_pattern == "shot": required_range = reach
			elif next_pattern in ["impact", "rupture"]: required_range = 170.0
			elif next_pattern == "charge": required_range = 330.0
			if nearest <= required_range:
				_start_windup(next_pattern)
			else:
				var direction: Vector2 = (target.global_position - global_position).normalized()
				if kind == "hunter" and nearest > reach * 1.7:
					direction = (direction + direction.orthogonal() * 0.6 * sin(age * 1.5)).normalized()
				velocity = direction * move_speed * (1.0 + (phase - 1) * 0.12)
				move_and_slide()
		"windup":
			if kind == "abyssal_beast" and chosen_pattern == "leap":
				# The visual proxy and the actual combat body share this position.
				# No contact damage is added along the trajectory: the fixed landing
				# zone remains the sole source of the warned impact damage.
				var elapsed := 1.0-clampf(timer/maxf(windup_total,0.001),0.0,1.0)
				leap_progress = smoothstep(0.45,1.0,elapsed)
				global_position = leap_origin.lerp(leap_destination,leap_progress)
			if timer <= 0:
				_resolve_windup(choices)
			elif timer <= windup_total * 0.5:
				sprite.frame = 1
		"recover":
			if timer <= 0:
				state = "chase"
				sprite.play(_idle_animation())
	queue_redraw()

func _idle_animation() -> String:
	if boss and phase >= 3: return "idle_p3"
	if boss and phase >= 2: return "idle_p2"
	return "idle"

func _choose_pattern(distance: float) -> String:
	if boss:
		return preload("res://scripts/bosses/patterns.gd").select(kind, phase, attack_count + 1, distance, get_tree().get_nodes_in_group("echoes").size(), counter_ready)
	if kind == "hunter" and distance > 85.0 and (attack_count + 1) % 2 == 0: return "charge"
	if kind == "cultist": return "impact" if (attack_count + 1) % 3 == 0 else "shot"
	if kind == "brute" and (attack_count + 1) % 2 == 0: return "impact"
	if kind == "abomination" and (attack_count + 1) % 3 == 0: return "rupture"
	if kind == "abomination" and distance > 100.0 and (attack_count + 1) % 2 == 0: return "charge"
	return "melee"

func _start_windup(pattern: String) -> void:
	state = "windup"
	chosen_pattern = pattern
	attack_count += 1
	attack_point = target.global_position
	leap_progress = 0.0
	if kind == "abyssal_beast" and pattern == "leap":
		leap_origin = global_position
		leap_destination = Vector2(clampf(attack_point.x,55.0,1225.0),clampf(attack_point.y,55.0,665.0))
	timer = windup / (1.0 + (phase - 1) * 0.10)
	if pattern == "counter":
		timer = maxf(0.38, timer * 0.7)
		counter_ready = false
		repeated_attacks = 0
	windup_total = timer
	sprite.play("attack")
	sprite.pause()
	sprite.frame = 0
	if pattern == "requiem":
		_start_requiem_zones()
	if pattern in ["sentence", "rift", "crown"]:
		_start_signature_zones(pattern)
	if pattern == "rupture":
		var side := (attack_point - global_position).normalized().orthogonal()
		for index in 2:
			var zone = preload("res://scripts/enemies/danger_zone.gd").new()
			zone.position = attack_point + side * (-48.0 if index == 0 else 48.0)
			zone.radius = 48.0
			zone.delay = timer + index * 0.28
			zone.damage = damage * 0.75
			zone.source = self
			zone.warning_color = Color(0.9,0.35,0.44,0.9)
			get_parent().add_child(zone)
	if pattern in ["impact", "leap"]:
		var zone = preload("res://scripts/enemies/danger_zone.gd").new()
		zone.position = attack_point
		zone.radius = 105.0 if kind == "abyssal_beast" else (90.0 if boss else 62.0)
		zone.delay = timer
		zone.damage = damage
		zone.source = self
		get_parent().add_child(zone)
	AudioMgr.sfx("telegraph", 0.1, -12)

func _start_signature_zones(pattern: String) -> void:
	# Snapshot targets at windup. No moving hitboxes: players can read and dodge.
	var points: Array[Vector2] = []
	var echoes := get_tree().get_nodes_in_group("echoes")
	if pattern == "sentence":
		for echo in echoes:
			if is_instance_valid(echo) and not echo.dead and not echo.dispersed:
				points.append(echo.global_position)
				if points.size() >= 2: break
		points.append(attack_point)
	elif pattern == "rift":
		for echo in echoes:
			if is_instance_valid(echo) and not echo.dead and not echo.dispersed:
				points.append(echo.global_position)
				break
		if points.is_empty(): points.append(attack_point)
	else: # The crown traps the target between four small marked circles.
		for offset in [Vector2(105,0),Vector2(-105,0),Vector2(0,105),Vector2(0,-105)]:
			points.append(attack_point + offset)
	var placed: Array[Vector2] = []
	for point in points:
		if pattern == "sentence":
			var overlaps := false
			for previous in placed:
				if previous.distance_to(point) < 125.0: overlaps = true
			if overlaps: continue
		placed.append(point)
		var zone = preload("res://scripts/enemies/danger_zone.gd").new()
		zone.position = Vector2(clampf(point.x,55,1225),clampf(point.y,55,665))
		zone.radius = 58.0 if pattern == "crown" else (92.0 if pattern == "rift" else 68.0)
		zone.delay = timer
		zone.damage = damage * (0.85 if pattern == "sentence" else 0.8)
		zone.source = self
		if pattern == "rift":
			zone.echo_damage_mult = 1.35
			zone.echo_dispersal = 5.0
			zone.warning_color = Color(0.72,0.48,1.0,0.95)
		elif pattern == "crown": zone.warning_color = Color(1.0,0.78,0.34,0.95)
		get_parent().add_child(zone)

func _start_requiem_zones() -> void:
	# Three beats in a cross: centre, horizontal, then vertical. All positions
	# snapshot the target at the windup, each has a real readable warning, and
	# the existing danger zone owns hits, Echo damage, stagger and cancellation.
	var offsets := [Vector2.ZERO,Vector2(-105,0),Vector2(105,0),Vector2(0,-105),Vector2(0,105)]
	for i in offsets.size():
		var zone = preload("res://scripts/enemies/danger_zone.gd").new()
		var point: Vector2 = attack_point + offsets[i]
		zone.position = Vector2(clampf(point.x,55.0,1225.0),clampf(point.y,55.0,665.0))
		zone.radius = 50.0
		var beat := 0 if i == 0 else (1 if i <= 2 else 2)
		zone.delay = timer + float(beat) * 0.34
		zone.damage = damage * 0.72
		zone.source = self
		zone.warning_color = Color(0.72,0.82,1.0,0.94)
		get_parent().add_child(zone)

func _resolve_windup(choices: Array) -> void:
	state = "recover"
	timer = recover
	sprite.play("attack")
	sprite.frame = 2
	match chosen_pattern:
		"impact", "sentence", "rift", "crown", "rupture", "requiem": pass # zones independently warn and resolve
		"leap":
			global_position = leap_destination if kind == "abyssal_beast" else Vector2(clampf(attack_point.x, 55.0, 1225.0), clampf(attack_point.y, 55.0, 665.0))
			leap_progress = 1.0
		"charge":
			state = "dash"
			dash_time = dash_duration()
			dash_direction = (attack_point - global_position).normalized()
			dash_hits.clear()
		"volley", "shot":
			var angles := projectile_angles()
			var count := angles.size()
			for angle in angles:
				var bolt = preload("res://scripts/player/soul_bolt.gd").new()
				bolt.dir = Vector2.from_angle(angle)
				bolt.from_player = false
				bolt.dmg = damage * (1.0 if count == 1 else 0.7)
				get_parent().add_child(bolt)
				bolt.global_position = global_position
		_:
			for victim in choices:
				if not is_instance_valid(victim) or victim.dead: continue
				var diff: Vector2 = victim.global_position - global_position
				var attack_arc := melee_warning_arc()
				if diff.length() <= reach + 12 and absf(wrapf(diff.angle() - (attack_point - global_position).angle(), -PI, PI)) < attack_arc:
					victim.take_damage(damage, self, {"parryable": melee_is_parryable()})
					if boss and phase >= 2 and victim.is_in_group("echoes"): victim.disperse(3.0)

func _execute_dash(delta: float, choices: Array) -> void:
	dash_time -= delta
	velocity = dash_direction * dash_speed()
	move_and_slide()
	for victim in choices:
		if not is_instance_valid(victim) or victim.dead or victim in dash_hits: continue
		if victim.global_position.distance_to(global_position) < 38.0:
			dash_hits.append(victim)
			victim.take_damage(damage * 0.85, self, {"charge": true})
			if boss and victim.is_in_group("echoes"): victim.disperse(2.5)
	if dash_time <= 0.0 or get_slide_collision_count() > 0:
		state = "recover"
		timer = recover
		velocity = Vector2.ZERO

func _is_ethereal() -> bool:
	# Transparent only while pursuing, never during a telegraphed attack/recovery.
	return kind == "wraith" and state == "chase" and fmod(age, 3.5) < 1.0

func take_damage(amount: float, _source, info: Dictionary = {}) -> void:
	if dead or _is_ethereal(): return
	hp -= amount
	if amount > 0.0 and is_inside_tree():
		var impact = preload("res://scripts/vfx/impact_feedback.gd").new()
		impact.tint = Color(0.55,0.85,1.0,0.95) if info.get("echo", false) else Color(1.0,0.78,0.48,0.95)
		if is_instance_valid(_source) and _source is Node2D:
			impact.direction = (global_position - _source.global_position).normalized()
		get_parent().add_child(impact)
		impact.global_position = global_position
	if Settings.blood_enabled and is_inside_tree():
		var blood = preload("res://scripts/vfx/blood.gd").new()
		blood.intensity = 1.5 if is_in_group("bosses") else 1.0
		get_parent().add_child(blood)
		blood.global_position = global_position
	if info.get("echo", false): GameState.record_stat("echo_hits", 1)
	if info.get("heavy", false): stagger = 0.12
	if boss:
		var next_phase := 1
		var phases: Array = DB.BOSSES[kind]["phases"]
		for i in range(1, phases.size()):
			if hp / max_hp <= float(phases[i]["at"]): next_phase = i + 1
		if next_phase > phase:
			phase = next_phase
			if hp > 0 and state == "chase": sprite.play(_idle_animation())
			AudioMgr.sfx("boss_roar")
			if hp > 0 and ((kind == "hollow_knight" and phase >= 2) or (kind == "hollow_king" and phase >= 4)) and not mirror_created:
				spawn_recorded_reflection()
			if hp > 0 and kind == "hollow_king":
				# A single heavy hit can cross several thresholds. Spawn every guard
				# owed by the reached phase, rather than losing skipped phase events.
				var owed := mini(phase - 1, 2)
				while summons < owed:
					var side := 1.0 if summons == 0 else -1.0
					summons += 1
					var guard = load("res://scripts/enemies/fighter.gd").new()
					guard.kind = "lost"
					guard.position = position + Vector2(65.0 * side, 50)
					get_parent().add_child(guard)
					guard.defeated.connect(func(enemy): get_tree().call_group("game", "_enemy_defeated", enemy))
	sprite.modulate = Color(2, 1.3, 1.3)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	if hp <= 0:
		# Cosmetic dismemberment is limited to supported corporeal 2.5D models.
		# Spectral enemies, bosses and magic are not eligible.
		if Settings.gore_visible() and not boss and kind in ["lost", "hunter", "brute"] and bool(info.get("dismember_cut",false)):
			dismembered = true
			if is_instance_valid(_source) and _source is Node2D:
				var impulse: Vector2 = global_position - _source.global_position
				if impulse.length_squared() > 0.001: dismember_direction = impulse.normalized()
		if boss and info.get("echo", false): GameState.award("echo_kill")
		dead = true
		sprite.play("death")
		AudioMgr.sfx("enemy_die")
		GameState.record_stat("kills", 1)
		defeated.emit(self)
		await get_tree().create_timer(0.6).timeout
		queue_free()

func apply_freeze(duration: float) -> void:
	stagger = maxf(stagger, duration)

func apply_slow(amount: float, duration: float) -> void:
	var old_speed := move_speed
	move_speed = old_speed * (1.0 - clampf(amount, 0.0, 0.8))
	await get_tree().create_timer(duration).timeout
	if is_inside_tree(): move_speed = old_speed

func apply_knockback(impulse: Vector2) -> void:
	if boss: return
	velocity = impulse
	move_and_slide()

# The knight corrupts an actual echo from this arena. No recording = no copy.
func spawn_recorded_reflection() -> void:
	var echoes := get_tree().get_nodes_in_group("echoes")
	if echoes.is_empty(): return
	var original = echoes[0]
	if not is_instance_valid(original) or original.recording == null: return
	if original.recording.samples.is_empty(): return
	var reflection = load("res://scripts/bosses/mirror_echo.gd").new()
	reflection.setup(original.recording, 0, original.room_origin, {})
	get_parent().add_child(reflection)
	var first: Array = original.recording.samples[0]
	reflection.global_position = original.room_origin + Vector2(float(first[1]), float(first[2]))
	mirror_created = true
