extends RefCounted
## Item-only differences, not the player's final damage or derived statistics.
const Loot = preload("res://scripts/loot/loot_data.gd")
const ORDER := ["dmg_mult", "hp", "stamina", "defense", "crit", "echo_dmg", "speed"]
const PERCENT := ["dmg_mult", "crit", "echo_dmg", "speed"]
const NAMES := {
	"dmg_mult": ["Weapon damage", "Урон оружия"],
	"hp": ["Max health", "Макс. здоровье"],
	"stamina": ["Max stamina", "Макс. выносливость"],
	"defense": ["Defense", "Защита"],
	"crit": ["Critical chance", "Шанс крита"],
	"echo_dmg": ["Echo damage", "Урон Эхо"],
	"speed": ["Move speed", "Скорость"],
}

static func _number(value: float) -> String:
	var rounded := snappedf(value, 0.01)
	if is_zero_approx(rounded): return "0"
	return ("+" if rounded > 0 else "−") + str(absf(rounded)).trim_suffix(".0")

static func modifier_lines(candidate: Dictionary, current: Dictionary, ru: bool) -> Array[String]:
	var result: Array[String] = []
	var next := Loot.mods(candidate)
	var previous := Loot.mods(current)
	for key in ORDER:
		var delta := float(next.get(key, 0.0)) - float(previous.get(key, 0.0))
		if absf(delta) < 0.00001: continue
		var value := delta * 100.0 if key in PERCENT else delta
		# Crit is a chance, so the change is in percentage points.
		var unit := (" п.п." if ru else " pp") if key == "crit" else ("%" if key in PERCENT else "")
		result.append(str(NAMES[key][1 if ru else 0]) + " " + _number(value) + unit)
	return result

static func weapon_lines(candidate: Dictionary, current: Dictionary, ru: bool) -> Array[String]:
	var result: Array[String] = []
	var specs := [["dmg", "Damage", "Урон"], ["reach", "Reach", "Дальность"], ["stam", "Stamina", "Выносливость"]]
	for spec in specs:
		var key: String = spec[0]
		if not candidate.has(key) or not current.has(key): continue
		var delta := float(candidate[key]) - float(current[key])
		result.append(str(spec[2 if ru else 1]) + " " + _number(delta))
	return result
