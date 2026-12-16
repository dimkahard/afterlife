extends "res://scripts/echo/echo_ghost.gd"
## An enemy reflection of a real room-compatible recording, not an AI companion.
## It follows the original keyframes and only attacks on recorded event times.
func _ready() -> void:
	super._ready()
	remove_from_group("echoes")
	add_to_group("hostile_echoes")
	tint_color = Color(1.0, 0.25, 0.28)
	anim.modulate = Color(1.0, 0.28, 0.32, 0.75)
	weapon_sprite.modulate = Color(1.0, 0.25, 0.3, 0.8)
	for child in get_children():
		if child is CPUParticles2D: child.color = Color(1.0, 0.2, 0.25, 0.55)
	max_hp = 45.0
	hp = max_hp

func _fire_event(idx: int, ev: Array) -> void:
	var kind: String = str(ev[1])
	var data: Dictionary = ev[2]
	match kind:
		"armor":
			_set_visual_armor(str(data.get("id", "")))
		"attack":
			var weapon_id: String = data.get("weapon", "broken_blade")
			var weapon: Dictionary = DB.weapon(weapon_id)
			_swing_weapon = weapon_id if DB.WEAPONS.has(weapon_id) else "broken_blade"
			_swing_visual_done = false
			_swing_aim = float(data.get("aim", 0.0))
			_swing_heavy = bool(data.get("heavy", false))
			_swing_reach = minf(float(data.get("actual_reach", weapon["reach"])), 95.0)
			_swing_ranged = bool(weapon.get("ranged", false))
			_swing_launched = false
			_swing_damage = clampf(float(data.get("resolved_damage", data.get("damage", 14.0))) * 0.55, 5.0, 22.0)
			if not data.get("resolved", true): _swing_reach = 0.0
			_swing_event_idx = idx
			_hit_enemies[idx] = []
			_swing_active = true
			_swing_timer = float(data.get("windup", 0.1)) + 0.05
			anim.play("attack")
			weapon_sprite.rotation = _swing_aim + 0.9
		"dodge":
			anim.play("dodge")
			_invuln = 0.26 / maxf(replay_speed, 0.1)
		"ability":
			var ability := str(data.get("id", ""))
			var direction := float(data.get("aim", 0.0))
			if ability == "ashen_nova":
				preload("res://scripts/player/ashen_nova.gd").cast(self,11.0,"hostile")
			elif ability == "shadow_dash":
				_invuln = 0.3 / maxf(replay_speed, 0.1)
			elif ability in ["soul_strike", "phantom_blade", "abyssal_wave"]:
				_spawn_hostile_bolt(direction, 11.0)
			elif ability == "soul_drain":
				var hero := get_tree().get_first_node_in_group("player")
				if hero and not hero.dead and hero.global_position.distance_to(global_position) < 120.0:
					hero.take_damage(10.0, self, {"mirror": true})

func _spawn_hostile_bolt(angle: float, damage: float) -> void:
	var bolt = preload("res://scripts/player/soul_bolt.gd").new()
	bolt.dir = Vector2.from_angle(angle)
	bolt.dmg = damage
	bolt.from_player = false
	get_parent().add_child(bolt)
	bolt.global_position = global_position + bolt.dir * 16.0

func _update_swing_hit() -> void:
	if not _swing_active or _swing_timer > 0.05 or _swing_reach <= 0.0: return
	if _swing_ranged:
		if not _swing_launched:
			_swing_launched = true
			_spawn_hostile_bolt(_swing_aim, _swing_damage)
		return
	var hit: Array = _hit_enemies[_swing_event_idx]
	for victim in get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("echoes"):
		if not is_instance_valid(victim) or victim.dead or victim in hit: continue
		var delta: Vector2 = victim.global_position - global_position
		if delta.length() <= _swing_reach + 12 and absf(wrapf(delta.angle() - _swing_aim, -PI, PI)) <= 1.15:
			hit.append(victim)
			victim.take_damage(_swing_damage, self, {"mirror": true})

func take_damage(amount: float, _source, _info: Dictionary = {}) -> void:
	if dead or _invuln > 0.0: return
	hp -= amount
	if hp <= 0.0:
		_finish()
	else:
		anim.modulate = Color(2, 1, 1, 0.9)
		var flash := create_tween()
		flash.tween_property(anim, "modulate", Color(1.0, 0.28, 0.32, 0.75), 0.15)

func _finish() -> void:
	if dead: return
	dead = true
	_finished = true
	_swing_active = false
	remove_from_group("hostile_echoes")
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.3)
	fade.tween_callback(queue_free)
