extends RefCounted
## Compact, versioned run-only equipment. Names and modifiers are derived from
## validated IDs, not arbitrary values read from save data.
const CAPACITY := 12
const Balance = preload("res://scripts/loot/loot_balance.gd")
const BASES := {
	"ring": {"en":"Ring", "ru":"Кольцо", "icon":"echo"},
	"amulet": {"en":"Amulet", "ru":"Амулет", "icon":"soul"},
	"talisman": {"en":"Talisman", "ru":"Талисман", "icon":"skull"},
	"seal": {"en":"Seal", "ru":"Печать", "icon":"shield"},
}
const RARITIES := {
	"common": {"en":"Worn", "ru":"Ветхий", "color":Color("b8b5ad"), "power":1.0},
	"magic": {"en":"Enchanted", "ru":"Зачарованный", "color":Color("69b3e0"), "power":1.5},
	"rare": {"en":"Exalted", "ru":"Возвышенный", "color":Color("dbc075"), "power":2.0},
	"legendary": {"en":"Deathless", "ru":"Бессмертный", "color":Color("df8f55"), "power":3.0},
}
const AFFIXES := {
	"might": {"en":"Might", "ru":"Мощь", "stat":"dmg_mult", "base":0.05, "percent":true},
	"vigor": {"en":"Vigor", "ru":"Жизнь", "stat":"hp", "base":8.0, "percent":false},
	"wind": {"en":"Wind", "ru":"Выносливость", "stat":"stamina", "base":7.0, "percent":false},
	"ward": {"en":"Warding", "ru":"Защита", "stat":"defense", "base":0.5, "percent":false},
	"precision": {"en":"Precision", "ru":"Меткость", "stat":"crit", "base":0.02, "percent":true},
	"echo": {"en":"Echoes", "ru":"Эхо", "stat":"echo_dmg", "base":0.08, "percent":true},
}

static func roll(seed_value: int, room: int, roll_index: int, boss: bool, forced := false, balance: Dictionary = {}) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 32452843 * (room + 1) + 7919 * (roll_index + 1)
	if not boss and not forced and rng.randf() >= Balance.chance(balance,"relic_drop"): return {}
	var r := rng.randf()
	var rarity: String = Balance.rarity(r,boss,balance)
	var bases := BASES.keys()
	var affixes := AFFIXES.keys()
	return {"v":1, "base":bases[rng.randi_range(0,bases.size()-1)], "rarity":rarity, "affix":affixes[rng.randi_range(0,affixes.size()-1)]}

const DROP_WEAPONS := {
	"grave_sabre": {"en":"Grave Sabre", "ru":"Могильная сабля"},
	"hunter_fang": {"en":"Hunter's Fang", "ru":"Клык охотника"},
}

static func chest_reward(seed_value: int, room: int, balance: Dictionary = {}) -> Dictionary:
	# Chests guarantee an item, with a separately tunable small gear chance.
	# Rarity of relics uses the same tunable distribution as normal drops.
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 49979687 * (room + 1) + 32416190071
	if rng.randf() < Balance.chance(balance,"chest_gear_drop"):
		match rng.randi_range(0,3):
			0: return {"v":2,"base":"weapon","rarity":"rare","weapon":"grave_sabre"}
			1: return {"v":2,"base":"weapon","rarity":"rare","weapon":"hunter_fang"}
			2: return {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"}
			_: return {"v":3,"base":"armor","rarity":"rare","armor":"hunter_mantle"}
	return roll(seed_value,room,9001,false,true,balance)

static func weapon_reward(boss_id: String) -> Dictionary:
	# First boss awards a specific weapon, not an arbitrary item from an RNG pool.
	if boss_id == "executioner":
		return {"v":2, "base":"weapon", "rarity":"rare", "weapon":"grave_sabre"}
	return {}

static func monster_weapon(seed_value: int, room: int, roll_index: int, kind: String, balance: Dictionary = {}) -> Dictionary:
	if kind != "hunter": return {}
	# A separate seeded stream never consumes gameplay RNG or changes relic rolls.
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 15485863 * (room + 1) + 104729 * (roll_index + 1) + 982451653
	if rng.randf() >= Balance.chance(balance,"hunter_weapon_drop"): return {}
	return {"v":2, "base":"weapon", "rarity":"rare", "weapon":"hunter_fang"}

const DROP_ARMOR := {
	"brute_plate": {"en":"Brute's Plate", "ru":"Панцирь громилы", "mods":{"defense":3.0,"speed":-0.10}},
	"hunter_mantle": {"en":"Hunter's Mantle", "ru":"Накидка охотника", "mods":{"speed":0.08,"crit":0.04}},
}

static func monster_armor(seed_value: int, room: int, roll_index: int, kind: String, balance: Dictionary = {}) -> Dictionary:
	if kind not in ["brute", "hunter"]: return {}
	# Independent seeded stream; neither relics nor gameplay RNG are consumed.
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 67867967 * (room + 1) + 104723 * (roll_index + 1) + 86028121
	if rng.randf() >= Balance.chance(balance,"brute_armor_drop" if kind == "brute" else "hunter_armor_drop"): return {}
	return {"v":3, "base":"armor", "rarity":"rare", "armor":"brute_plate" if kind == "brute" else "hunter_mantle"}

static func is_armor(item) -> bool:
	return item is Dictionary and int(item.get("v",0)) == 3 and item.get("base","") == "armor" and DROP_ARMOR.has(item.get("armor","")) and item.get("rarity","") == "rare"

static func is_weapon(item) -> bool:
	return item is Dictionary and int(item.get("v",0)) == 2 and item.get("base","") == "weapon" and DROP_WEAPONS.has(item.get("weapon","")) and item.get("rarity","") == "rare"

static func valid(item) -> bool:
	if is_weapon(item) or is_armor(item): return true
	return item is Dictionary and int(item.get("v",0)) == 1 and BASES.has(item.get("base","")) and RARITIES.has(item.get("rarity","")) and AFFIXES.has(item.get("affix",""))

static func icon_path(item: Dictionary) -> String:
	if is_weapon(item): return "res://assets/sprites/weapons/icon_%s.png" % item.weapon
	if is_armor(item): return "res://assets/ui/loot_armor_%s.png" % item.armor
	return "res://assets/ui/loot_%s.png" % item.base

static func mods(item: Dictionary) -> Dictionary:
	if not valid(item) or is_weapon(item): return {}
	if is_armor(item): return DROP_ARMOR[item.armor].mods.duplicate(true)
	var a: Dictionary = AFFIXES[item.affix]
	return {a.stat: float(a.base) * float(RARITIES[item.rarity].power)}

static func item_name(item: Dictionary, russian: bool) -> String:
	if not valid(item): return "—"
	if is_weapon(item): return str(DROP_WEAPONS[item.weapon].ru if russian else DROP_WEAPONS[item.weapon].en)
	if is_armor(item): return str(DROP_ARMOR[item.armor].ru if russian else DROP_ARMOR[item.armor].en)
	var base: Dictionary = BASES[item.base]
	var rarity: Dictionary = RARITIES[item.rarity]
	var affix: Dictionary = AFFIXES[item.affix]
	# Avoid misleading Russian grammatical gender by displaying rarity separately.
	return (str(base.ru) + " · " + str(affix.ru)) if russian else (str(base.en) + " of " + str(affix.en))

static func rarity_name(item: Dictionary, russian: bool) -> String:
	if not valid(item): return "—"
	var names := {"common":"ОБЫЧНЫЙ", "magic":"МАГИЧЕСКИЙ", "rare":"РЕДКИЙ", "legendary":"ЛЕГЕНДАРНЫЙ"}
	var english := {"common":"COMMON", "magic":"MAGIC", "rare":"RARE", "legendary":"LEGENDARY"}
	return names[item.rarity] if russian else english[item.rarity]

static func description(item: Dictionary, russian: bool) -> String:
	if not valid(item): return "—"
	if is_armor(item) and item.armor == "hunter_mantle": return "+8% скорости · +4 п.п. крита\nБез бонуса защиты" if russian else "+8% move speed · +4 pp crit\nNo defense bonus"
	if is_armor(item): return "+3 защита · −10% скорости\nШтраф складывается с бонусами" if russian else "+3 defense · −10% move speed\nPenalty adds to other speed bonuses"
	if is_weapon(item):
		if item.weapon == "hunter_fang":
			return "База: урон 9 · дальность 54\n3-й удар отбрасывает обычных врагов" if russian else "Base damage 9 · reach 54\nThird hit pushes non-boss foes"
		return "База: урон 13 · дальность 74\n2 удара; второй — 180% урона" if russian else "Base damage 13 · reach 74\n2-hit chain; finisher deals 180%"
	var a: Dictionary = AFFIXES[item.affix]
	var value: float = float(a.base) * float(RARITIES[item.rarity].power)
	var labels := {"might":["weapon damage","урон оружия"], "vigor":["maximum health","макс. здоровье"], "wind":["maximum stamina","макс. выносливость"], "ward":["defense","защита"], "precision":["critical chance","шанс критического удара"], "echo":["echo damage","урон эха"]}
	var shown := str(snappedf(value * 100.0, 0.01)) + "%" if a.percent else str(snappedf(value, 0.01))
	return "+%s %s" % [shown, labels[item.affix][1 if russian else 0]]

static func color(item: Dictionary) -> Color:
	return RARITIES[item.rarity].color if valid(item) else Color.WHITE
