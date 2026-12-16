extends CharacterBody2D
## EchoGhost: replays a recorded run within the same room.
## Interpolates keyframes, fires recorded events as real attacks.
## Has its own HP; can be dispersed by boss attacks; limited aim adaptation.

var recording = null          # EchoRecorder instance
var ghost_index: int = 0      # which attempt (0-based) -> tint hue
var tint_color := Color(0.5, 0.8, 1.0)

var hp: float = 60.0
var max_hp: float = 60.0
var dead: bool = false
var dispersed: bool = false
var _dispersed_timer: float = 0.0
var _time: float = 0.0
var _finished: bool = false
var _sample_idx: int = 0
var _event_idx: int = 0
var _attack_cooldown := {}
var _hit_enemies := {}        # swing_id -> [enemies hit] (per event idx)
var _invuln: float = 0.0
const ParryRules = preload("res://scripts/player/parry_rules.gd")
var _parry_timer := 0.0 # remaining replay-time seconds, not wall-clock seconds
var _parry_angle := 0.0
var _parry_consumed := false

# stats
var dmg_mult := 1.0
var speed_mult := 1.0
var replay_speed := 1.0
var room_origin := Vector2.ZERO

var anim: AnimatedSprite2D
var weapon_sprite: Sprite2D
var visual_armor_id := ""
var facing_right := true
var _current_state := "idle"
var _prev_state := "idle"
var _state_time := 0.0
var _swing_active := false
var _swing_event_idx := -1
var _swing_timer := 0.0
var _swing_aim := 0.0
var _swing_heavy := false
var _swing_reach := 62.0
var _swing_damage := 12.0
var _swing_arc := 1.2
var _swing_pierce := false
var _swing_bolt_speed := 500.0
var _swing_ranged := false
var _swing_launched := false
var _swing_weapon := "broken_blade"
var _swing_visual_done := false
var _swing_push := 0.0

const TINTS := [
	Color(0.55, 0.85, 1.0),   # cyan-blue
	Color(0.75, 0.6, 1.0),    # violet
	Color(0.5, 1.0, 0.9),     # teal
	Color(0.95, 0.95, 1.0),   # white
	Color(1.0, 0.6, 0.65),    # red
	Color(0.7, 0.9, 0.7),     # pale green
]

func _ready() -> void:
	add_to_group("echoes")
	collision_layer = 0      # echoes never block the player
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 12)
	cs.shape = rect
	cs.position = Vector2(0, 4)
	add_child(cs)

	tint_color = TINTS[ghost_index % TINTS.size()]

	var visual := Node2D.new()
	visual.scale = Vector2.ONE * 1.35
	add_child(visual)

	anim = AnimatedSprite2D.new()
	anim.sprite_frames = preload("res://scripts/player/player_art.gd").frames("")
	anim.animation = "idle"
	anim.position = Vector2(0, -8)
	anim.modulate = tint_color
	anim.modulate.a = 0.62
	visual.add_child(anim)

	weapon_sprite = Sprite2D.new()
	weapon_sprite.texture = load("res://assets/sprites/weapons/icon_broken_blade.png")
	weapon_sprite.position = Vector2(8, -4)
	weapon_sprite.rotation = -0.6
	weapon_sprite.modulate = tint_color
	weapon_sprite.modulate.a = 0.7
	weapon_sprite.z_index = 2
	visual.add_child(weapon_sprite)

	# particle trail emitter
	var particles := CPUParticles2D.new()
	particles.amount = 6
	particles.lifetime = 0.5
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 6.0
	particles.direction = Vector2(0, -1)
	particles.spread = 30.0
	particles.gravity = Vector2(0, -12)
	particles.initial_velocity_min = 4.0
	particles.initial_velocity_max = 14.0
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.4
	particles.color = Color(tint_color.r, tint_color.g, tint_color.b, 0.55)
	particles.preprocess = 0.4
	add_child(particles)

	# small shadow
	var sh := Sprite2D.new()
	sh.texture = load("res://assets/vfx/puff0.png")
	sh.modulate = Color(0, 0, 0, 0.3)
	sh.scale = Vector2(1.0, 0.45)
	sh.position = Vector2(0, 6)
	sh.z_index = -1
	visual.add_child(sh)

func setup(rec, idx: int, origin: Vector2, stats: Dictionary) -> void:
	recording = rec
	ghost_index = idx
	room_origin = origin
	max_hp = 60.0 + stats.get("echo_hp", 0.0)
	hp = max_hp
	dmg_mult = 1.0 + stats.get("echo_dmg", 0.0)
	replay_speed = stats.get("echo_speed", 1.0)
	tint_color = TINTS[idx % TINTS.size()]
	if anim:
		anim.modulate = tint_color
		anim.modulate.a = 0.62
	if weapon_sprite:
		weapon_sprite.modulate = tint_color
		weapon_sprite.modulate.a = 0.7

# Update active echoes after a run upgrade without resetting their playback,
# dispersal, or existing damage. Increasing maximum health grants only the gain.
func refresh_stats(stats: Dictionary) -> void:
	var old_max := max_hp
	max_hp = 60.0 + float(stats.get("echo_hp", 0.0))
	if not dead: hp = clampf(hp + maxf(0.0, max_hp - old_max), 0.0, max_hp)
	dmg_mult = 1.0 + float(stats.get("echo_dmg", 0.0))
	replay_speed = float(stats.get("echo_speed", 1.0))

func _set_visual_armor(id: String) -> void:
	if preload("res://scripts/player/player_art.gd").apply(anim,id): visual_armor_id = id

func _physics_process(delta: float) -> void:
	if dead or _finished or recording == null:
		return
	if dispersed:
		_dispersed_timer -= delta
		_time += delta * replay_speed
		# Suppressed actions are lost, not replayed simultaneously on return.
		while _event_idx < recording.events.size() and recording.events[_event_idx][0] <= _time:
			_event_idx += 1
		modulate.a = lerpf(modulate.a, 0.1, 6.0 * delta)
		if _dispersed_timer <= 0.0:
			dispersed = false
			hp = max_hp
			modulate.a = 1.0
			AudioMgr.sfx("echo_spawn", 0.2, -8)
		return
	if _invuln > 0.0:
		_invuln -= delta

	var dt := delta * replay_speed
	if _parry_timer > 0.0:
		_parry_timer = maxf(0.0,_parry_timer-dt)
		if _parry_timer == 0.0 and not _swing_active:
			anim.play("run" if _current_state == "run" else "idle")
			weapon_sprite.rotation = _parry_angle+0.6
	_time += dt

	# ---- position interpolation ----
	var samples: Array = recording.samples
	if samples.is_empty():
		_finish()
		return
	# advance sample index
	while _sample_idx < samples.size() - 2 and samples[_sample_idx + 1][0] < _time:
		_sample_idx += 1
	var cur: Array = samples[_sample_idx]
	var nxt: Array = samples[mini(_sample_idx + 1, samples.size() - 1)]
	var span: float = maxf(0.001, nxt[0] - cur[0])
	var t: float = clampf((_time - cur[0]) / span, 0.0, 1.0)
	var new_pos: Vector2 = room_origin + Vector2(lerpf(cur[1], nxt[1], t), lerpf(cur[2], nxt[2], t))
	velocity = (new_pos - global_position) / maxf(delta, 0.0001)
	global_position = new_pos

	# direction & state
	var aim: float = lerp_angle(float(cur[3]), float(nxt[3]), t)
	_prev_state = _current_state
	_current_state = str(nxt[4]) if t > 0.5 else str(cur[4])
	_state_time += delta

	if _current_state != _prev_state:
		_on_state_change(_current_state)

	# face
	if absf(aim) < PI / 2:
		facing_right = true
	elif absf(aim) > PI / 2:
		facing_right = false
	anim.flip_h = not facing_right
	weapon_sprite.flip_h = false

	# ---- events ----
	var events: Array = recording.events
	while _event_idx < events.size() and events[_event_idx][0] <= _time:
		var ev: Array = events[_event_idx]
		_fire_event(_event_idx, ev)
		_event_idx += 1

	# ---- swing active window ----
	if _swing_active:
		_swing_timer -= dt
		if _swing_timer <= 0.05 and not _swing_visual_done:
			_swing_visual_done = true
			if _swing_reach > 0.0: _spawn_swing_visual()
		_update_swing_hit()
		if _swing_timer <= 0.0:
			_swing_active = false
			anim.play("idle")

	# finish when recording ends
	if _time >= recording.time + 0.5 and not _swing_active:
		_finish()

func _on_state_change(st: String) -> void:
	# Sampled idle/run states must not erase a recorded guard animation.
	if _parry_timer > 0.0 and st in ["idle","run"]: return
	match st:
		"attack":
			pass  # driven by events
		"dodge":
			anim.play("dodge")
			invuln_fx()
		"run":
			if not _swing_active:
				anim.play("run")
		"idle":
			if not _swing_active:
				anim.play("idle")

func _fire_event(idx: int, ev: Array) -> void:
	var etype: String = ev[1]
	var data: Dictionary = ev[2]
	match etype:
		"armor":
			_set_visual_armor(str(data.get("id", "")))
		"parry":
			# A missed/old event does not create delayed protection after a lag spike.
			var late := maxf(0.0,_time-float(ev[0]))
			_parry_timer = maxf(0.0,ParryRules.DURATION-late)
			_parry_angle = float(data.get("aim",0.0))
			var guard_weapon: String = str(data.get("weapon",_swing_weapon))
			_swing_weapon = guard_weapon if DB.WEAPONS.has(guard_weapon) else "broken_blade"
			weapon_sprite.texture = load("res://assets/sprites/weapons/icon_%s.png" % _swing_weapon)
			_parry_consumed = false
			_swing_active = false
			if _parry_timer > 0.0:
				weapon_sprite.rotation = _parry_angle-1.15
				anim.play("attack")
				anim.pause()
				anim.frame = 0
		"attack":
			_parry_timer = 0.0
			var combo: int = data.get("combo", 0)
			var aim: float = data.get("aim", 0.0)
			# limited adaptation: if recorded direction has no target nearby,
			# adjust toward nearest enemy within 60 degrees
			aim = _adapt_aim(aim)
			_swing_aim = aim
			_swing_heavy = data.get("heavy", false)
			var weapon_id: String = data.get("weapon", "broken_blade")
			var w: Dictionary = DB.weapon(weapon_id)
			_swing_weapon = weapon_id if DB.WEAPONS.has(weapon_id) else "broken_blade"
			_swing_visual_done = false
			_swing_reach = float(data.get("actual_reach", w["reach"]))
			_swing_damage = float(data.get("resolved_damage", data.get("damage", w["dmg"]))) * dmg_mult
			if _swing_heavy and not data.has("resolved_damage"): _swing_damage *= float(w["heavy_mult"])
			_swing_ranged = bool(w.get("ranged", false))
			_swing_arc = float(data.get("arc", 1.2))
			_swing_pierce = bool(data.get("pierce", false))
			_swing_push = clampf(float(data.get("finisher_push",0.0)),0.0,600.0)
			_swing_bolt_speed = float(w.get("projectile_speed", 500.0))
			_swing_launched = false
			if not data.get("resolved", true): _swing_reach = 0.0
			if not DB.WEAPONS.has(weapon_id): weapon_id = "broken_blade"
			weapon_sprite.texture = load("res://assets/sprites/weapons/icon_%s.png" % weapon_id)
			_swing_active = true
			_swing_event_idx = idx
			_hit_enemies[idx] = []
			var base := (combo if combo >= 0 else 0) * 4
			anim.play("attack")
			anim.frame = clampi(base + 2, 0, 11)
			_swing_timer = float(data.get("windup", 0.09)) + 0.05
			weapon_sprite.rotation = aim + 0.9
			AudioMgr.sfx("swing_heavy" if _swing_heavy else "swing", 0.15, -6)
		"dodge":
			_parry_timer = 0.0
			anim.play("dodge")
			_invuln = 0.26 / maxf(replay_speed, 0.1)
			invuln_fx()
			AudioMgr.sfx("dodge", 0.2, -8)
		"ability":
			var ab_id: String = str(data.get("id", ""))
			_ghost_ability(ab_id, float(data.get("aim", 0.0)), float(data.get("damage", 10.0)))

func _spawn_swing_visual() -> void:
	var trail = preload("res://scripts/vfx/weapon_trail.gd").new()
	trail.weapon_id = _swing_weapon
	trail.aim = _swing_aim
	trail.reach = _swing_reach
	trail.arc = 1.15 if is_in_group("hostile_echoes") else _swing_arc
	trail.heavy = _swing_heavy
	trail.allegiance = "hostile" if is_in_group("hostile_echoes") else "echo"
	get_parent().add_child(trail)
	trail.global_position = global_position

func _adapt_aim(aim: float) -> float:
	"""Very limited: retarget within ±60° cone if original direction empty."""
	var best_angle := aim
	var best_score := 0.0
	var enemies := get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses")
	for e in enemies:
		if not is_instance_valid(e) or e.dead:
			continue
		var to: Vector2 = e.global_position - global_position
		if to.length() > 90.0:
			continue
		var diff: float = absf(wrapf(to.angle() - aim, -PI, PI))
		if diff < 1.05:
			var score: float = 1.0 - to.length() / 90.0
			if score > best_score:
				best_score = score
				best_angle = to.angle()
	return best_angle

func _update_swing_hit() -> void:
	if not _swing_active:
		return
	# active damage window: mid of swing timer
	if _swing_timer > 0.05:
		return
	var idx := _swing_event_idx
	if idx < 0 or not _hit_enemies.has(idx):
		return
	var reach := _swing_reach
	var dmg := _swing_damage
	if reach <= 0.0: return
	if _swing_ranged:
		if not _swing_launched:
			_swing_launched = true
			var bolt = preload("res://scripts/player/soul_bolt.gd").new()
			bolt.dir = Vector2.from_angle(_swing_aim)
			bolt.dmg = dmg
			bolt.from_echo = true
			bolt.pierce = _swing_pierce
			bolt.speed = _swing_bolt_speed
			get_parent().add_child(bolt)
			bolt.global_position = global_position + bolt.dir * 16.0
		return
	var arc := _swing_arc
	var hit_list: Array = _hit_enemies[idx]
	for g in ["enemies", "bosses"]:
		for e in get_tree().get_nodes_in_group(g):
			if not is_instance_valid(e) or e.dead or e in hit_list:
				continue
			var to: Vector2 = e.global_position - global_position
			if to.length() > reach + 16.0:
				continue
			if absf(wrapf(to.angle() - _swing_aim, -PI, PI)) > arc:
				continue
			hit_list.append(e)
			# The phased wraith consumes the swing without a false hit sound.
			if e.has_method("_is_ethereal") and e._is_ethereal(): continue
			e.take_damage(dmg, self, {"echo": true, "heavy": _swing_heavy, "stagger": 1.0, "dismember_cut": preload("res://scripts/player/dismember_rules.gd").heavy_cut(_swing_weapon,_swing_heavy)})
			if _swing_push > 0.0 and is_instance_valid(e) and not e.dead and e.has_method("apply_knockback"):
				var direction := to.normalized() if to.length_squared() > 0.01 else Vector2.from_angle(_swing_aim)
				e.apply_knockback(direction * _swing_push)
			AudioMgr.sfx("echo_hit", 0.1, -4)
			# artifact: echoes heal player on hit (bone_pact handled on kill elsewhere)
			var player := get_tree().get_first_node_in_group("player")
			if player and GameState.stats.get("echo_kill_heal", 0) > 0 and e.dead:
				player._heal(GameState.stats["echo_kill_heal"])

func _ghost_ability(id: String, aim: float, base_damage: float) -> void:
	aim = _adapt_aim(aim)
	match id:
		"ashen_nova":
			preload("res://scripts/player/ashen_nova.gd").cast(self,base_damage*1.25*dmg_mult,"echo")
		"shadow_dash":
			_invuln = 0.3 / maxf(replay_speed, 0.1)
			invuln_fx()
			AudioMgr.sfx("dash", 0.2, -10)
		"soul_strike":
			for i in 3:
				var bolt = preload("res://scripts/player/soul_bolt.gd").new()
				bolt.dir = Vector2.from_angle(aim + (i - 1) * 0.18)
				bolt.speed = 640.0
				bolt.dmg = base_damage * 2.6 * dmg_mult
				bolt.pierce = true
				bolt.from_echo = true
				get_parent().add_child(bolt)
				bolt.global_position = global_position + bolt.dir * 18.0
			AudioMgr.sfx("ability", 0.15, -8)
		"abyssal_wave":
			var wave = preload("res://scripts/player/abyss_wave.gd").new()
			wave.dir = Vector2.from_angle(aim)
			wave.dmg = base_damage * 2.2 * dmg_mult
			wave.from_echo = true
			get_parent().add_child(wave)
			wave.global_position = global_position
		"phantom_blade":
			for i in 3:
				var blade = preload("res://scripts/player/phantom_blade.gd").new()
				blade.dmg = base_damage * 1.7 * dmg_mult
				blade.dir = Vector2.from_angle(aim + (i - 1) * 0.5)
				blade.from_echo = true
				get_parent().add_child(blade)
				blade.global_position = global_position
		"blood_pact":
			hp = maxf(2.0, hp - max_hp * 0.12)
			invuln_fx() # Following attacks already contain recorded buffed damage.
		"soul_drain":
			var rules = preload("res://scripts/player/soul_drain_rules.gd")
			var target = rules.find_target(self)
			if rules.deal_damage(target,self,base_damage * 1.5 * dmg_mult,true):
				hp = minf(max_hp, hp + max_hp * 0.08 + 8.0)

func invuln_fx() -> void:
	var tw := create_tween()
	anim.modulate.a = 0.3
	tw.tween_property(anim, "modulate:a", 0.62, 0.3)

# ---------------- combat interactions ----------------
func take_damage(amount: float, source, _info: Dictionary = {}) -> void:
	if dead or dispersed or _invuln > 0.0:
		return
	if _parry_timer > ParryRules.DURATION-ParryRules.WINDOW and not _parry_consumed and ParryRules.try_block(self,source,_info,_parry_angle):
		_parry_consumed = true
		return
	if _parry_timer > 0.0:
		_parry_timer = 0.0
		if not _swing_active:
			anim.play("run" if _current_state == "run" else "idle")
			weapon_sprite.rotation = _parry_angle+0.6
	hp -= amount
	# flash
	var tw := create_tween()
	anim.modulate = Color(2.0, 2.0, 2.0, 0.9)
	tw.tween_property(anim, "modulate", Color(tint_color.r, tint_color.g, tint_color.b, 0.62), 0.2)
	if hp <= 0.0:
		_disperse(randf_range(4.0, 7.0))

func disperse(duration: float) -> void:
	if dead or dispersed or _invuln > 0.0:
		return
	_disperse(duration)

func _disperse(duration: float) -> void:
	dispersed = true
	_parry_timer = 0.0
	_swing_active = false
	_dispersed_timer = duration * (1.0 - clampf(GameState.stats.get("echo_revive", 0.0), 0.0, 0.8))
	var v := preload("res://scripts/vfx/floating_vfx.gd").new()
	v.kind = "puff"
	get_parent().add_child(v)
	v.global_position = global_position
	AudioMgr.sfx("scatter", 0.15, -6)

func _finish() -> void:
	# End at the final recorded state. Never jump back and invent a new attempt.
	_finished = true
	dead = true
	_parry_timer = 0.0
	_swing_active = false
	remove_from_group("echoes")
	GameState.active_echo_count = maxi(0, GameState.active_echo_count - 1)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	tw.tween_callback(queue_free)

func revive_full() -> void:
	if dead:
		dead = false
	dispersed = false
	_finished = false
	hp = max_hp
	modulate.a = 1.0
	_time = 0.0
	_sample_idx = 0
	_event_idx = 0
	_parry_timer = 0.0
	_parry_consumed = false

func get_info() -> Dictionary:
	return {"idx": ghost_index, "hp": hp, "max": max_hp, "dispersed": dispersed}
