extends Node
## DB: static game content — weapons, abilities, enemies, upgrades, artifacts, curses, achievements, dialogue.

# ============ WEAPONS ============
# dmg: base damage; speed: seconds per light attack; reach: px; stam: stamina per swing
# combo: number of light attacks in chain; windup/active/recover in seconds
const WEAPONS := {
	"broken_blade": {
		"name": "The Broken Blade", "desc": "A chipped sword that remembers every hand that held it. Balanced three-hit chain; the final strike is empowered.",
		"dmg": 14, "speed": 0.38, "reach": 62.0, "stam": 16, "combo": 3,
		"windup": 0.10, "active": 0.12, "recover": 0.16, "heavy_mult": 2.1, "arc": 1.0, "finisher_mult": 1.35,
		"crit_chance": 0.10, "icon": "blade",
	},
	"grave_sabre": {
		"name": "Grave Sabre", "desc": "A long duelist's blade. Narrow two-hit chain with a powerful second cut.",
		"dmg": 13, "speed": 0.34, "reach": 74.0, "stam": 14, "combo": 2,
		"windup": 0.09, "active": 0.10, "recover": 0.15, "heavy_mult": 1.85, "arc": 0.68, "finisher_mult": 1.8,
		"crit_chance": 0.13, "icon": "grave_sabre",
	},
	"hunter_fang": {
		"name": "Hunter's Fang", "desc": "A hooked dueling knife: quick three-hit chain, with the last cut pushing lesser foes away.",
		"dmg": 9, "speed": 0.29, "reach": 54.0, "stam": 10, "combo": 3,
		"windup": 0.07, "active": 0.10, "recover": 0.12, "heavy_mult": 1.7, "arc": 0.70, "finisher_mult": 1.2,
		"finisher_knockback": 600.0, "crit_chance": 0.14, "icon": "hunter_fang",
	},
	"reaper": {
		"name": "The Reaper", "desc": "A scythe hewn from grave-stone. Slow, exceptionally wide arcs that carve through groups.",
		"dmg": 26, "speed": 0.62, "reach": 84.0, "stam": 26, "combo": 2,
		"windup": 0.20, "active": 0.16, "recover": 0.26, "heavy_mult": 2.5, "arc": 1.75,
		"crit_chance": 0.08, "icon": "scythe",
	},
	"twin_daggers": {
		"name": "Twin Daggers", "desc": "Fang and Fang. Rapid narrow cuts; the fourth hit is empowered.",
		"dmg": 9, "speed": 0.22, "reach": 48.0, "stam": 9, "combo": 4,
		"windup": 0.06, "active": 0.10, "recover": 0.10, "heavy_mult": 1.7, "arc": 0.72, "finisher_mult": 1.60,
		"crit_chance": 0.20, "icon": "daggers",
	},
	"abyssal_staff": {
		"name": "Abyssal Staff", "desc": "Channels bolts of un-light from between the worlds. Heavy bolts pierce multiple enemies.",
		"dmg": 12, "speed": 0.45, "reach": 420.0, "stam": 14, "combo": 2,
		"windup": 0.12, "active": 0.10, "recover": 0.22, "heavy_mult": 2.0, "heavy_pierces": true,
		"crit_chance": 0.12, "icon": "staff", "ranged": true,
		"projectile_speed": 520.0, "projectile_cost": 0.0,
	},
}

# ============ ABILITIES (Q/E/R slots) ============
const ABILITIES := {
	"ashen_nova": {
		"name": "Ashen Nova", "desc": "Release a close-range burst of ash around you.",
		"cost_stam": 30, "cooldown": 9.0, "icon": "nova", "unlock_flag": "ashen_nova",
	},
	"shadow_dash": {
		"name": "Shadow Dash", "desc": "Blink forward through shadow. Grants brief invulnerability.",
		"cost_stam": 30, "cooldown": 3.0, "icon": "dash", "slot_default": "q",
	},
	"soul_strike": {
		"name": "Soul Strike", "desc": "A crushing blow of condensed soul energy in a line.",
		"cost_stam": 25, "cooldown": 5.0, "icon": "soul", "slot_default": "e", "unlock_flag": "soul_strike",
	},
	"phantom_blade": {
		"name": "Phantom Blade", "desc": "Summon a spectral blade that echoes your own swing.",
		"cost_stam": 20, "cooldown": 6.0, "icon": "phantom", "slot_default": "r", "unlock_flag": "phantom_blade",
	},
	"blood_pact": {
		"name": "Blood Pact", "desc": "Sacrifice health to double attack damage for a short time.",
		"cost_hp_pct": 0.12, "cooldown": 14.0, "icon": "blood", "unlock_flag": "blood_pact",
	},
	"abyssal_wave": {
		"name": "Abyssal Wave", "desc": "Release a wave of abyssal energy that knocks foes back.",
		"cost_stam": 35, "cooldown": 8.0, "icon": "wave", "unlock_flag": "abyssal_wave",
	},
	"soul_drain": {
		"name": "Soul Drain", "desc": "Siphon life from a wounded enemy to restore your own.",
		"cost_stam": 20, "cooldown": 10.0, "icon": "drain", "unlock_flag": "soul_drain",
	},
}

# ============ ENEMIES ============
const ENEMIES := {
	"lost": {
		"name": "The Lost", "hp": 46, "dmg": 10, "speed": 74.0, "aggro": 300.0,
		"attack_range": 46.0, "windup": 0.45, "active": 0.15, "recover": 0.55,
		"telegraph": 0.40, "shard_reward": 4, "scale": 1.0,
		"desc": "Cursed warriors who forgot why they fight. They only remember how.",
	},
	"hunter": {
		"name": "The Hunter", "hp": 34, "dmg": 9, "speed": 132.0, "aggro": 380.0,
		"attack_range": 44.0, "windup": 0.28, "active": 0.12, "recover": 0.42,
		"telegraph": 0.25, "shard_reward": 5, "scale": 0.92,
		"desc": "Fast, circling predators that alternate close strikes and lunges.",
	},
	"wraith": {
		"name": "The Wraith", "hp": 30, "dmg": 12, "speed": 92.0, "aggro": 340.0,
		"attack_range": 42.0, "windup": 0.35, "active": 0.14, "recover": 0.50,
		"telegraph": 0.30, "shard_reward": 6, "scale": 0.95,
		"desc": "Phantoms briefly fade out while pursuing; they are vulnerable during attacks.",
	},
	"brute": {
		"name": "The Brute", "hp": 130, "dmg": 20, "speed": 52.0, "aggro": 300.0,
		"attack_range": 62.0, "windup": 0.75, "active": 0.20, "recover": 0.90,
		"telegraph": 0.70, "shard_reward": 12, "scale": 1.35,
		"desc": "Massive flesh. Slow steps. One hit can end you.",
	},
	"cultist": {
		"name": "The Cultist", "hp": 38, "dmg": 13, "speed": 66.0, "aggro": 420.0,
		"attack_range": 340.0, "windup": 0.60, "active": 0.20, "recover": 0.85,
		"telegraph": 0.55, "shard_reward": 7, "scale": 1.0, "ranged": true,
		"desc": "Mages retreat at close range and alternate bolts with burning sigils.",
	},
	"abomination": {
		"name": "The Abomination", "hp": 90, "dmg": 16, "speed": 84.0, "aggro": 360.0,
		"attack_range": 54.0, "windup": 0.40, "active": 0.18, "recover": 0.60,
		"telegraph": 0.35, "shard_reward": 10, "scale": 1.15,
		"desc": "A twisted amalgam whose twin ruptures strike in sequence.",
	},
}

const BOSS_IDS := ["executioner", "hollow_knight", "abyssal_beast", "hollow_king", "first_death"]

const BOSSES := {
	"executioner": {
		"name": "THE EXECUTIONER", "hp": 480, "dmg": 22, "speed": 60.0,
		"phases": [{"at": 1.0, "name": "The Sentence"}, {"at": 0.65, "name": "The Hunt"}, {"at": 0.30, "name": "Execution"}],
		"shard_reward": 120, "area": 0, "soul_fragment": true,
		"desc": "Hunchbacked colossus of the catacombs. His axe has passed a thousand necks — yours will sing the same note.",
	},
	"hollow_knight": {
		"name": "THE HOLLOW KNIGHT", "hp": 600, "dmg": 24, "speed": 105.0,
		"phases": [{"at": 1.0, "name": "Fallen Warrior"}, {"at": 0.60, "name": "Mirror of Death"}, {"at": 0.28, "name": "The Reflection"}],
		"shard_reward": 180, "area": 1, "soul_fragment": true,
		"desc": "An echo of a warrior who once made your choices. Now he makes different ones.",
	},
	"abyssal_beast": {
		"name": "THE ABYSSAL BEAST", "hp": 750, "dmg": 26, "speed": 88.0,
		"phases": [{"at": 1.0, "name": "The Predator"}, {"at": 0.62, "name": "The Abyss"}, {"at": 0.28, "name": "Unleashed"}],
		"shard_reward": 240, "area": 2, "soul_fragment": true,
		"desc": "A mountain of bone and hunger that fell from a sky that never existed.",
	},
	"hollow_king": {
		"name": "THE HOLLOW KING", "hp": 950, "dmg": 30, "speed": 96.0,
		"phases": [{"at": 1.0, "name": "The King"}, {"at": 0.70, "name": "The Fallen"}, {"at": 0.42, "name": "The Eternal Throne"}, {"at": 0.18, "name": "Echoes of Eternity"}],
		"shard_reward": 400, "area": 3, "soul_fragment": true,
		"desc": "Sovereign of the dead. He wears a crown of everyone you used to be.",
	},
	"first_death": {
		"name": "THE FIRST DEATH", "hp": 3200, "dmg": 34, "speed": 120.0,
		"phases": [{"at": 1.0, "name": "Origin"}, {"at": 0.60, "name": "Distortion"}, {"at": 0.25, "name": "The Loop"}],
		"shard_reward": 666, "area": 4, "secret": true,
		"desc": "The first soul that ever died here. It has been waiting to meet itself.",
	},
}

# ============ PERMANENT UPGRADES (sanctum, shards) ============
const UPGRADES := {
	"vigor":     {"name": "Vigor", "desc": "+12 maximum health per level.", "max": 5, "cost": 40, "stat": "max_hp", "value": 12},
	"wind":      {"name": "Wind", "desc": "+10 maximum stamina per level.", "max": 5, "cost": 35, "stat": "max_stamina", "value": 10},
	"mind":      {"name": "Mind", "desc": "+12 maximum mana per level (staff spellcasting).", "max": 5, "cost": 40, "stat": "max_mana", "value": 12},
	"might":     {"name": "Might", "desc": "+2 melee damage per level.", "max": 5, "cost": 45, "stat": "damage", "value": 2},
	"ward":      {"name": "Ward", "desc": "+1 defense per level (reduces incoming damage).", "max": 5, "cost": 45, "stat": "defense", "value": 1},
	"bloodwell": {"name": "Bloodwell", "desc": "+8% life steal on kill per level.", "max": 3, "cost": 60, "stat": "lifesteal", "value": 0.08},
	"swift":     {"name": "Swift", "desc": "+4% movement speed per level.", "max": 3, "cost": 50, "stat": "speed", "value": 0.04},
	"echo_mind": {"name": "Echo Mind", "desc": "+10% echo damage per level.", "max": 5, "cost": 55, "stat": "echo_dmg", "value": 0.10},
	"echo_body": {"name": "Echo Body", "desc": "Echoes have +25 maximum life per level.", "max": 4, "cost": 50, "stat": "echo_hp", "value": 25},
	"echo_time": {"name": "Echo Time", "desc": "-4% ability cooldown per level.", "max": 4, "cost": 65, "stat": "cd_reduce", "value": 0.04},
	"soul_bonus":{"name": "Soul Harvest", "desc": "+15% shards gained per level.", "max": 4, "cost": 55, "stat": "shard_gain", "value": 0.15},
}

# ============ RUN UPGRADES (20+, found during run) ============
const RUN_UPGRADES := {
	"sharp_edge":    {"name": "Whetstone", "desc": "+15% weapon damage.", "icon": "blade", "mods": {"dmg_mult": 0.15}},
	"keen_eye":      {"name": "Keen Eye", "desc": "+10% critical chance.", "icon": "eye", "mods": {"crit": 0.10}},
	"executioner":   {"name": "Executioner's Mark", "desc": "+40% crit damage.", "icon": "skull", "mods": {"crit_dmg": 0.40}},
	"long_arms":     {"name": "Long Arms", "desc": "+15% weapon reach.", "icon": "reach", "mods": {"reach": 0.15}},
	"quick_hands":   {"name": "Quick Hands", "desc": "+12% attack speed.", "icon": "speed", "mods": {"atk_speed": 0.12}},
	"iron_skin":     {"name": "Iron Skin", "desc": "-12% damage taken.", "icon": "shield", "mods": {"defense_mult": 0.12}},
	"second_wind":   {"name": "Second Wind", "desc": "Heal 15 HP on kill.", "icon": "heart", "mods": {"kill_heal": 15}},
	"blood_thirst":  {"name": "Blood Thirst", "desc": "Heal 3% of damage dealt.", "icon": "blood", "mods": {"lifesteal": 0.03}},
	"long_dash":     {"name": "Phantom Step", "desc": "Dodge goes 30% farther.", "icon": "dash", "mods": {"dodge_dist": 0.30}},
	"deep_breath":   {"name": "Deep Breath", "desc": "+25 max stamina.", "icon": "wind", "mods": {"stamina": 25}},
	"vitality":      {"name": "Vitality", "desc": "+30 max health.", "icon": "heart", "mods": {"hp": 30}},
	"stamina_regen": {"name": "Calm Mind", "desc": "+30% stamina regen.", "icon": "wind", "mods": {"stam_regen": 0.30}},
	"cheap_soul":    {"name": "Soul Economy", "desc": "-25% ability stamina or mana cost.", "icon": "soul", "mods": {"ability_cost": -0.25}},
	"echo_power":    {"name": "Resonance", "desc": "+25% echo damage.", "icon": "echo", "mods": {"echo_dmg": 0.25}},
	"echo_speed":    {"name": "Quick Echo", "desc": "Echoes replay 15% faster.", "icon": "echo", "mods": {"echo_speed": 0.15}},
	"echo_tough":    {"name": "Bound Echoes", "desc": "+40 echo max life.", "icon": "echo", "mods": {"echo_hp": 40}},
	"echo_return":   {"name": "Unbreakable", "desc": "Echoes revive 40% faster.", "icon": "echo", "mods": {"echo_revive": 0.40}},
	"boss_hunter":   {"name": "Boss Hunter", "desc": "+25% damage to bosses.", "icon": "skull", "mods": {"boss_dmg": 0.25}},
	"stagger_force": {"name": "Stagger Force", "desc": "+50% stagger damage.", "icon": "shield", "mods": {"stagger": 0.50}},
	"perfect_guard": {"name": "Perfect Dodge", "desc": "Perfect dodges restore 12 stamina.", "icon": "dash", "mods": {"perfect_stam": 12}},
	"soul_shield":   {"name": "Soul Shield", "desc": "Survive one lethal hit per run at 1 HP.", "icon": "shield", "mods": {"cheat_death": 1}, "rare": true},
	"abyss_touch":   {"name": "Abyss Touch", "desc": "Attacks slow enemies by 30%.", "icon": "wave", "mods": {"slow_hit": 0.30}},
	"frost_heart":   {"name": "Frost Heart", "desc": "Perfect dodges freeze nearby foes 1.5s.", "icon": "wind", "mods": {"perfect_freeze": 1.5}, "rare": true},
}

# ============ ARTIFACTS (15+, persistent within run, found) ============
const ARTIFACTS := {
	"echo_shard":     {"name": "Echo Shard", "desc": "Echoes deal +30% damage.", "icon": "echo", "mods": {"echo_dmg": 0.30}},
	"twin_soul":      {"name": "Twin Soul", "desc": "Echoes replay 20% faster.", "icon": "echo", "mods": {"echo_speed": 0.20}},
	"grave_call":     {"name": "Grave Call", "desc": "+1 max active echoes.", "icon": "echo", "mods": {"max_echoes": 1}},
	"bone_pact":      {"name": "Bone Pact", "desc": "On kill, all echoes heal 8 HP.", "icon": "bone", "mods": {"echo_kill_heal": 8}},
	"chorus":         {"name": "Chorus of the Dead", "desc": "+15% damage per active echo (max 5).", "icon": "echo", "mods": {"echo_stack_dmg": 0.15}},
	"last_rite":      {"name": "Last Rite", "desc": "On death, survive at 1 HP once per run.", "icon": "skull", "mods": {"cheat_death": 1}},
	"crown_fragment": {"name": "Crown Fragment", "desc": "+20% damage while below 35% HP.", "icon": "skull", "mods": {"low_hp_dmg": 0.20}},
	"bloodstone":     {"name": "Bloodstone", "desc": "+5% lifesteal.", "icon": "blood", "mods": {"lifesteal": 0.05}},
	"swift_boots":    {"name": "Gravewind Boots", "desc": "+10% move speed.", "icon": "speed", "mods": {"speed": 0.10}},
	"iron_heart":     {"name": "Iron Heart", "desc": "+2 defense.", "icon": "shield", "mods": {"defense": 2}},
	"vampire_fang":   {"name": "Vampire Fang", "desc": "Heal 4 HP on kill.", "icon": "blood", "mods": {"kill_heal": 4}},
	"clarity":        {"name": "Clarity", "desc": "-20% ability cooldowns.", "icon": "soul", "mods": {"cd_reduce": 0.20}},
	"stamina_idol":   {"name": "Stamina Idol", "desc": "+30 stamina and +20% regen.", "icon": "wind", "mods": {"stamina": 30, "stam_regen": 0.20}},
	"slayer_eye":     {"name": "Slayer's Eye", "desc": "+15% crit chance, +25% crit damage.", "icon": "eye", "mods": {"crit": 0.15, "crit_dmg": 0.25}},
	"abyssal_lantern":{"name": "Abyssal Lantern", "desc": "Abilities cost 30% less stamina or mana.", "icon": "soul", "mods": {"ability_cost": -0.30}},
	"kings_bane":     {"name": "King's Bane", "desc": "+30% damage to bosses.", "icon": "skull", "mods": {"boss_dmg": 0.30}},
	"echo_magnet":    {"name": "Echo Magnet", "desc": "Echoes revive 50% faster and have +30 HP.", "icon": "echo", "mods": {"echo_revive": 0.50, "echo_hp": 30}},
}

# ============ CURSES (risk/reward altars) ============
const CURSES := {
	"wrath":      {"name": "Wrath of the Dead", "desc": "+35% damage, -25 max HP.", "mods": {"dmg_mult": 0.35, "hp": -25}},
	"glass":      {"name": "Glass Soul", "desc": "+60% crit damage, -30% max HP.", "mods": {"crit_dmg": 0.60, "hp_mult": -0.30}},
	"haste":      {"name": "Burning Blood", "desc": "+25% attack speed, -20% stamina regen.", "mods": {"atk_speed": 0.25, "stam_regen": -0.20}},
	"echo_curse": {"name": "Chorus Curse", "desc": "+50% echo damage, -2 defense.", "mods": {"echo_dmg": 0.50, "defense": -2}},
	"swiftness":  {"name": "Restless Legs", "desc": "+20% move speed, -15 max stamina.", "mods": {"speed": 0.20, "stamina": -15}},
	"greed":      {"name": "Grave Greed", "desc": "+50% shards, enemies have +15% HP.", "mods": {"shard_gain": 0.50, "enemy_hp_mult": 0.15}},
}

# ============ ACHIEVEMENTS ============
const ACHIEVEMENTS := {
	"first_death":   {"name": "You Died", "desc": "Die for the first time."},
	"first_echo":    {"name": "Echo", "desc": "Create your first Echo."},
	"five_echoes":   {"name": "Army of the Past", "desc": "Have 5 active Echoes in one room."},
	"executioner":   {"name": "Sentence Served", "desc": "Defeat The Executioner."},
	"hollow_knight": {"name": "Mirror Broken", "desc": "Defeat The Hollow Knight."},
	"abyssal_beast": {"name": "Deep Hunter", "desc": "Defeat The Abyssal Beast."},
	"hollow_king":   {"name": "Throne Empty", "desc": "Defeat The Hollow King."},
	"all_bosses":    {"name": "Death's End", "desc": "Defeat all four main bosses."},
	"no_damage":     {"name": "Untouchable", "desc": "Defeat a boss without taking damage."},
	"echo_kill":     {"name": "Borrowed Victory", "desc": "Land the killing blow on a boss with an Echo."},
	"secret_room":   {"name": "Hidden Passage", "desc": "Discover a secret room."},
	"all_artifacts": {"name": "Relic Hunter", "desc": "Find every artifact."},
	"first_death_boss": {"name": "The Origin", "desc": "Defeat The First Death."},
	"kill_100":      {"name": "Harvest", "desc": "Slay 100 enemies."},
	"kill_500":      {"name": "Reaper", "desc": "Slay 500 enemies."},
	"win_no_echo":   {"name": "Lone Wolf", "desc": "Defeat a boss without any active Echoes."},
	"ending_origins": {"name": "Echoes of Eternity", "desc": "See the secret ending."},
}

# ============ STORY / DIALOGUE ============
const INTRO_TEXT := [
	"You wake on cold stone. The air tastes of ash and old grief.",
	"Death was supposed to be an ending. Here, it is only a door.",
	"Something follows you — reflections of who you were before.",
	"They remember every step you took. Every mistake.",
	"You do not remember your name. But they do.",
]

const NPC_LINES := {
	"keeper": [
		"Another one arrives, still warm. I am the Keeper of Souls.",
		"Your echoes... they fight beside you? Then death has made you an army.",
		"Spend your shards, wanderer. Even ghosts must be armed.",
		"The King waits in the Citadel. He remembers you — all of you.",
	],
	"merchant": [
		"Fresh relics, plucked from fresher corpses. Take a look.",
		"Everything has a price. Except death. Death is free here.",
		"Artifacts remember their owners. Choose one that remembers kindly.",
	],
	"smith": [
		"My forge burns with soul-fire. Bring me shards, I bring you ruin.",
		"A blade is a promise. Yours is chipped — let me make it honest.",
		"Your echoes hit harder when your steel sings louder.",
	],
	"wanderer": [
		"I have walked this place longer than the stones remember.",
		"First Death was not a person. It was the first time anyone let go.",
		"The King fears your echoes — he cannot kill what has already died.",
		"Every cycle, you come back. Every cycle, they remember more.",
	],
}

const BOSS_INTROS := {
	"executioner": "THE EXECUTIONER\n\"Another sentence to carry out.\"",
	"hollow_knight": "THE HOLLOW KNIGHT\n\"You would strike your own reflection?\"",
	"abyssal_beast": "THE ABYSSAL BEAST\n\"It hungers for what you left behind.\"",
	"hollow_king": "THE HOLLOW KING\n\"Return my crown, my many selves.\"",
	"first_death": "THE FIRST DEATH\n\"At last — someone else who remembers dying.\"",
}

const ENDINGS = {
	"throne": {
		"title": "ENDING: THE EMPTY THRONE",
		"text": "The Hollow King falls, and the crown clatters on stones that remember every king.\nYou take the throne — not to rule, but to hold the door shut.\nYour echoes stand vigil around you, replaying their endless watch.\nThe dead will sleep. You will not. But you are not alone.",
	},
	"release": {
		"title": "ENDING: RELEASE",
		"text": "You offer the King not a blade but an ending — the one he was denied.\nHis crown dissolves into motes of light. The echoes you gathered bow once, then fade.\nFor the first time, the world is silent.\nYou walk toward the pale horizon, and this time, you do not look back.",
	},
	"origins": {
		"title": "ENDING: ECHOES OF ETERNITY",
		"text": "The First Death shatters, and truth floods in:\nyou were the first to die here — the seed from which every echo grew.\nThe King was your first echo, and he forgot.\nNow you remember everything, and the cycle begins again — willingly.\nYOU DIED. BUT YOUR PAST SELVES ARE STILL FIGHTING.",
	},
}

# ============ AREA / ROOM DEFINITIONS ============
const AREAS := [
	{"id": "catacombs", "name": "THE CURSED CATACOMBS", "theme": "catacombs", "tint": Color(0.55, 0.5, 0.62)},
	{"id": "temple", "name": "THE FORGOTTEN TEMPLE", "theme": "temple", "tint": Color(0.5, 0.62, 0.6)},
	{"id": "abyss", "name": "THE ABYSS", "theme": "abyss", "tint": Color(0.45, 0.4, 0.68)},
	{"id": "citadel", "name": "THE DEAD CITADEL", "theme": "citadel", "tint": Color(0.6, 0.5, 0.55)},
	{"id": "void", "name": "OUTSIDE OF TIME", "theme": "void", "tint": Color(0.7, 0.68, 0.75)},
]

func weapon(id: String) -> Dictionary:
	return WEAPONS.get(id, WEAPONS["broken_blade"])

func enemy(id: String) -> Dictionary:
	return ENEMIES.get(id, ENEMIES["lost"])

func boss(id: String) -> Dictionary:
	return BOSSES.get(id, BOSSES["executioner"])
