extends Node
## GameState: current run state + permanent meta progression bridge.

signal run_changed
signal player_stats_changed
signal echoes_changed

# --- current run ---
var in_run: bool = false
var current_area: int = 0
var current_room: String = ""
var run_seed: int = 0
var run_loot_rarity_profile: int = 1
var souls: int = 0              # run currency (lost on death, partially)
var kills_this_run: int = 0

# --- run inventory ---
var run_upgrades: Array = []    # ids from DB.RUN_UPGRADES
var artifacts: Array = []       # ids from DB.ARTIFACTS
var curses: Array = []          # ids from DB.CURSES
var weapon_id: String = "broken_blade"
var weapon_level: int = 0       # smith upgrades within run
var abilities := {"q": "shadow_dash", "e": "", "r": ""}
var unlocked_abilities_run: Array = ["shadow_dash"]
# Run-only bag with independent weapon, armor and relic slots.
var loot_bag: Array = []
var equipped_loot_index := -1
var equipped_weapon_index := -1
var equipped_armor_index := -1
var base_weapon_id := "broken_blade"

# --- player stats (recomputed) ---
var stats := {
	"max_hp": 100.0, "max_stamina": 100.0, "max_mana": 75.0, "damage": 0.0, "defense": 0.0,
	"speed_mult": 1.0, "crit": 0.0, "crit_dmg": 0.5, "reach_mult": 1.0,
	"atk_speed_mult": 1.0, "stam_regen_mult": 1.0, "ability_cost_mult": 1.0,
	"cd_reduce": 0.0, "echo_dmg": 0.0, "echo_speed": 1.0, "echo_hp": 0.0,
	"echo_revive": 0.0, "max_echoes": 5, "lifesteal": 0.0, "kill_heal": 0.0,
	"boss_dmg": 0.0, "dodge_dist": 1.0, "shard_gain": 1.0, "stagger_mult": 1.0,
	"perfect_stam": 0.0, "perfect_freeze": 0.0, "cheat_death": 0, "slow_hit": 0.0,
	"defense_mult": 1.0, "dmg_taken_mult": 1.0, "enemy_hp_mult": 1.0,
	"low_hp_dmg": 0.0, "echo_stack_dmg": 0.0, "echo_kill_heal": 0,
}

var cheat_death_used: bool = false
var boss_no_damage: bool = true   # track for achievement during current boss fight
var active_echo_count: int = 0

func _ready() -> void:
	pass

# ================= META =================
func meta() -> Dictionary:
	return SaveSys.meta()

func shards() -> int:
	return int(SaveSys.meta()["shards"])

func spend_shards(n: int) -> bool:
	if shards() < n:
		return false
	SaveSys.data["meta"]["shards"] = shards() - n
	SaveSys.save_game()
	return true

func upgrade_level(id: String) -> int:
	return int(SaveSys.meta()["upgrades"].get(id, 0))

func buy_upgrade(id: String) -> bool:
	var u: Dictionary = DB.UPGRADES.get(id, {})
	if u.is_empty():
		return false
	var lvl := upgrade_level(id)
	if lvl >= int(u["max"]):
		return false
	if shards() < int(u["cost"]):
		return false
	SaveSys.data["meta"]["shards"] = shards() - int(u["cost"])
	SaveSys.data["meta"]["upgrades"][id] = lvl + 1
	SaveSys.save_game()
	return true

# ================= PERMANENT SKILL TREE =================
const SKILL_TREE = preload("res://scripts/skills/skill_tree.gd")
func skill_learned(id: String) -> bool:
	return SKILL_TREE.NODES.has(id) and bool(SaveSys.meta().get("skills",{}).get(id,false))

func skill_requirement_met(id: String) -> bool:
	if id.is_empty(): return true
	if skill_learned(id): return true
	if not SKILL_TREE.NODES.has(id): return false
	var ability: String = str(SKILL_TREE.NODES[id].get("ability",""))
	return not ability.is_empty() and ability in SaveSys.meta().get("legacy_skill_abilities",[])

func can_learn_skill(id: String) -> bool:
	if not SKILL_TREE.NODES.has(id) or skill_learned(id): return false
	var node: Dictionary = SKILL_TREE.NODES[id]
	if not str(node.get("ability","")).is_empty() and node["ability"] in SaveSys.meta().get("legacy_skill_abilities",[]): return false
	var parent: String = node["requires"]
	return skill_requirement_met(parent) and shards() >= int(node["cost"])

func learn_skill(id: String) -> bool:
	if not can_learn_skill(id): return false
	var node: Dictionary = SKILL_TREE.NODES[id]
	SaveSys.data["meta"]["shards"] = shards() - int(node["cost"])
	SaveSys.data["meta"]["skills"][id] = true
	recompute_stats()
	SaveSys.save_game()
	return true

func ability_available(id: String) -> bool:
	if id == "shadow_dash" or id in SKILL_TREE.BASE_ABILITIES: return true
	if id in SaveSys.meta().get("legacy_skill_abilities",[]): return true
	for key in SKILL_TREE.ORDER:
		var node: Dictionary = SKILL_TREE.NODES[key]
		if node.get("ability","") == id: return skill_learned(key)
	return false

# ================= RUN LIFECYCLE =================
func start_run() -> void:
	in_run = true
	current_area = 0
	current_room = ""
	run_seed = randi() % 1000000000
	run_loot_rarity_profile = clampi(Settings.loot_rarity_profile,0,2)
	souls = 0
	kills_this_run = 0
	run_upgrades = []
	loot_bag = []
	equipped_loot_index = -1
	equipped_weapon_index = -1
	equipped_armor_index = -1
	base_weapon_id = "broken_blade"
	artifacts = []
	curses = []
	weapon_id = "broken_blade"
	weapon_level = 0
	abilities = {"q": "shadow_dash", "e": "", "r": ""}
	unlocked_abilities_run = ["shadow_dash"]
	cheat_death_used = false
	recompute_stats()
	SaveSys.data["meta"]["stats"]["runs"] = int(SaveSys.data["meta"]["stats"]["runs"]) + 1
	SaveSys.save_game()
	run_changed.emit()

func end_run(win: bool) -> void:
	in_run = false
	SaveSys.data["run"] = null
	if win:
		SaveSys.data["meta"]["stats"]["wins"] = int(SaveSys.data["meta"]["stats"]["wins"]) + 1
	SaveSys.save_game()
	run_changed.emit()

func add_souls(n: int, persist: bool = true) -> void:
	var gain := int(round(n * stats["shard_gain"]))
	souls += gain
	SaveSys.add_shards(gain)
	if persist: SaveSys.save_game()

func on_player_death() -> void:
	SaveSys.data["meta"]["stats"]["deaths"] = int(SaveSys.data["meta"]["stats"]["deaths"]) + 1

# ================= STAT RECOMPUTE =================
func recompute_stats() -> void:
	var s := {
		"max_hp": 100.0, "max_stamina": 100.0, "max_mana": 75.0, "damage": 0.0, "defense": 0.0,
		"speed_mult": 1.0, "crit": 0.0, "crit_dmg": 0.5, "reach_mult": 1.0,
		"atk_speed_mult": 1.0, "stam_regen_mult": 1.0, "ability_cost_mult": 1.0,
		"cd_reduce": 0.0, "echo_dmg": 0.0, "echo_speed": 1.0, "echo_hp": 0.0,
		"echo_revive": 0.0, "max_echoes": 5, "lifesteal": 0.0, "kill_heal": 0.0,
		"boss_dmg": 0.0, "dodge_dist": 1.0, "shard_gain": 1.0, "stagger_mult": 1.0,
		"perfect_stam": 0.0, "perfect_freeze": 0.0, "cheat_death": 0, "slow_hit": 0.0,
		"defense_mult": 1.0, "dmg_taken_mult": 1.0, "enemy_hp_mult": 1.0,
		"low_hp_dmg": 0.0, "echo_stack_dmg": 0.0, "echo_kill_heal": 0,
	}
	# permanent upgrades
	for id in DB.UPGRADES:
		var u: Dictionary = DB.UPGRADES[id]
		var lvl := upgrade_level(id)
		if lvl <= 0:
			continue
		match u["stat"]:
			"max_hp": s["max_hp"] += u["value"] * lvl
			"max_stamina": s["max_stamina"] += u["value"] * lvl
			"max_mana": s["max_mana"] += u["value"] * lvl
			"damage": s["damage"] += u["value"] * lvl
			"defense": s["defense"] += u["value"] * lvl
			"lifesteal": s["lifesteal"] += u["value"] * lvl
			"speed": s["speed_mult"] += u["value"] * lvl
			"echo_dmg": s["echo_dmg"] += u["value"] * lvl
			"echo_hp": s["echo_hp"] += u["value"] * lvl
			"cd_reduce": s["cd_reduce"] += u["value"] * lvl
			"shard_gain": s["shard_gain"] += u["value"] * lvl
	# weapon base
	var w: Dictionary = DB.weapon(weapon_id)
	s["damage"] += float(w["dmg"]) + weapon_level * 4.0
	s["reach_mult"] *= 1.0 + weapon_level * 0.05
	s["crit"] += float(w["crit_chance"])
	# Passive nodes are applied once per recomputation, never to old recordings.
	for id in SKILL_TREE.ORDER:
		var node: Dictionary = SKILL_TREE.NODES[id]
		if node["kind"] == "passive" and skill_learned(id):
			_apply_mods(s,node["mods"])
	# run upgrades + artifacts + curses
	var all_mods := {}
	for list in [run_upgrades, artifacts, curses]:
		for rid in list:
			var src: Dictionary
			if DB.RUN_UPGRADES.has(rid):
				src = DB.RUN_UPGRADES[rid]["mods"]
			elif DB.ARTIFACTS.has(rid):
				src = DB.ARTIFACTS[rid]["mods"]
			elif DB.CURSES.has(rid):
				src = DB.CURSES[rid]["mods"]
			else:
				continue
			for k in src:
				all_mods[k] = all_mods.get(k, 0.0) + float(src[k])
	for index in [equipped_loot_index, equipped_armor_index]:
		if index >= 0 and index < loot_bag.size():
			var gear_mods: Dictionary = preload("res://scripts/loot/loot_data.gd").mods(loot_bag[index])
			for k in gear_mods: all_mods[k] = all_mods.get(k, 0.0) + float(gear_mods[k])
	_apply_mods(s, all_mods)
	# echo stack bonus (chorus artifact)
	if all_mods.get("echo_stack_dmg", 0.0) > 0.0:
		s["echo_stack_dmg"] = all_mods["echo_stack_dmg"]
	s["max_hp"] = maxf(s["max_hp"], 40.0)
	s["max_stamina"] = maxf(s["max_stamina"], 40.0)
	s["max_mana"] = maxf(s["max_mana"], 20.0)
	stats = s
	player_stats_changed.emit()

func _apply_mods(s: Dictionary, m: Dictionary) -> void:
	for k in m:
		var v: float = m[k]
		match k:
			"dmg_mult": s["damage"] *= (1.0 + v)
			"crit": s["crit"] += v
			"crit_dmg": s["crit_dmg"] += v
			"reach": s["reach_mult"] *= (1.0 + v)
			"atk_speed": s["atk_speed_mult"] *= (1.0 + v)
			"defense_mult": s["dmg_taken_mult"] *= (1.0 - clampf(v, 0.0, 0.9))
			"defense": s["defense"] += v
			"kill_heal": s["kill_heal"] += v
			"lifesteal": s["lifesteal"] += v
			"dodge_dist": s["dodge_dist"] *= (1.0 + v)
			"stamina": s["max_stamina"] += v
			"mana": s["max_mana"] += v
			"hp": s["max_hp"] += v
			"hp_mult": s["max_hp"] *= (1.0 + v)
			"stam_regen": s["stam_regen_mult"] *= (1.0 + v)
			"speed": s["speed_mult"] *= (1.0 + v)
			"ability_cost": s["ability_cost_mult"] *= (1.0 + v)
			"echo_dmg": s["echo_dmg"] += v
			"echo_speed": s["echo_speed"] *= (1.0 + v)
			"echo_hp": s["echo_hp"] += v
			"echo_revive": s["echo_revive"] += v
			"max_echoes": s["max_echoes"] += int(v)
			"boss_dmg": s["boss_dmg"] += v
			"shard_gain": s["shard_gain"] += v
			"stagger": s["stagger_mult"] *= (1.0 + v)
			"perfect_stam": s["perfect_stam"] += v
			"perfect_freeze": s["perfect_freeze"] = maxf(s["perfect_freeze"], v)
			"cheat_death": s["cheat_death"] += int(v)
			"slow_hit": s["slow_hit"] = maxf(s["slow_hit"], v)
			"cd_reduce": s["cd_reduce"] += v
			"low_hp_dmg": s["low_hp_dmg"] = maxf(s["low_hp_dmg"], v)
			"enemy_hp_mult": s["enemy_hp_mult"] *= (1.0 + v)
			"dmg_taken_mult": s["dmg_taken_mult"] *= (1.0 + v)

# ================= ABILITIES =================
func unlock_ability(id: String, persist: bool = true) -> void:
	if not unlocked_abilities_run.has(id):
		unlocked_abilities_run.append(id)
	if abilities["e"] == "":
		abilities["e"] = id
	elif abilities["r"] == "":
		abilities["r"] = id
	recompute_stats()
	if persist: SaveSys.save_game()

func equip_ability(slot: String, id: String) -> void:
	if slot in ["q", "e", "r"] and (id == "" or unlocked_abilities_run.has(id)):
		abilities[slot] = id

# ================= EQUIPMENT =================
func add_run_upgrade(id: String) -> void:
	if not run_upgrades.has(id) and DB.RUN_UPGRADES.has(id):
		run_upgrades.append(id)
		recompute_stats()

func add_artifact(id: String, persist: bool = true) -> void:
	if not artifacts.has(id) and DB.ARTIFACTS.has(id):
		artifacts.append(id)
		var found: Array = SaveSys.meta()["artifacts_found"]
		if not found.has(id):
			found.append(id)
		recompute_stats()
		if persist: SaveSys.save_game()
		check_artifact_achievement()

func add_curse(id: String) -> void:
	if not curses.has(id) and DB.CURSES.has(id):
		curses.append(id)
		recompute_stats()

func check_artifact_achievement() -> void:
	var found: Array = SaveSys.meta()["artifacts_found"]
	if found.size() >= DB.ARTIFACTS.size():
		award("all_artifacts")

func award(id: String) -> void:
	if SaveSys.add_achievement(id):
		get_tree().call_group("achievement_ui", "show_achievement", id)

func record_stat(key: String, value: float, mode := "add") -> void:
	var st: Dictionary = SaveSys.stats()
	if mode == "max":
		st[key] = maxf(float(st.get(key, 0.0)), value)
	elif mode == "add":
		st[key] = float(st.get(key, 0.0)) + value
	# Stats are flushed with the next checkpoint, death, or title transition.
	# Writing a JSON backup on every damage tick caused combat hitches.
