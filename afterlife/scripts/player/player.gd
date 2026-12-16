extends CharacterBody2D
## Player: movement, combat (combos/heavy/dodge), stamina, abilities, animation.

signal hp_changed(hp: float, max_hp: float)
signal stamina_changed(st: float, max_st: float)
signal mana_changed(value: float, maximum: float)
signal died
signal ability_used(slot: String)
signal attacked(combo: int, aim: float, heavy: bool)

enum S { IDLE, RUN, ATTACK, DODGE, HURT, DEAD, CAST, PARRY }

const MOVE_ACCEL := 1400.0
const FRICTION := 1800.0
const DODGE_DURATION := 0.32
const ParryRules = preload("res://scripts/player/parry_rules.gd")
const PARRY_DURATION := ParryRules.DURATION
const PARRY_WINDOW := ParryRules.WINDOW
const PARRY_COST := ParryRules.COST
const PARRY_ARC := ParryRules.ARC

var state: int = S.IDLE
var hp: float = 100.0
var max_hp: float = 100.0
var stamina: float = 100.0
var max_stamina: float = 100.0
var mana: float = 75.0
var max_mana: float = 75.0
var mana_regen_delay: float = 0.0
const MAGIC_ABILITIES := ["soul_strike", "phantom_blade", "ashen_nova", "abyssal_wave", "soul_drain"]
var stam_regen_delay: float = 0.0
var invuln: float = 0.0
# Short hurt recovery stops a single volley from stacking unavoidable hits.
var hit_invuln: float = 0.0
var perfect_dodge_armed := false
var aim_angle: float = 0.0
# Optional arena-space mouse aim for alternative camera presentations.
var external_aim_enabled := false
var external_aim_point := Vector2.ZERO
var facing_right: bool = true

# attack state
var attacking: bool = false
var attack_phase: String = ""   # windup | active | recover
var attack_timer: float = 0.0
var combo_index: int = 0
var combo_window: float = 0.0
var heavy_pending: bool = false
var _hit_done: bool = false
var _swing_id: int = 0
var _recorded_attack_index: int = -1

# dodge
var dodging: bool = false
var dodge_timer: float = 0.0
var dodge_dir := Vector2.ZERO
var dodge_dist_mult: float = 1.0

# First iteration: only explicitly marked standard enemy melee can be parried.
var parry_timer := 0.0
var parry_angle := 0.0
var parry_consumed := false

# blood pact
var dmg_bonus_mult: float = 1.0
var blood_pact_timer: float = 0.0
var cheat_death_ready: bool = false

# abilities cooldowns: id -> remaining
var cooldowns := {}
var cast_timer: float = 0.0
var cast_ability: String = ""

# stats mirror
var stats := {}

# refs
var recorder = null   # EchoRecorder
var anim: AnimatedSprite2D
var weapon_sprite: Sprite2D
var weapon_glow: Node2D
var slash_vfx: Sprite2D
var visual_armor_id := ""
var hp_bar: Node2D

var weapon_id := "broken_blade"
var dead: bool = false

func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1
	# collision shape
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 14)
	cs.shape = rect
	cs.position = Vector2(0, 4)
	add_child(cs)

	# body visual root
	var visual := Node2D.new()
	visual.name = "Visual"
	visual.scale = Vector2.ONE * 1.35
	add_child(visual)

	anim = AnimatedSprite2D.new()
	anim.name = "Anim"
	anim.sprite_frames = preload("res://scripts/player/player_art.gd").frames("")
	anim.animation = "idle"
	anim.frame = 0
	anim.position = Vector2(0, -8)
	visual.add_child(anim)

	weapon_sprite = Sprite2D.new()
	weapon_sprite.name = "Weapon"
	weapon_sprite.texture = load("res://assets/sprites/weapons/icon_broken_blade.png")
	weapon_sprite.position = Vector2(8, -4)
	weapon_sprite.rotation = -0.6
	weapon_sprite.z_index = 2
	visual.add_child(weapon_sprite)
	weapon_glow = preload("res://scripts/loot/weapon_glow_2d.gd").new()
	weapon_glow.name = "RarityGlow"
	weapon_sprite.add_child(weapon_glow)

	slash_vfx = Sprite2D.new()
	slash_vfx.name = "Slash"
	slash_vfx.texture = load("res://assets/vfx/slash.png")
	slash_vfx.visible = false
	slash_vfx.z_index = 5
	visual.add_child(slash_vfx)

	# shadow
	var sh := Sprite2D.new()
	sh.texture = load("res://assets/vfx/puff0.png")
	sh.modulate = Color(0, 0, 0, 0.35)
	sh.scale = Vector2(1.2, 0.5)
	sh.position = Vector2(0, 6)
	sh.z_index = -1
	visual.add_child(sh)

	# hurt flash holder
	anim.modulate = Color.WHITE

	_refresh_stats()
	hp = max_hp
	stamina = max_stamina
	mana = max_mana
	_update_bars()
	add_to_group("hud_listeners")

func _refresh_stats() -> void:
	stats = GameState.stats.duplicate()
	max_hp = stats["max_hp"]
	max_stamina = stats["max_stamina"]
	max_mana = stats.get("max_mana",75.0)
	mana = clampf(mana,0.0,max_mana)
	cheat_death_ready = int(stats.get("cheat_death", 0)) > 0 and not GameState.cheat_death_used
	dodge_dist_mult = stats["dodge_dist"]
	weapon_id = GameState.weapon_id
	if weapon_sprite and DB.WEAPONS.has(weapon_id):
		weapon_sprite.texture = load("res://assets/sprites/weapons/icon_%s.png" % weapon_id)
	var weapon_rarity := "common"
	var weapon_index: int = GameState.equipped_weapon_index
	if weapon_index >= 0 and weapon_index < GameState.loot_bag.size():
		var equipped = GameState.loot_bag[weapon_index]
		if preload("res://scripts/loot/loot_data.gd").is_weapon(equipped) and equipped.weapon == weapon_id:
			weapon_rarity = str(equipped.rarity)
	if weapon_glow and weapon_sprite: weapon_glow.configure(weapon_sprite.texture,weapon_rarity)
	var armor := ""
	var index: int = GameState.equipped_armor_index
	if index >= 0 and index < GameState.loot_bag.size():
		var item = GameState.loot_bag[index]
		if preload("res://scripts/loot/loot_data.gd").is_armor(item): armor = str(item.armor)
	if anim and preload("res://scripts/player/player_art.gd").apply(anim,armor): visual_armor_id = armor

# ---------------- main loop ----------------
func _physics_process(delta: float) -> void:
	if dead:
		velocity = Vector2.ZERO
		return
	_update_timers(delta)
	_read_aim()

	if state == S.DEAD:
		return

	# dodge movement overrides
	if dodging:
		dodge_timer -= delta
		var t := 1.0 - maxf(dodge_timer, 0.0) / DODGE_DURATION
		var speed_curve := (1.0 - t * t) * 900.0 * dodge_dist_mult
		velocity = dodge_dir * speed_curve
		if dodge_timer <= 0.0:
			dodging = false
			invuln = 0.0
			state = S.IDLE
		move_and_slide()
		return

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# attacks lock movement partially
	var speed_mult: float = stats["speed_mult"]
	var base_speed := 175.0 * speed_mult
	if attacking:
		base_speed *= 0.25
	if state == S.PARRY:
		base_speed = 0.0
	if state == S.HURT:
		base_speed = 0.0
	if blood_pact_timer > 0.0:
		pass

	if input_dir != Vector2.ZERO and state != S.HURT:
		velocity = velocity.move_toward(input_dir * base_speed, MOVE_ACCEL * delta)
		if not attacking and state != S.PARRY:
			state = S.RUN
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		if not attacking and state != S.HURT and state != S.PARRY:
			state = S.IDLE

	if input_dir.x > 0.1:
		facing_right = true
	elif input_dir.x < -0.1:
		facing_right = false
	# face aim too when attacking
	if absf(aim_angle) < PI / 2:
		facing_right = true
	elif absf(aim_angle) > PI / 2:
		facing_right = false

	move_and_slide()
	_update_animation()
	_update_weapon_overlay(delta)

# ---------------- timers ----------------
func _update_timers(delta: float) -> void:
	if parry_timer > 0.0:
		parry_timer = maxf(0.0, parry_timer - delta)
		if parry_timer == 0.0 and state == S.PARRY: state = S.IDLE
	hit_invuln = maxf(0.0, hit_invuln - delta)
	if invuln > 0.0:
		invuln -= delta
		# flicker
		anim.modulate.a = 0.55 + 0.45 * absf(sin(Time.get_ticks_msec() * 0.03))
	else:
		anim.modulate.a = 1.0

	# stamina regen
	if stam_regen_delay > 0.0:
		stam_regen_delay -= delta
	else:
		var regen: float = 26.0 * stats["stam_regen_mult"]
		stamina = minf(stamina + regen * delta, max_stamina)
		stamina_changed.emit(stamina, max_stamina)

	# Mana is a real pool; regenerate even while using another weapon so
	# switching equipment neither creates nor destroys the saved reserve.
	if mana_regen_delay > 0.0:
		mana_regen_delay = maxf(0.0,mana_regen_delay-delta)
	elif mana < max_mana:
		mana = minf(mana+5.0*delta,max_mana)
		mana_changed.emit(mana,max_mana)

	# combo window
	if combo_window > 0.0:
		combo_window -= delta
		if combo_window <= 0.0 and not attacking:
			combo_index = 0

	# attack phases
	if attacking:
		attack_timer -= delta
		match attack_phase:
			"windup":
				if attack_timer <= 0.0:
					attack_phase = "active"
					attack_timer = _wpn()["active"]
					_hit_done = false
					_do_hit()
					_show_slash()
			"active":
				if attack_timer <= 0.0:
					attack_phase = "recover"
					attack_timer = _wpn()["recover"]
			"recover":
				if attack_timer <= 0.0:
					_end_attack()

	# blood pact
	if blood_pact_timer > 0.0:
		blood_pact_timer -= delta
		if blood_pact_timer <= 0.0:
			dmg_bonus_mult = 1.0

	# cast
	if cast_timer > 0.0:
		cast_timer -= delta
		if cast_timer <= 0.0:
			if state == S.CAST:
				state = S.IDLE

	# cooldowns
	for k in cooldowns.keys():
		if cooldowns[k] > 0.0:
			cooldowns[k] = maxf(0.0, cooldowns[k] - delta)

	if combo_window <= 0.0 and not attacking and combo_index != 0:
		combo_index = 0

# ---------------- input ----------------
func _read_aim() -> void:
	if Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down") != Vector2.ZERO:
		var a := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
		if Settings.invert_aim_y: a.y = -a.y
		aim_angle = a.angle()
	else:
		var mp := external_aim_point if external_aim_enabled else get_global_mouse_position()
		aim_angle = (mp - global_position).angle()

func _unhandled_input(event: InputEvent) -> void:
	if dead or GameState.in_run == false:
		return
	if event.is_action_pressed("attack"):
		if Input.is_action_pressed("heavy_attack"):
			_try_heavy()
		else:
			_try_light()
	elif event.is_action_pressed("heavy_attack"):
		_try_heavy()
	elif event.is_action_pressed("dodge"):
		_try_dodge()
	elif event.is_action_pressed("parry"):
		_try_parry()
	elif event.is_action_pressed("ability_q"):
		_try_ability("q")
	elif event.is_action_pressed("ability_e"):
		_try_ability("e")
	elif event.is_action_pressed("ability_r"):
		_try_ability("r")

func _wpn() -> Dictionary:
	return DB.weapon(weapon_id)

# ---------------- attacks ----------------
func _can_act() -> bool:
	return not dead and not dodging and state != S.HURT and state != S.CAST and state != S.PARRY and (not attacking or attack_phase == "recover")

func _try_light() -> void:
	if not _can_act():
		# queue: if in recover, allow early chain
		if attacking and attack_phase == "recover" and stamina >= _wpn()["stam"] * 0.5:
			_end_attack()
		else:
			return
	var cost: float = _wpn()["stam"]
	if stamina < cost:
		AudioMgr.sfx("ui_back", 0.1, -6)
		return
	_spend_stamina(cost)
	attacking = true
	attack_phase = "windup"
	attack_timer = _wpn()["windup"] / stats["atk_speed_mult"]
	heavy_pending = false
	# combo advance
	if combo_window > 0.0:
		combo_index = (combo_index + 1) % int(_wpn()["combo"])
	else:
		combo_index = 0
	combo_window = 0.7
	_hit_done = false
	state = S.ATTACK
	_swing_id += 1
	attacked.emit(combo_index, aim_angle, false)
	if recorder:
		_recorded_attack_index = recorder.record_event("attack", {"combo": combo_index, "aim": aim_angle, "weapon": weapon_id, "damage": float(stats["damage"]), "windup": attack_timer, "resolved": false})
	AudioMgr.sfx("swing", 0.1)

func _try_heavy() -> void:
	if not _can_act():
		return
	var cost: float = _wpn()["stam"] * 1.6
	if stamina < cost:
		AudioMgr.sfx("ui_back", 0.1, -6)
		return
	_spend_stamina(cost)
	attacking = true
	attack_phase = "windup"
	attack_timer = (_wpn()["windup"] + 0.22) / stats["atk_speed_mult"]
	heavy_pending = true
	combo_index = 0
	combo_window = 0.0
	_hit_done = false
	state = S.ATTACK
	_swing_id += 1
	attacked.emit(0, aim_angle, true)
	if recorder:
		_recorded_attack_index = recorder.record_event("attack", {"combo": -1, "aim": aim_angle, "heavy": true, "weapon": weapon_id, "damage": float(stats["damage"]), "windup": attack_timer, "resolved": false})
	AudioMgr.sfx("swing_heavy", 0.08)

func _end_attack() -> void:
	attacking = false
	attack_phase = ""
	state = S.IDLE

func _do_hit() -> void:
	if _hit_done:
		return
	_hit_done = true
	var w := _wpn()
	var reach: float = w["reach"] * stats["reach_mult"]
	var dmg: float = stats["damage"] * dmg_bonus_mult
	var is_heavy: bool = heavy_pending
	if is_heavy:
		dmg *= w["heavy_mult"]
	elif combo_index == int(w["combo"]) - 1:
		dmg *= float(w.get("finisher_mult", 1.0))
	var attack_arc: float = float(w.get("arc", 1.15))
	var bolt_pierce: bool = is_heavy and bool(w.get("heavy_pierces", false))
	var finisher_push: float = float(w.get("finisher_knockback",0.0)) if not is_heavy and combo_index == int(w["combo"]) - 1 else 0.0
	# crit
	var crit: bool = randf() < stats["crit"]
	if crit:
		dmg *= (1.0 + stats["crit_dmg"])
	var boss_dmg_mult: float = 1.0 + stats["boss_dmg"]
	var low_hp := hp < max_hp * 0.35
	if low_hp and stats["low_hp_dmg"] > 0.0:
		dmg *= 1.0 + stats["low_hp_dmg"]
	# chorus stack
	if stats["echo_stack_dmg"] > 0.0:
		dmg *= 1.0 + stats["echo_stack_dmg"] * GameState.active_echo_count

	# A recorded swing must reflect the action that actually reached its active
	# frame. Interrupted windups remain unresolved and cannot deal echo damage.
	if recorder and _recorded_attack_index >= 0 and _recorded_attack_index < recorder.events.size():
		var attack_data: Dictionary = recorder.events[_recorded_attack_index][2]
		attack_data["resolved"] = true
		attack_data["resolved_damage"] = dmg
		attack_data["actual_reach"] = reach
		attack_data["aim"] = aim_angle
		attack_data["crit"] = crit
		attack_data["arc"] = attack_arc
		attack_data["pierce"] = bolt_pierce
		if finisher_push > 0.0: attack_data["finisher_push"] = finisher_push
		_recorded_attack_index = -1
	if w.get("ranged", false):
		_spawn_bolt(dmg, bolt_pierce)
		return

	var targets := []
	for g in get_tree().get_nodes_in_group("enemies"):
		targets.append(g)
	for g in get_tree().get_nodes_in_group("bosses"):
		targets.append(g)
	for g in get_tree().get_nodes_in_group("hostile_echoes"):
		targets.append(g)
	var hits := 0
	for t in targets:
		if not is_instance_valid(t) or t.dead:
			continue
		# A phased wraith rejects damage: do not count it as a hit or grant
		# lifesteal/feedback for an attack that did not actually connect.
		if t.has_method("_is_ethereal") and t._is_ethereal(): continue
		var to: Vector2 = t.global_position - global_position
		if to.length() > reach + 14.0:
			continue
		var ang_diff := absf(wrapf(to.angle() - aim_angle, -PI, PI))
		if ang_diff > attack_arc:
			continue
		var final_dmg := dmg
		if t.is_in_group("bosses"):
			final_dmg *= boss_dmg_mult
		t.take_damage(final_dmg, self, {
			"crit": crit, "heavy": is_heavy, "stagger": stats["stagger_mult"] * (2.2 if is_heavy else 1.0),
			"slow": stats["slow_hit"],
			"dismember_cut": preload("res://scripts/player/dismember_rules.gd").heavy_cut(weapon_id,is_heavy),
		})
		hits += 1
		if finisher_push > 0.0 and is_instance_valid(t) and not t.dead and t.has_method("apply_knockback"):
			var direction := to.normalized() if to.length_squared() > 0.01 else Vector2.from_angle(aim_angle)
			t.apply_knockback(direction * finisher_push)
		# lifesteal
		var ls: float = stats["lifesteal"]
		if ls > 0.0:
			_heal(final_dmg * ls, false)
		if stats["slow_hit"] > 0.0 and is_instance_valid(t) and t.has_method("apply_slow"):
			t.apply_slow(stats["slow_hit"], 1.5)
	if hits > 0:
		GameState.record_stat("damage_dealt", dmg * hits)
		# perfect dodge-ish feedback
		AudioMgr.sfx("crit" if crit else "hit", 0.06)
	else:
		AudioMgr.sfx("swing", 0.2, -8)
	# ranged weapon projectile
	if w.get("ranged", false) and hits == 0:
		_spawn_bolt(dmg * boss_dmg_mult if false else dmg)

func _spawn_bolt(dmg: float, piercing := false) -> void:
	var bolt := preload("res://scripts/player/soul_bolt.gd").new()
	bolt.dir = Vector2.from_angle(aim_angle)
	bolt.speed = _wpn()["projectile_speed"]
	bolt.dmg = dmg
	bolt.pierce = piercing
	bolt.from_player = true
	get_parent().add_child(bolt)
	bolt.global_position = global_position + Vector2.from_angle(aim_angle) * 16.0

func _show_slash() -> void:
	# Spawn at the resolved frame, not at windup. The effect is cosmetic.
	var trail = preload("res://scripts/vfx/weapon_trail.gd").new()
	trail.weapon_id = weapon_id
	trail.aim = aim_angle
	trail.reach = float(_wpn()["reach"]) * float(stats["reach_mult"])
	trail.arc = float(_wpn().get("arc",1.15))
	trail.heavy = heavy_pending
	trail.allegiance = "player"
	get_parent().add_child(trail)
	trail.global_position = global_position
	AudioMgr.sfx("swing_heavy" if heavy_pending else "swing", 0.1)

# ---------------- dodge ----------------
func _try_dodge() -> void:
	if dead or dodging or state == S.HURT or state == S.CAST or state == S.PARRY:
		return
	if attacking and attack_phase == "active":
		return
	var cost := 22.0
	if stamina < cost:
		AudioMgr.sfx("ui_back", 0.1, -6)
		return
	_spend_stamina(cost)
	attacking = false
	dodging = true
	dodge_timer = DODGE_DURATION
	state = S.DODGE
	var mv := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	dodge_dir = mv if mv != Vector2.ZERO else Vector2.from_angle(aim_angle)
	invuln = 0.26
	perfect_dodge_armed = true
	if recorder:
		recorder.record_event("dodge", {"aim": aim_angle, "dir": dodge_dir.angle()})
	AudioMgr.sfx("dodge", 0.1)
	anim.play("dodge")
	# perfect dodge detection happens in take_damage window

# ---------------- parry ----------------
func _try_parry() -> void:
	if dead or dodging or attacking or state in [S.HURT,S.CAST,S.PARRY]: return
	if stamina < PARRY_COST:
		AudioMgr.sfx("ui_back",0.1,-6)
		return
	_spend_stamina(PARRY_COST)
	parry_timer = PARRY_DURATION
	parry_angle = aim_angle
	parry_consumed = false
	state = S.PARRY
	velocity = Vector2.ZERO
	if recorder: recorder.record_event("parry", {"aim":parry_angle,"weapon":weapon_id})
	AudioMgr.sfx("swing",0.05,-8)

func _parry_hit(source, info: Dictionary) -> bool:
	if state != S.PARRY or parry_consumed or parry_timer <= PARRY_DURATION-PARRY_WINDOW: return false
	if not ParryRules.try_block(self,source,info,parry_angle): return false
	parry_consumed = true
	return true

# ---------------- damage ----------------
func take_damage(amount: float, source, _info: Dictionary = {}) -> void:
	if dead:
		return
	if _parry_hit(source,_info): return
	if invuln > 0.0:
		# perfect dodge window (early part)
		if dodging and perfect_dodge_armed and invuln > 0.14:
			perfect_dodge_armed = false
			AudioMgr.sfx("perfect", 0.05)
			stamina = minf(stamina + stats["perfect_stam"], max_stamina)
			stamina_changed.emit(stamina, max_stamina)
			if stats["perfect_freeze"] > 0.0:
				for e in get_tree().get_nodes_in_group("enemies"):
					if is_instance_valid(e) and e.global_position.distance_to(global_position) < 140:
						e.apply_freeze(stats["perfect_freeze"])
				for e in get_tree().get_nodes_in_group("bosses"):
					if is_instance_valid(e) and e.global_position.distance_to(global_position) < 140 and e.has_method("apply_freeze"):
						e.apply_freeze(stats["perfect_freeze"])
			var v := preload("res://scripts/vfx/floating_vfx.gd").new()
			v.kind = "frost"
			get_parent().add_child(v)
			v.global_position = global_position
		return
	if dodging or hit_invuln > 0.0:
		return

	var def: float = stats["defense"]
	var taken: float = maxf(1.0, amount - def) * stats["dmg_taken_mult"]
	hp -= taken
	hit_invuln = 0.22
	if Settings.blood_enabled and is_inside_tree():
		var blood = preload("res://scripts/vfx/blood.gd").new()
		blood.intensity = 1.5 if is_in_group("bosses") else 1.0
		get_parent().add_child(blood)
		blood.global_position = global_position
	GameState.record_stat("damage_taken", taken)
	GameState.boss_no_damage = false
	hp_changed.emit(hp, max_hp)
	_update_bars()

	# hit feedback
	if hp <= 0.0:
		if cheat_death_ready and int(stats.get("cheat_death", 0)) > 0:
			cheat_death_ready = false
			GameState.cheat_death_used = true
			hp = 1.0
			hp_changed.emit(hp, max_hp)
			AudioMgr.sfx("shield", 0.0, 2)
			invuln = 1.5
			return
		_die()
		return

	AudioMgr.sfx("hit_taken", 0.08)
	parry_timer = 0.0
	state = S.HURT
	attacking = false
	anim.play("hurt")
	# knockback
	if source and is_instance_valid(source):
		var kb: Vector2 = (global_position - source.global_position).normalized() * 160.0
		velocity = kb
	var tw := create_tween()
	anim.modulate = Color(2.5, 1.4, 1.4)
	tw.tween_property(anim, "modulate", Color.WHITE, 0.18)
	tw.tween_callback(func():
		if state == S.HURT and not dead:
			state = S.IDLE)
	# camera shake
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(6.0)

func _heal(amount: float, emit_fx := true) -> void:
	if dead:
		return
	hp = minf(hp + amount, max_hp)
	hp_changed.emit(hp, max_hp)
	_update_bars()
	if emit_fx:
		AudioMgr.sfx("heal", 0.1, -4)
		var v := preload("res://scripts/vfx/floating_vfx.gd").new()
		v.kind = "heal"
		get_parent().add_child(v)
		v.global_position = global_position

func heal_full() -> void:
	_heal(max_hp)

func _spend_stamina(cost: float) -> void:
	stamina = maxf(0.0, stamina - cost)
	stam_regen_delay = 0.85
	stamina_changed.emit(stamina, max_stamina)

func _die() -> void:
	if dead:
		return
	dead = true
	state = S.DEAD
	invuln = 999.0
	anim.play("death")
	anim.modulate = Color.WHITE
	AudioMgr.sfx("death", 0.0, 0)
	GameState.on_player_death()
	SaveSys.data["meta"]["stats"]["deaths"] = int(SaveSys.data["meta"]["stats"]["deaths"]) + 0  # already counted in on_player_death
	died.emit()
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(14.0)
	# death overlay handled by Game scene
	await get_tree().create_timer(1.6).timeout
	get_tree().call_group("game", "on_player_died")

# ---------------- abilities ----------------
func uses_mana() -> bool:
	return weapon_id == "abyssal_staff"

func ability_uses_mana(id: String) -> bool:
	return uses_mana() and id in MAGIC_ABILITIES

func _try_ability(slot: String) -> void:
	if dead or attacking or dodging or state == S.HURT or state == S.CAST or state == S.PARRY:
		return
	var id: String = GameState.abilities.get(slot, "")
	if id == "":
		return
	if cooldowns.get(id, 0.0) > 0.0:
		AudioMgr.sfx("ui_back", 0.1, -6)
		return
	# A drain with no vulnerable target is not a cast: no resource, cooldown,
	# animation or Echo recording is consumed.
	if id == "soul_drain" and preload("res://scripts/player/soul_drain_rules.gd").find_target(self) == null:
		AudioMgr.sfx("ui_back", 0.1, -6)
		return
	var ab: Dictionary = DB.ABILITIES[id]
	var cost := 0.0
	var mana_cost := ability_uses_mana(id)
	if ab.has("cost_stam"):
		cost = ab["cost_stam"] * stats["ability_cost_mult"]
		if (mana if mana_cost else stamina) < cost:
			AudioMgr.sfx("ui_back", 0.1, -6)
			return
	if ab.has("cost_hp_pct"):
		var hp_cost: float = max_hp * ab["cost_hp_pct"]
		if hp - hp_cost <= 1.0:
			AudioMgr.sfx("ui_back", 0.1, -6)
			return
		hp -= hp_cost
		hp_changed.emit(hp, max_hp)
		_update_bars()
	if cost > 0.0:
		if mana_cost:
			mana = maxf(0.0,mana-cost)
			mana_regen_delay = 1.0
			mana_changed.emit(mana,max_mana)
		else:
			_spend_stamina(cost)

	var cd: float = ab["cooldown"] * (1.0 - stats["cd_reduce"])
	cooldowns[id] = cd
	state = S.CAST
	cast_timer = 0.35
	cast_ability = id
	anim.play("cast")
	if recorder:
		recorder.record_event("ability", {"id": id, "aim": aim_angle, "damage": float(stats["damage"]), "max_hp": max_hp})
	ability_used.emit(slot)
	AudioMgr.sfx("ability", 0.06)
	_execute_ability(id)

func _execute_ability(id: String) -> void:
	var scene := get_parent()
	match id:
		"ashen_nova":
			preload("res://scripts/player/ashen_nova.gd").cast(self,float(stats["damage"])*1.25,"player")
			AudioMgr.sfx("ability",0.1,-4)
		"shadow_dash":
			dodging = true
			dodge_timer = 0.26
			dodge_dir = Vector2.from_angle(aim_angle)
			invuln = 0.3
			perfect_dodge_armed = false
			AudioMgr.sfx("dash", 0.05)
			var v := preload("res://scripts/vfx/floating_vfx.gd").new()
			v.kind = "puff"
			scene.add_child(v)
			v.global_position = global_position
		"soul_strike":
			for i in 3:
				var bolt := preload("res://scripts/player/soul_bolt.gd").new()
				var spread := (i - 1) * 0.18
				bolt.dir = Vector2.from_angle(aim_angle + spread)
				bolt.speed = 640.0
				bolt.dmg = stats["damage"] * 2.6
				bolt.from_player = true
				bolt.pierce = true
				scene.add_child(bolt)
				bolt.global_position = global_position + bolt.dir * 18.0
		"phantom_blade":
			# 3 seeking spectral blades
			var enemies := get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses")
			for i in 3:
				var target = enemies[randi() % enemies.size()] if enemies.size() > 0 else null
				var blade := preload("res://scripts/player/phantom_blade.gd").new()
				blade.dmg = stats["damage"] * 1.7
				blade.target = target if (target and is_instance_valid(target)) else null
				blade.dir = Vector2.from_angle(aim_angle + (i - 1) * 0.5)
				scene.add_child(blade)
				blade.global_position = global_position
		"blood_pact":
			# Health cost was already paid in _try_ability.
			dmg_bonus_mult = 2.0
			blood_pact_timer = 6.0
			hp_changed.emit(hp, max_hp)
			_update_bars()
			AudioMgr.sfx("heal", 0.1, -8)
			var v := preload("res://scripts/vfx/floating_vfx.gd").new()
			v.kind = "blood"
			scene.add_child(v)
			v.global_position = global_position
		"abyssal_wave":
			var wave := preload("res://scripts/player/abyss_wave.gd").new()
			wave.dir = Vector2.from_angle(aim_angle)
			wave.dmg = stats["damage"] * 2.2
			scene.add_child(wave)
			wave.global_position = global_position
			AudioMgr.sfx("projectile", 0.1, -2)
		"soul_drain":
			var rules = preload("res://scripts/player/soul_drain_rules.gd")
			var target = rules.find_target(self)
			if rules.deal_damage(target,self,float(stats["damage"])*1.5):
				_heal(max_hp * 0.08 + 8.0)
				AudioMgr.sfx("echo_hit", 0.05)

# ---------------- misc ----------------
func _update_animation() -> void:
	if dead or dodging:
		return
	if state == S.ATTACK and attacking:
		if anim.animation != "attack" or not anim.is_playing():
			anim.play("attack")
		# pick frame from combo + phase
		var base := combo_index * 4
		var f := 0
		match attack_phase:
			"windup": f = base + 0
			"active": f = base + 2
			"recover": f = base + 3
		anim.frame = clampi(f, 0, 11)
		return
	if state == S.RUN:
		if anim.animation != "run":
			anim.play("run")
	elif state == S.IDLE:
		if anim.animation != "idle":
			anim.play("idle")

func _update_weapon_overlay(delta: float) -> void:
	if weapon_sprite == null:
		return
	# hold position based on aim
	var hand_target := Vector2.from_angle(aim_angle) * 14.0 + Vector2(0, -4)
	var rot_target := aim_angle + 0.6
	if state == S.PARRY:
		hand_target = Vector2.from_angle(parry_angle) * 18.0 + Vector2(0,-6)
		rot_target = parry_angle - 1.15
	elif attacking:
		match attack_phase:
			"windup": rot_target = aim_angle - 1.6
			"active": rot_target = aim_angle + 0.9
			"recover": rot_target = aim_angle + 1.4
		hand_target = Vector2.from_angle(aim_angle) * 20.0 + Vector2(0, -6)
	weapon_sprite.position = weapon_sprite.position.lerp(hand_target, 14.0 * delta)
	weapon_sprite.rotation = lerp_angle(weapon_sprite.rotation, rot_target, 16.0 * delta)
	weapon_sprite.flip_h = false
	weapon_sprite.scale.y = 1.0

func _update_bars() -> void:
	# HUD listens via signals
	pass

func get_aim() -> float:
	return aim_angle

func is_perfect_dodge_window() -> bool:
	return dodging and perfect_dodge_armed and invuln > 0.14
