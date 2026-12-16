extends Node
## Game flow. Each fixed arena has a stable room and geometry identifier.
const Player = preload("res://scripts/player/player.gd")
const Ghost = preload("res://scripts/echo/echo_ghost.gd")
const Recorder = preload("res://scripts/echo/echo_recorder.gd")
const Fighter = preload("res://scripts/enemies/fighter.gd")
const Arena = preload("res://scripts/world/arena.gd")
const Loot = preload("res://scripts/loot/loot_data.gd")
const LootDrop = preload("res://scripts/loot/loot_drop.gd")
const THEMES = ["catacombs", "temple", "abyss", "citadel"]
const BOSS_IDS = ["executioner", "hollow_knight", "abyssal_beast", "hollow_king"]
const ENEMY_IDS = ["lost", "hunter", "wraith", "brute", "cultist", "abomination"]
# Only artifacts with implemented effects are included in the loot pool.
const RELIC_POOL = ["echo_shard", "twin_soul", "chorus", "last_rite", "crown_fragment", "bloodstone", "swift_boots", "iron_heart", "vampire_fang", "clarity", "stamina_idol", "slayer_eye", "abyssal_lantern", "kings_bane", "echo_magnet"]
const GEOMETRY = "arena_1280x720_v1"
var world: Node2D
var ui: CanvasLayer
var player
var recorder
var room_index := 0
var finished_recordings := []
var room_cleared := false
var mode := "menu"
var status_label: Label
var tip_label: Label
var boss_label: Label
var stats_label: Label
var panel: Control
var selected_weapon := "broken_blade"
var ability_choices := ["soul_strike", "phantom_blade", "blood_pact", "abyssal_wave", "soul_drain", "ashen_nova"]
var choice_e := 0
var choice_r := 1
var carry_hp := -1.0
var carry_mana := -1.0
var restoring_cleared := false
var restoring_recording = null
var room_reward := 0
var death_committed := false
var pause_ui: CanvasLayer
var settings_overlay: CanvasLayer
var altar_ui: CanvasLayer
var altar_sprite: Sprite2D
var altar_used := false
var boss_started_with_echoes := false
var restoring_altar_used := false
var hearth: Node2D
var hearth_used := false
var restoring_hearth_used := false
var menu_theme: Theme
var display_font: Font
var sigil_font: Font
var body_font: Font
var hud_language := ""
var combat_hud_node: Control
var experiment_25d: Node
var finale_controller: CanvasLayer
# Room choice is checkpointed before displaying, so quitting cannot reroll it.
var pending_rewards: Array[String] = []
var reward_prompt: Control
var reward_layer: CanvasLayer
var skip_reward_choice := false # opt-in for tests focused on other behavior
var enable_loot := true
var loot_spawn_index := 0
var restoring_loot: Array = []
# Chests are introduced only in the main 2.5D path; old 2D saves remain intact.
var enable_treasure_chests := false
var chest_requires_persistence := true
var chest_opened := false
var restoring_chest_opened := false
var treasure_chest: Node2D
# Explicit provenance preserves old room-11 checkpoints in the 2D route.
var checkpoint_presentation := "2d"
var inventory_layer: CanvasLayer
# Optional presentation host for a remote 2D simulation (2.5D test).
var inventory_host: Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not InputMap.has_action("curse_altar"):
		InputMap.add_action("curse_altar")
		var altar_key := InputEventKey.new()
		altar_key.physical_keycode = KEY_C
		InputMap.action_add_event("curse_altar", altar_key)
		var altar_pad := InputEventJoypadButton.new()
		altar_pad.button_index = JOY_BUTTON_DPAD_UP
		InputMap.action_add_event("curse_altar", altar_pad)
	add_to_group("game")
	menu_theme = preload("res://scripts/ui/ui_style.gd").make()
	display_font = load("res://assets/fonts/Cinzel.ttf")
	sigil_font = load("res://assets/fonts/AfterlifeSigil.ttf")
	body_font = load("res://assets/fonts/PixelifySans.ttf")
	ui = CanvasLayer.new()
	add_child(ui)
	show_menu()
	# The nested simulation also instantiates main.tscn; only the visible root
	# may reopen a persisted finale, otherwise an offscreen copy steals input.
	if get_parent() == get_tree().root and _has_restorable_finale():
		_open_saved_finale()

func _has_restorable_finale() -> bool:
	var finale = SaveSys.data.get("finale")
	if not finale is Dictionary or finale.get("version") != 1: return false
	var flow = preload("res://scripts/game/finale_flow.gd")
	if finale.get("phase") == "choice":
		return flow._valid_data(SaveSys.data) and flow._eligible_checkpoint(SaveSys.data)
	return finale.get("phase") == "epilogue" and finale.get("ending") in flow.CHOICES and SaveSys.data.get("run") == null

func _open_saved_finale() -> void:
	if not _has_restorable_finale() or is_instance_valid(finale_controller): return
	mode = "finale_25d"
	ui.visible = false
	finale_controller = preload("res://scripts/game/finale_controller_25d.gd").new()
	finale_controller.closed.connect(_close_saved_finale)
	add_child(finale_controller)
	AudioMgr.play_music("ending")

func _close_saved_finale() -> void:
	if is_instance_valid(finale_controller): finale_controller.queue_free()
	finale_controller = null
	ui.visible = true
	show_menu()
	_guard_menu_return()

func clear_ui() -> void:
	for child in ui.get_children():
		child.queue_free()

func label(text: String, pos: Vector2, size: int = 24) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	if body_font: l.add_theme_font_override("font", body_font)
	l.add_theme_color_override("font_color", Color(0.9, 0.85, 0.77))
	ui.add_child(l)
	return l

func button(text: String, pos: Vector2, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.custom_minimum_size = Vector2(300, 46)
	b.theme = menu_theme
	b.pressed.connect(callback)
	b.focus_entered.connect(func(): AudioMgr.sfx("ui_move", 0.05, -10))
	ui.add_child(b)
	return b

func show_menu() -> void:
	body_font = load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf")
	menu_theme.default_font = body_font
	if mode == "game" or mode == "paused": SaveSys.save_game()
	mode = "menu"
	if is_instance_valid(world): world.queue_free()
	clear_ui()
	var art = preload("res://scripts/ui/menu_art.gd").new()
	art.size = Vector2(1280,720)
	ui.add_child(art)
	var eyebrow := label("A DARK FANTASY ACTION ROGUELITE", Vector2(92,78), 12)
	eyebrow.add_theme_font_override("font", sigil_font)
	eyebrow.add_theme_color_override("font_color", Color("c1aa80"))
	var title := label("AFTERLIFE", Vector2(82,103), 68)
	title.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf") if Settings.language == "ru" else display_font)
	title.add_theme_color_override("font_color", Color("f1e8d8"))
	var subtitle := label("E C H O E S   O F   T H E   D E A D", Vector2(92,190), 13)
	subtitle.add_theme_font_override("font", sigil_font)
	subtitle.add_theme_color_override("font_color", Color("c4ad84"))
	var quote := label(Settings.l("You died. Your past selves still fight.", "Вы погибли. Ваши прошлые воплощения ещё сражаются."), Vector2(92,226), 19)
	quote.add_theme_color_override("font_color", Color("b8b0aa"))
	var can_continue := has_checkpoint()
	var legacy_checkpoint := can_continue and not _is_25d_checkpoint()
	var continue_text := Settings.l("CONTINUE IN 2D  /  LEGACY CHECKPOINT", "ПРОДОЛЖИТЬ СТАРЫЙ ЗАБЕГ В 2D") if legacy_checkpoint else Settings.l("CONTINUE  /  2.5D", "ПРОДОЛЖИТЬ  /  2.5D")
	var cont := button(continue_text, Vector2(92,278), continue_from_menu)
	cont.custom_minimum_size = Vector2(430,42)
	cont.disabled = not can_continue
	var start := button(Settings.l("NEW RUN  /  2.5D", "НОВОЕ ПУТЕШЕСТВИЕ  /  2.5D"), Vector2(92,324), confirm_new_game)
	start.custom_minimum_size = Vector2(430,42)
	button(Settings.l("SANCTUM   /   PERMANENT UPGRADES", "СВЯТИЛИЩЕ   /   УЛУЧШЕНИЯ"), Vector2(92,370), show_upgrades).custom_minimum_size = Vector2(430,42)
	button(Settings.l("LOADOUT   /   ARMS AND ABILITIES", "СНАРЯЖЕНИЕ   /   СПОСОБНОСТИ"), Vector2(92,416), show_loadout).custom_minimum_size = Vector2(430,42)
	button(Settings.l("SETTINGS   /   AUDIO, VIDEO, CONTROLS", "НАСТРОЙКИ   /   ЗВУК И УПРАВЛЕНИЕ"), Vector2(92,462), show_settings).custom_minimum_size = Vector2(430,42)
	button(Settings.l("THE BOOK   /   STATS AND ACHIEVEMENTS", "КНИГА   /   СТАТИСТИКА"), Vector2(92,508), show_stats).custom_minimum_size = Vector2(430,42)
	button(Settings.l("EXIT", "ВЫХОД"), Vector2(92,554), func(): get_tree().quit()).custom_minimum_size = Vector2(430,42)
	var experiment := button(Settings.l("2.5D  /  TEST ARENA", "2.5D  /  ТЕСТОВАЯ АРЕНА"), Vector2(855,515), open_experimental_25d)
	experiment.custom_minimum_size = Vector2(330,48)
	var boss_experiment := button(Settings.l("2.5D  /  EXECUTIONER TEST", "2.5D  /  ИСПЫТАНИЕ ПАЛАЧА"), Vector2(855,570), open_experimental_25d_boss)
	boss_experiment.custom_minimum_size = Vector2(330,48)
	var beast_experiment := button(Settings.l("2.5D  /  BEAST TEST", "2.5D  /  ИСПЫТАНИЕ ЗВЕРЯ"), Vector2(855,625), open_experimental_25d_beast)
	beast_experiment.custom_minimum_size = Vector2(330,48)
	var footer := label("EVERY DEATH LEAVES A SHADOW", Vector2(92,631), 12)
	footer.add_theme_font_override("font", sigil_font)
	footer.add_theme_color_override("font_color", Color("b4a789"))
	var version := label("WORK IN PROGRESS", Vector2(1030,690), 12)
	version.add_theme_font_override("font", sigil_font)
	version.add_theme_color_override("font_color", Color(0.74,0.70,0.62,0.65))
	if can_continue: cont.grab_focus()
	else: start.grab_focus()
	AudioMgr.play_music("menu")

func continue_from_menu() -> void:
	if not has_checkpoint(): return
	# Older checkpoints beyond the currently ported rooms remain accessible
	# through their original 2D presentation rather than being overwritten.
	if _is_25d_checkpoint():
		_open_main_25d(true)
	else:
		continue_game()

func _is_25d_checkpoint() -> bool:
	if not has_checkpoint(): return false
	var run: Dictionary = SaveSys.data.run
	var index := int(run.get("room_index",-1))
	return index in range(11) or (index == 11 and run.get("presentation", "") == "2.5d")

func start_main_25d() -> void:
	_open_main_25d(false)

func _open_main_25d(resume: bool) -> void:
	if mode not in ["menu", "confirm"] or is_instance_valid(experiment_25d): return
	if resume and not _is_25d_checkpoint(): return
	mode = "main_25d"
	ui.visible = false
	experiment_25d = preload("res://scripts/experimental/arena_25d.gd").new()
	experiment_25d.persistent_run = true
	experiment_25d.resume_checkpoint = resume
	experiment_25d.start_weapon = selected_weapon
	experiment_25d.start_ability_e = ability_choices[choice_e]
	experiment_25d.start_ability_r = ability_choices[choice_r]
	experiment_25d.closed.connect(close_experimental_25d)
	experiment_25d.finale_ready.connect(_on_persistent_finale_ready)
	add_child(experiment_25d)

func _on_persistent_finale_ready() -> void:
	# Deferred because the signal may be emitted in the arena input callback.
	call_deferred("_enter_prepared_finale")

func _enter_prepared_finale() -> void:
	if mode != "main_25d" or not is_instance_valid(experiment_25d) or not _has_restorable_finale(): return
	if not experiment_25d.persistent_run or not experiment_25d.finale_transitioning: return
	remove_child(experiment_25d)
	experiment_25d.queue_free()
	experiment_25d = null
	_open_saved_finale()

func open_experimental_25d() -> void:
	_open_experimental_room(false)

func open_experimental_25d_boss() -> void:
	_open_experimental_room(true)

func open_experimental_25d_beast() -> void:
	_open_experimental_room(true,8)

func _open_experimental_room(boss_test: bool, boss_room_index := 2) -> void:
	if mode != "menu" or is_instance_valid(experiment_25d): return
	mode = "experimental_25d"
	ui.visible = false
	experiment_25d = preload("res://scripts/experimental/arena_25d.gd").new()
	experiment_25d.boss_test = boss_test
	experiment_25d.boss_room_index = boss_room_index
	experiment_25d.closed.connect(close_experimental_25d)
	add_child(experiment_25d)

func close_experimental_25d() -> void:
	if is_instance_valid(experiment_25d):
		remove_child(experiment_25d) # _exit_tree restores the sandbox before menu rebuild
		experiment_25d.queue_free()
	experiment_25d = null
	ui.visible = true
	show_menu()
	_guard_menu_return()

func _guard_menu_return() -> void:
	# Combat/confirmation input must not activate the freshly focused menu.
	var old = get_node_or_null("MenuReturnGuard")
	if is_instance_valid(old):
		remove_child(old)
		old.queue_free()
	var guard = preload("res://scripts/ui/menu_return_guard.gd").new()
	guard.name = "MenuReturnGuard"
	guard.host = self
	add_child(guard)

func show_stats() -> void:
	mode = "stats"
	clear_ui()
	label("THE BOOK OF THE DEAD", Vector2(75,45), 36)
	var st: Dictionary = SaveSys.stats()
	label("Runs: %d    Deaths: %d    Victories: %d    Kills: %d    Bosses: %d\nMax echoes: %d    Echo hits: %d    Shards earned: %d" % [int(st.get("runs",0)), int(st.get("deaths",0)), int(st.get("wins",0)), int(st.get("kills",0)), int(st.get("bosses_killed",0)), int(st.get("max_echoes",0)), int(st.get("echo_hits",0)), int(SaveSys.meta().get("total_shards_earned",0))], Vector2(75,110), 19)
	var keys: Array = DB.ACHIEVEMENTS.keys()
	for i in range(keys.size()):
		var id: String = keys[i]
		var unlocked: bool = SaveSys.meta()["achievements"].has(id)
		var x := 75.0 + (i / 9) * 590.0
		var y := 215.0 + (i % 9) * 42.0
		label(("✓  " if unlocked else "·  ") + DB.ACHIEVEMENTS[id]["name"] + ("" if unlocked else "  — locked"), Vector2(x,y), 17)
	button("BACK", Vector2(75,625), show_menu)

func confirm_new_game() -> void:
	if not has_checkpoint():
		start_main_25d()
		return
	mode = "confirm"
	clear_ui()
	label("ABANDON CURRENT RUN?", Vector2(300,200), 36)
	label("The current room checkpoint will be replaced. Permanent progress remains.", Vector2(260,270), 18)
	button(Settings.l("START NEW RUN  /  2.5D", "НОВОЕ ПУТЕШЕСТВИЕ  /  2.5D"), Vector2(490,350), start_main_25d)
	button("CANCEL", Vector2(490,410), show_menu)

func show_upgrades() -> void:
	mode = "upgrades"
	clear_ui()
	label("SANCTUM  /  SOUL FORGE", Vector2(70,40), 36)
	label("SHARDS: %d — upgrades persist after death" % GameState.shards(), Vector2(70,90), 20)
	var ids := ["vigor", "wind", "mind", "might", "ward", "bloodwell", "swift", "echo_mind", "echo_body", "echo_time", "soul_bonus"]
	for i in range(ids.size()):
		var id: String = ids[i]
		var data: Dictionary = DB.UPGRADES[id]
		var x := 70.0 + (i / 6) * 590.0
		var y := 145.0 + (i % 6) * 82.0
		var ru_upgrades := {"vigor":["ЖИВУЧЕСТЬ","+12 к максимуму здоровья за уровень."],"wind":["ВЫНОСЛИВОСТЬ","+10 к максимуму выносливости за уровень."],"mind":["РАЗУМ","+12 к максимуму маны для заклинаний с посохом."]}
		var upgrade_title: String = str(ru_upgrades[id][0]) if Settings.language == "ru" and ru_upgrades.has(id) else str(data["name"])
		var upgrade_description: String = str(ru_upgrades[id][1]) if Settings.language == "ru" and ru_upgrades.has(id) else str(data["desc"])
		button("%s  [%d/%d]  ·  %d" % [upgrade_title, GameState.upgrade_level(id), data["max"], data["cost"]], Vector2(x,y), func():
			GameState.buy_upgrade(id)
			show_upgrades())
		label(upgrade_description, Vector2(x,y+48), 15)
	button(Settings.l("SKILL TREE", "ДРЕВО НАВЫКОВ"), Vector2(450,635), show_skill_tree)
	button("BACK", Vector2(70,635), show_menu)

func show_skill_tree() -> void:
	mode = "skills"
	clear_ui()
	var screen = preload("res://scripts/ui/skill_tree_screen.gd").new()
	screen.name = "SkillTreeScreen"
	screen.theme = menu_theme
	screen.on_back = show_upgrades
	ui.add_child(screen)

func _next_available_skill(index: int, other: int) -> int:
	for step in range(1,ability_choices.size()+1):
		var next: int = (index+step) % ability_choices.size()
		if next != other and GameState.ability_available(ability_choices[next]): return next
	return index

func _ability_label(id: String) -> String:
	var names := {"soul_strike":"Удар души", "phantom_blade":"Призрачный клинок", "blood_pact":"Кровавый обет", "abyssal_wave":"Волна бездны", "soul_drain":"Поглощение души", "ashen_nova":"Пепельная вспышка"}
	return str(names.get(id, DB.ABILITIES[id]["name"])) if Settings.language == "ru" else str(DB.ABILITIES[id]["name"])

func show_loadout() -> void:
	mode = "loadout"
	clear_ui()
	label("SANCTUM / LOADOUT", Vector2(65,30), 36)
	label(Settings.l("Choose equipment for the next run. Shadow Dash occupies ability slot 1.", "Выберите снаряжение. Рывок тени занимает ячейку способности 1."), Vector2(65,80), 18)
	var weapons := ["broken_blade", "reaper", "twin_daggers", "abyssal_staff"]
	for i in range(weapons.size()):
		var id: String = weapons[i]
		button(("▶ " if id == selected_weapon else "   ") + DB.WEAPONS[id]["name"], Vector2(65,130+i*65), func():
			selected_weapon = id
			show_loadout())
		label(DB.WEAPONS[id]["desc"], Vector2(395,140+i*65), 15)
	button("2  ·  " + _ability_label(ability_choices[choice_e]), Vector2(65,420), func():
		choice_e = _next_available_skill(choice_e,choice_r)
		show_loadout())
	button("3  ·  " + _ability_label(ability_choices[choice_r]), Vector2(65,480), func():
		choice_r = _next_available_skill(choice_r,choice_e)
		show_loadout())
	label(Settings.l("Click to choose a learned skill. Staff spells use mana; Shadow Dash uses stamina.", "Выберите навык. С посохом заклинания тратят ману, рывок — выносливость."), Vector2(395,435), 16)
	button("BACK", Vector2(65,610), show_menu)

func show_settings() -> void:
	mode = "settings"
	clear_ui()
	var screen = preload("res://scripts/ui/settings_screen.gd").new()
	screen.name = "SettingsScreen"
	screen.theme = menu_theme
	screen.on_back = show_menu
	ui.add_child(screen)

func start_game() -> void:
	pending_rewards.clear()
	restoring_loot.clear()
	SaveSys.data["run"] = null
	death_committed = false
	restoring_cleared = false
	restoring_recording = null
	restoring_altar_used = false
	restoring_hearth_used = false
	restoring_chest_opened = false
	GameState.start_run()
	GameState.weapon_id = selected_weapon
	GameState.base_weapon_id = selected_weapon
	GameState.abilities["e"] = ability_choices[choice_e]
	GameState.abilities["r"] = ability_choices[choice_r]
	GameState.recompute_stats()
	carry_hp = -1.0
	carry_mana = -1.0
	finished_recordings.clear()
	room_index = 0
	mode = "game"
	make_room()

# Checkpoints are saved only at room entry and after the room is cleared.
# Continuing deliberately restarts an uncleared room, rather than pretending
# that exact enemy AI and Echo playback clocks were serialized.
func has_checkpoint() -> bool:
	var run = SaveSys.data.get("run", null)
	if not run is Dictionary: return false
	if int(run.get("version", 0)) != 1 or int(run.get("room_index", -1)) not in range(12): return false
	if not run.get("abilities", null) is Dictionary or not run.get("recordings", null) is Array: return false
	for key in ["upgrades", "artifacts", "curses"]:
		if not run.get(key, []) is Array: return false
	return true

func continue_game() -> void:
	if not has_checkpoint(): return
	var run: Dictionary = SaveSys.data["run"]
	pending_rewards.clear()
	if run.get("cleared", false) and run.get("pending_rewards", []) is Array:
		for id in run.get("pending_rewards", []):
			if id is String and DB.RUN_UPGRADES.has(id) and not id in run.get("upgrades", []) and not id in pending_rewards:
				pending_rewards.append(id)
			if pending_rewards.size() >= 3: break
	room_index = int(run["room_index"])
	carry_hp = maxf(1.0, float(run.get("hp", 100)))
	carry_mana = float(run.get("mana", -1.0))
	if not is_finite(carry_mana): carry_mana = -1.0
	finished_recordings = run["recordings"].duplicate(true)
	GameState.weapon_id = str(run.get("weapon", "broken_blade"))
	if not DB.WEAPONS.has(GameState.weapon_id): GameState.weapon_id = "broken_blade"
	GameState.weapon_level = int(run.get("weapon_level", 0))
	GameState.loot_bag = []
	GameState.equipped_loot_index = -1
	GameState.equipped_weapon_index = -1
	GameState.equipped_armor_index = -1
	GameState.base_weapon_id = str(run.get("base_weapon",GameState.weapon_id))
	if not DB.WEAPONS.has(GameState.base_weapon_id): GameState.base_weapon_id = "broken_blade"
	var raw_bag = run.get("loot_bag", [])
	var saved_equipped := int(run.get("equipped_loot", -1))
	var saved_weapon := int(run.get("equipped_weapon", -1))
	var saved_armor := int(run.get("equipped_armor", -1))
	if raw_bag is Array:
		for i in mini(raw_bag.size(), Loot.CAPACITY):
			if Loot.valid(raw_bag[i]):
				if i == saved_equipped and not Loot.is_weapon(raw_bag[i]) and not Loot.is_armor(raw_bag[i]): GameState.equipped_loot_index = GameState.loot_bag.size()
				if i == saved_weapon and Loot.is_weapon(raw_bag[i]): GameState.equipped_weapon_index = GameState.loot_bag.size()
				if i == saved_armor and Loot.is_armor(raw_bag[i]): GameState.equipped_armor_index = GameState.loot_bag.size()
				GameState.loot_bag.append(raw_bag[i].duplicate(true))
	if GameState.equipped_weapon_index >= 0:
		GameState.weapon_id = GameState.loot_bag[GameState.equipped_weapon_index].weapon
	else:
		GameState.weapon_id = GameState.base_weapon_id
	restoring_loot = run.get("ground_loot", []).duplicate(true) if run.get("cleared", false) and run.get("ground_loot", []) is Array else []
	GameState.abilities = run["abilities"].duplicate(true)
	GameState.run_upgrades = run.get("upgrades", []).duplicate(true)
	GameState.artifacts = run.get("artifacts", []).duplicate(true)
	GameState.curses = run.get("curses", []).duplicate(true)
	GameState.souls = int(run.get("souls", 0))
	GameState.run_seed = int(run.get("seed", 0))
	# Old checkpoints had the standard distribution, regardless of new settings.
	GameState.run_loot_rarity_profile = clampi(int(run.get("loot_rarity_profile",1)),0,2)
	GameState.cheat_death_used = bool(run.get("cheat_death_used", false))
	GameState.in_run = true
	GameState.recompute_stats()
	death_committed = false
	restoring_cleared = bool(run.get("cleared", false))
	restoring_recording = run.get("current_recording", null) if restoring_cleared else null
	restoring_altar_used = bool(run.get("altar_used", false))
	restoring_hearth_used = bool(run.get("hearth_used", false))
	restoring_chest_opened = bool(run.get("chest_opened", false)) if restoring_cleared else false
	mode = "game"
	make_room()

func _checkpoint_snapshot() -> Dictionary:
	return {
		"version": 1, "room_index": room_index, "presentation": checkpoint_presentation, "hp": player.hp, "mana": player.mana,
		"cleared": room_cleared, "altar_used": altar_used, "hearth_used": hearth_used, "chest_opened": chest_opened, "weapon": GameState.weapon_id,
		"weapon_level": GameState.weapon_level, "abilities": GameState.abilities.duplicate(true),
		"upgrades": GameState.run_upgrades.duplicate(true), "artifacts": GameState.artifacts.duplicate(true),
		"curses": GameState.curses.duplicate(true), "souls": GameState.souls,
		"seed": GameState.run_seed, "loot_rarity_profile": GameState.run_loot_rarity_profile, "cheat_death_used": GameState.cheat_death_used,
		"pending_rewards": pending_rewards.duplicate(),
		"loot_bag": GameState.loot_bag.duplicate(true), "equipped_loot": GameState.equipped_loot_index,
		"equipped_weapon": GameState.equipped_weapon_index, "equipped_armor": GameState.equipped_armor_index, "base_weapon": GameState.base_weapon_id,
		"ground_loot": serialize_ground_loot() if room_cleared else [],
		"recordings": finished_recordings.duplicate(true),
		"current_recording": recorder.to_dict() if room_cleared and recorder else null
	}

func write_checkpoint() -> void:
	if mode != "game" or not is_instance_valid(player) or player.dead: return
	# Discovery is checkpointed together with the run; old saves unlock all
	# regions already reached without erasing unrelated story flags.
	var meta: Dictionary = SaveSys.meta()
	if not meta.get("story_flags") is Dictionary: meta["story_flags"] = {}
	preload("res://scripts/game/chronicle_entries.gd").unlock_through(meta.story_flags,room_index)
	SaveSys.data["run"] = _checkpoint_snapshot()
	SaveSys.save_game()

func room_id() -> String:
	return "fixed_room_%02d" % room_index

func make_room() -> void:
	loot_spawn_index = 0
	if is_instance_valid(world):
		world.free()
	clear_ui()
	room_cleared = restoring_cleared
	altar_used = restoring_altar_used
	hearth_used = restoring_hearth_used
	chest_opened = restoring_chest_opened
	restoring_chest_opened = false
	restoring_cleared = false
	restoring_altar_used = false
	restoring_hearth_used = false
	room_reward = 0
	world = Node2D.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	var area := mini(room_index / 3, 3)
	var arena = Arena.new()
	arena.theme = THEMES[area]
	arena.variant = room_index
	world.add_child(arena)
	var scenery = preload("res://scripts/world/environment_details.gd").new()
	scenery.theme = THEMES[area]
	scenery.variant = room_index
	world.add_child(scenery)
	var atmosphere = preload("res://scripts/world/atmosphere.gd").new()
	atmosphere.theme = THEMES[area]
	atmosphere.variant = room_index
	world.add_child(atmosphere)
	hearth = null
	if room_index % 3 == 1:
		hearth = preload("res://scripts/world/echo_hearth.gd").new()
		hearth.position = Vector2(220,540)
		hearth.active = room_cleared
		hearth.used = hearth_used
		world.add_child(hearth)
	altar_sprite = null
	if room_index % 3 == 1:
		altar_sprite = Sprite2D.new()
		altar_sprite.texture = load("res://assets/tiles/altar.png")
		altar_sprite.position = Vector2(1060, 360)
		altar_sprite.scale = Vector2.ONE * 2.5
		world.add_child(altar_sprite)
	treasure_chest = null
	# One curated cache per biome, placed out of the centre and away from shrines.
	if enable_treasure_chests and room_index in [0,3,6,9]:
		treasure_chest = preload("res://scripts/world/treasure_chest.gd").new()
		treasure_chest.position = Vector2(640,570)
		treasure_chest.opened = chest_opened
		world.add_child(treasure_chest)
	player = Player.new()
	world.add_child(player)
	player.died.connect(_commit_death)
	player.global_position = Vector2(220,360)
	if enable_loot and room_cleared:
		for entry in restoring_loot.slice(0, 64):
			if entry is Dictionary and Loot.valid(entry.get("item", {})) and entry.get("pos", []) is Array and entry.pos.size() == 2:
				var pos := Vector2(clampf(float(entry.pos[0]),55,1225),clampf(float(entry.pos[1]),55,665))
				spawn_loot(entry.item, pos, Vector2.ZERO, true)
	restoring_loot.clear()
	if carry_hp >= 0: player.hp = minf(carry_hp, player.max_hp)
	if carry_mana >= 0: player.mana = clampf(carry_mana,0.0,player.max_mana)
	if room_cleared and restoring_recording is Dictionary and restoring_recording.get("room", "") == room_id() and restoring_recording.get("geometry", "") == GEOMETRY:
		recorder = Recorder.from_dict(restoring_recording)
	else:
		recorder = Recorder.new()
		recorder.start(room_id(), GEOMETRY)
		recorder.tick(0.0, player.global_position, player.aim_angle, "idle", Vector2.ZERO)
		if player.visual_armor_id != "": recorder.record_event("armor", {"id":player.visual_armor_id})
	restoring_recording = null
	player.recorder = recorder
	GameState.current_room = room_id()
	var records: Array = SaveSys.get_echoes(room_id()).slice(-5)
	var idx := 0
	for entry in records:
		if idx >= 5: break
		if not entry is Dictionary or entry.get("room", "") != room_id() or entry.get("geometry", "") != GEOMETRY: continue
		if entry.get("s", []).is_empty(): continue
		var ghost = Ghost.new()
		ghost.setup(Recorder.from_dict(entry), idx, Vector2.ZERO, GameState.stats)
		world.add_child(ghost)
		var first: Array = entry["s"][0]
		ghost.global_position = Vector2(first[1], first[2])
		idx += 1
	GameState.active_echo_count = idx
	boss_started_with_echoes = idx > 0
	GameState.record_stat("max_echoes", idx, "max")
	if idx >= 5: GameState.award("five_echoes")
	GameState.boss_no_damage = true
	var boss_room := room_index % 3 == 2
	if boss_room and not room_cleared:
		spawn_enemy(BOSS_IDS[area], Vector2(860,360), true)
		AudioMgr.play_music("boss_" + BOSS_IDS[area])
	elif not room_cleared:
		for i in range(2 + area):
			spawn_enemy(ENEMY_IDS[(i + area * 2 + room_index) % ENEMY_IDS.size()], Vector2(760 + (i%2)*140, 230 + i*90), false)
		AudioMgr.play_music(THEMES[area])
	combat_hud_node = preload("res://scripts/ui/combat_hud.gd").new()
	combat_hud_node.player = player
	ui.add_child(combat_hud_node)
	hud_language = Settings.language
	status_label = label("", Vector2(28, 20), 15)
	stats_label = label("", Vector2(28, 79), 14)
	tip_label = label("", Vector2(28, 675), 18)
	boss_label = label("", Vector2(380, 600), 22)
	write_checkpoint()
	if room_cleared and not pending_rewards.is_empty():
		show_reward_choice()

func spawn_enemy(id: String, pos: Vector2, is_boss: bool) -> void:
	var enemy = Fighter.new()
	enemy.kind = id
	enemy.boss = is_boss
	enemy.loot_ticket = loot_spawn_index
	loot_spawn_index += 1
	enemy.position = pos
	world.add_child(enemy)
	enemy.defeated.connect(_enemy_defeated)

func _enemy_defeated(enemy) -> void:
	if mode != "game" or not is_instance_valid(world) or not world.is_ancestor_of(enemy): return
	if enable_loot and enemy.loot_ticket >= 0:
		var ticket: int = enemy.loot_ticket * 4
		var rarity_profile: Dictionary = preload("res://scripts/loot/loot_balance.gd").profile(GameState.run_loot_rarity_profile)
		var item := Loot.roll(GameState.run_seed, room_index, ticket, enemy.boss, false, rarity_profile)
		if not enemy.boss:
			var drops: Array = []
			if not item.is_empty(): drops.append(item)
			var weapon := Loot.monster_weapon(GameState.run_seed, room_index, enemy.loot_ticket, enemy.kind)
			if not weapon.is_empty(): drops.append(weapon)
			var armor := Loot.monster_armor(GameState.run_seed, room_index, enemy.loot_ticket, enemy.kind)
			if not armor.is_empty(): drops.append(armor)
			if drops.size() == 1: spawn_loot(drops[0], enemy.global_position,Vector2(32 if enemy.loot_ticket % 2 == 0 else -32,18))
			elif drops.size() > 1:
				# Keep every pickup separated even when the enemy dies by an arena edge.
				var center := Vector2(clampf(enemy.global_position.x,97,1183),clampf(enemy.global_position.y,77,643))
				var offsets := [Vector2(-24,0),Vector2(24,0)] if drops.size() == 2 else [Vector2(-42,18),Vector2(0,-18),Vector2(42,18)]
				for i in drops.size(): spawn_loot(drops[i], center, offsets[i])
			if not drops.is_empty(): AudioMgr.loot_drop_cue(drops)
		if enemy.boss:
			if not item.is_empty(): spawn_loot(item, enemy.global_position, Vector2(0,-28))
			# A visible small scatter, not one overlapping pile. The second piece
			# is guaranteed; the third is a normal chance roll.
			var second := Loot.weapon_reward(enemy.kind)
			if second.is_empty(): second = Loot.roll(GameState.run_seed, room_index, ticket + 1, false, true, rarity_profile)
			spawn_loot(second, enemy.global_position, Vector2(-42,22))
			var third := Loot.roll(GameState.run_seed, room_index, ticket + 2, false, false, rarity_profile)
			if not third.is_empty(): spawn_loot(third, enemy.global_position, Vector2(42,22))
			var boss_drops: Array = [second]
			if not item.is_empty(): boss_drops.append(item)
			if not third.is_empty(): boss_drops.append(third)
			AudioMgr.loot_drop_cue(boss_drops)
	if enemy.boss:
		# A defeated boss cannot leave its reflected Echo or hostile bolts
		# attacking behind the reward modal / after the room is cleared.
		for mirror in get_tree().get_nodes_in_group("hostile_echoes"):
			if is_instance_valid(mirror) and world.is_ancestor_of(mirror): mirror._finish()
		for node in world.get_children():
			if node.get_script() == preload("res://scripts/player/soul_bolt.gd") and not node.from_player:
				node.queue_free()
		GameState.record_stat("bosses_killed", 1)
		GameState.award(enemy.kind)
		if GameState.boss_no_damage: GameState.award("no_damage")
		if not boss_started_with_echoes: GameState.award("win_no_echo")
		var achievements: Dictionary = SaveSys.meta()["achievements"]
		var all_bosses := true
		for id in BOSS_IDS:
			if not achievements.has(id): all_bosses = false
		if all_bosses: GameState.award("all_bosses")
	var count := int(SaveSys.stats().get("kills", 0))
	if count >= 100: GameState.award("kill_100")
	if count >= 500: GameState.award("kill_500")
	if is_instance_valid(player) and not player.dead:
		var heal: float = float(GameState.stats.get("kill_heal", 0.0))
		if heal > 0.0: player._heal(heal)
	var data: Dictionary = DB.BOSSES[enemy.kind] if enemy.boss else DB.ENEMIES[enemy.kind]
	room_reward += int(data["shard_reward"])
	call_deferred("check_clear")

func spawn_loot(item: Dictionary, at: Vector2, scatter := Vector2.ZERO, restored := false) -> Node2D:
	if not Loot.valid(item): return null
	var drop = LootDrop.new()
	drop.item = item.duplicate(true)
	drop.restored = restored
	var target: Vector2 = at + scatter
	drop.position = Vector2(clampf(target.x,55,1225), clampf(target.y,55,665))
	drop.burst = at - drop.position
	world.add_child(drop)
	return drop

func serialize_ground_loot() -> Array:
	var out: Array = []
	if not is_instance_valid(world): return out
	for node in world.get_children():
		if node.get_script() == LootDrop and not node.is_queued_for_deletion() and Loot.valid(node.item):
			out.append({"item": node.item.duplicate(true), "pos":[node.position.x,node.position.y]})
	return out

func chest_nearby() -> bool:
	return enable_treasure_chests and room_cleared and pending_rewards.is_empty() and is_instance_valid(treasure_chest) and not chest_opened and is_instance_valid(player) and not player.dead and player.global_position.distance_to(treasure_chest.global_position) <= 75.0

func open_treasure_chest() -> String:
	if mode != "game" or not enable_loot or not chest_nearby(): return "unavailable"
	# Independent deterministic stream, respects configured rarity distribution.
	var item := Loot.chest_reward(GameState.run_seed,room_index,preload("res://scripts/loot/loot_balance.gd").profile(GameState.run_loot_rarity_profile))
	if not Loot.valid(item): return "unavailable"
	chest_opened = true
	treasure_chest.opened = true
	treasure_chest.queue_redraw()
	var drop = spawn_loot(item,treasure_chest.global_position,Vector2(0,35))
	if not is_instance_valid(drop):
		chest_opened = false
		treasure_chest.opened = false
		return "unavailable"
	drop.visual_delay = 0.25
	drop.pickup_delay = 0.25
	if chest_requires_persistence:
		# Open state and unclaimed ground reward must commit as one snapshot.
		var candidate: Dictionary = SaveSys.data.duplicate(true)
		candidate["run"] = _checkpoint_snapshot()
		var status: String = preload("res://scripts/game/finale_save_transaction.gd").persist(SaveSys,candidate)
		if status != "ok":
			drop.free()
			chest_opened = false
			treasure_chest.opened = false
			treasure_chest.queue_redraw()
			if status == "uncertain":
				SaveSys.writes_suspended = true
				process_mode = Node.PROCESS_MODE_DISABLED
			return status
	AudioMgr.sfx("chest_open",0.0,-6)
	return "ok"

func nearest_loot():
	if not enable_loot or not is_instance_valid(world) or not is_instance_valid(player): return null
	var best = null
	var best_dist := 70.0
	for node in world.get_children():
		if node.get_script() != LootDrop or node.is_queued_for_deletion() or node.elapsed < node.pickup_delay: continue
		var d: float = node.global_position.distance_to(player.global_position)
		if d < best_dist:
			best = node
			best_dist = d
	return best

func loot_is_emerging_nearby() -> bool:
	if not is_instance_valid(world) or not is_instance_valid(player): return false
	for node in world.get_children():
		if node.get_script() == LootDrop and not node.is_queued_for_deletion() and node.elapsed < node.pickup_delay and node.global_position.distance_to(player.global_position) < 70.0:
			return true
	return false

func pickup_loot(drop) -> bool:
	if mode != "game" or not is_instance_valid(drop) or not world.is_ancestor_of(drop): return false
	if drop.get_script() != LootDrop or drop.is_queued_for_deletion() or not Loot.valid(drop.item) or drop.elapsed < drop.pickup_delay: return false
	if player.global_position.distance_to(drop.global_position) >= 70.0: return false
	if GameState.loot_bag.size() >= Loot.CAPACITY: return false
	GameState.loot_bag.append(drop.item.duplicate(true))
	drop.queue_free()
	AudioMgr.sfx("level_up", 0.1, -8)
	# Uncleared-room checkpoints intentionally roll back to room entry.
	if room_cleared: write_checkpoint()
	return true

func show_inventory() -> void:
	if mode != "game" or player.dead or not pending_rewards.is_empty(): return
	mode = "inventory"
	inventory_layer = CanvasLayer.new()
	inventory_layer.layer = 50 if is_instance_valid(inventory_host) else 21
	inventory_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	if is_instance_valid(inventory_host): inventory_host.add_child(inventory_layer)
	else: add_child(inventory_layer)
	var screen = preload("res://scripts/ui/loot_inventory.gd").new()
	screen.equip_requested.connect(equip_loot)
	screen.discard_requested.connect(discard_loot)
	screen.close_requested.connect(close_inventory)
	inventory_layer.add_child(screen)
	get_tree().paused = true

func _refresh_equipment() -> void:
	var old_armor: String = player.visual_armor_id
	GameState.recompute_stats()
	player._refresh_stats()
	if old_armor != player.visual_armor_id and recorder:
		recorder.record_event("armor", {"id":player.visual_armor_id})
	player.hp = minf(player.hp, player.max_hp)
	player.stamina = minf(player.stamina, player.max_stamina)
	player.mana = minf(player.mana, player.max_mana)
	for echo in get_tree().get_nodes_in_group("echoes"):
		if world.is_ancestor_of(echo): echo.refresh_stats(GameState.stats)

func equip_loot(index: int) -> void:
	if mode != "inventory" or index < 0 or index >= GameState.loot_bag.size(): return
	var item: Dictionary = GameState.loot_bag[index]
	if Loot.is_weapon(item):
		# Avoid changing weapons halfway through a recorded windup or dodge.
		if player.attacking or player.dodging or player.state == player.S.CAST or player.state == player.S.HURT or player.state == player.S.PARRY: return
		GameState.equipped_weapon_index = -1 if GameState.equipped_weapon_index == index else index
		GameState.weapon_id = GameState.base_weapon_id if GameState.equipped_weapon_index < 0 else item.weapon
	elif Loot.is_armor(item):
		GameState.equipped_armor_index = -1 if GameState.equipped_armor_index == index else index
	else:
		GameState.equipped_loot_index = -1 if GameState.equipped_loot_index == index else index
	_refresh_equipment()

func discard_loot(index: int) -> void:
	if mode != "inventory" or index < 0 or index >= GameState.loot_bag.size(): return
	if index == GameState.equipped_weapon_index and (player.attacking or player.dodging or player.state == player.S.CAST or player.state == player.S.HURT or player.state == player.S.PARRY): return
	if GameState.equipped_loot_index == index: GameState.equipped_loot_index = -1
	elif GameState.equipped_loot_index > index: GameState.equipped_loot_index -= 1
	if GameState.equipped_armor_index == index: GameState.equipped_armor_index = -1
	elif GameState.equipped_armor_index > index: GameState.equipped_armor_index -= 1
	if GameState.equipped_weapon_index == index:
		GameState.equipped_weapon_index = -1
		GameState.weapon_id = GameState.base_weapon_id
	elif GameState.equipped_weapon_index > index: GameState.equipped_weapon_index -= 1
	GameState.loot_bag.remove_at(index)
	_refresh_equipment()

func close_inventory() -> void:
	if mode != "inventory": return
	get_tree().paused = false
	if is_instance_valid(inventory_layer): inventory_layer.queue_free()
	mode = "game"
	if room_cleared: write_checkpoint()

func check_clear() -> void:
	# A deferred enemy-defeated callback may arrive after the experimental
	# viewport has been detached during exit; never touch a null SceneTree.
	if not is_inside_tree() or room_cleared or mode != "game": return
	for enemy in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses"):
		if not enemy.dead: return
	room_cleared = true
	if is_instance_valid(hearth): hearth.active = true
	GameState.add_souls(room_reward, false)
	room_reward = 0
	pending_rewards = roll_room_rewards()
	if room_index % 3 == 2:
		var options := []
		for id in RELIC_POOL:
			if not GameState.artifacts.has(id): options.append(id)
		if not options.is_empty():
			var chosen: String = options[posmod(GameState.run_seed + room_index * 71, options.size())]
			GameState.add_artifact(chosen, false)
	if room_index == 2:
		GameState.unlock_ability("soul_strike", false)
	elif room_index == 5:
		GameState.unlock_ability("phantom_blade", false)
	elif room_index == 8:
		GameState.weapon_level += 1
		GameState.recompute_stats()
	player._refresh_stats()
	player._heal(18)
	write_checkpoint()
	if skip_reward_choice and not pending_rewards.is_empty():
		choose_room_reward(pending_rewards[0])
	elif not pending_rewards.is_empty():
		show_reward_choice()
	AudioMgr.sfx("level_up")

# Stable per-run choices, independent of frame rate or other random calls.
func roll_room_rewards() -> Array[String]:
	var candidates: Array[String] = []
	for id in DB.RUN_UPGRADES:
		if not GameState.run_upgrades.has(id): candidates.append(id)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(GameState.run_seed) + (room_index + 1) * 104729
	for i in range(candidates.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: String = candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = tmp
	return candidates.slice(0, mini(3, candidates.size()))

const REWARD_RU := {
	"sharp_edge":["ТОЧИЛЬНЫЙ КАМЕНЬ", "+15% к урону оружия"], "keen_eye":["МЕТКИЙ ВЗГЛЯД", "+10% к шансу критического удара"],
	"executioner":["МЕТКА ПАЛАЧА", "+40% к урону критического удара"], "long_arms":["ДЛИННАЯ РУКА", "+15% к дальности оружия"],
	"quick_hands":["БЫСТРЫЕ РУКИ", "+12% к скорости атаки"], "iron_skin":["ЖЕЛЕЗНАЯ КОЖА", "Получаемый урон снижен на 12%"],
	"second_wind":["ВТОРОЕ ДЫХАНИЕ", "Восстановление 15 ОЗ за убийство"], "blood_thirst":["ЖАЖДА КРОВИ", "Восстановление 3% нанесённого урона"],
	"long_dash":["ПРИЗРАЧНЫЙ ШАГ", "+30% к дальности уклонения"], "deep_breath":["ГЛУБОКИЙ ВДОХ", "+25 к запасу выносливости"],
	"vitality":["ЖИЗНЕННАЯ СИЛА", "+30 к запасу здоровья"], "stamina_regen":["ЯСНЫЙ РАЗУМ", "+30% к восстановлению выносливости"],
	"cheap_soul":["ЭКОНОМИЯ ДУШ", "Стоимость способностей снижена на 25%"], "echo_power":["РЕЗОНАНС", "+25% к урону эха"],
	"echo_speed":["БЫСТРОЕ ЭХО", "Эхо действует на 15% быстрее"], "echo_tough":["СВЯЗАННОЕ ЭХО", "+40 к здоровью эха"],
	"echo_return":["НЕСЛОМЛЕННЫЕ", "Эхо возвращается на 40% быстрее"], "boss_hunter":["ОХОТНИК НА БОССОВ", "+25% к урону по боссам"],
	"stagger_force":["СОКРУШЕНИЕ", "+50% к силе ошеломления"], "perfect_guard":["ИДЕАЛЬНЫЙ УВОРОТ", "Идеальный уворот восстанавливает 12 выносливости"],
	"soul_shield":["ЩИТ ДУШИ", "Раз за забег переживите смертельный удар с 1 ОЗ"], "abyss_touch":["КАСАНИЕ БЕЗДНЫ", "Атаки замедляют врагов на 30%"],
	"frost_heart":["ЛЕДЯНОЕ СЕРДЦЕ", "Идеальный уворот замораживает врагов на 1,5 с"],
}

func show_reward_choice() -> void:
	if pending_rewards.is_empty() or mode != "game": return
	# Freeze the combat world while the player reads: lingering projectiles must
	# not cause unavoidable damage behind a modal choice. UI remains responsive.
	world.process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(reward_layer): reward_layer.queue_free()
	elif is_instance_valid(reward_prompt): reward_prompt.queue_free()
	reward_layer = null
	reward_prompt = Control.new()
	reward_prompt.name = "RewardChoice"
	reward_prompt.size = Vector2(1280,720)
	reward_prompt.mouse_filter = Control.MOUSE_FILTER_STOP
	if is_instance_valid(inventory_host):
		reward_layer = CanvasLayer.new()
		reward_layer.name = "RewardLayer25D"
		reward_layer.layer = 50
		reward_layer.process_mode = Node.PROCESS_MODE_ALWAYS
		inventory_host.add_child(reward_layer)
		reward_layer.add_child(reward_prompt)
	else:
		ui.add_child(reward_prompt)
	var shade := ColorRect.new()
	shade.color = Color(0.012,0.012,0.025,0.90)
	shade.size = Vector2(1280,720)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reward_prompt.add_child(shade)
	var heading := Label.new()
	heading.text = Settings.l("CHOOSE YOUR REMEMBRANCE", "ВЫБЕРИТЕ ВОСПОМИНАНИЕ")
	heading.position = Vector2(120,115)
	heading.size = Vector2(1040,60)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font", body_font if Settings.language == "ru" else display_font)
	heading.add_theme_font_size_override("font_size", 32)
	reward_prompt.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = Settings.l("One gift endures until the end of this run.", "Один дар сохранится до конца текущего забега.")
	subtitle.position = Vector2(140,180)
	subtitle.size = Vector2(1000,35)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_override("font", body_font)
	subtitle.add_theme_font_size_override("font_size",18)
	reward_prompt.add_child(subtitle)
	for i in pending_rewards.size():
		var id: String = pending_rewards[i]
		var data: Dictionary = DB.RUN_UPGRADES[id]
		var text: Array = REWARD_RU.get(id, [data["name"],data["desc"]]) if Settings.language == "ru" else [data["name"],data["desc"]]
		var x := 100.0 + i * 365.0
		var icon_path := "res://assets/ui/icon_%s.png" % str(data.get("icon", "soul"))
		if ResourceLoader.exists(icon_path):
			var icon := TextureRect.new()
			icon.texture = load(icon_path)
			icon.position = Vector2(x + 151,232)
			icon.size = Vector2(48,48)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			reward_prompt.add_child(icon)
		var card := Button.new()
		card.name = "Reward_" + id
		card.theme = menu_theme
		card.position = Vector2(x,300)
		card.size = Vector2(350,58)
		card.text = text[0]
		card.pressed.connect(choose_room_reward.bind(id))
		reward_prompt.add_child(card)
		var description := Label.new()
		description.text = text[1]
		description.position = Vector2(x + 12,375)
		description.size = Vector2(326,105)
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		description.add_theme_font_override("font", body_font)
		description.add_theme_font_size_override("font_size",18)
		reward_prompt.add_child(description)
		if i == 0: card.grab_focus()

func choose_room_reward(id: String) -> void:
	if mode != "game" or not room_cleared or not pending_rewards.has(id): return
	pending_rewards.clear()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	GameState.add_run_upgrade(id)
	player._refresh_stats()
	for echo in get_tree().get_nodes_in_group("echoes"):
		if world.is_ancestor_of(echo): echo.refresh_stats(GameState.stats)
	if is_instance_valid(reward_layer): reward_layer.queue_free()
	elif is_instance_valid(reward_prompt): reward_prompt.queue_free()
	reward_layer = null
	reward_prompt = null
	write_checkpoint()
	AudioMgr.sfx("level_up")

func _physics_process(delta: float) -> void:
	if mode != "game" or not is_instance_valid(player) or not pending_rewards.is_empty(): return
	if hud_language != Settings.language:
		hud_language = Settings.language
		body_font = load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf")
		menu_theme.default_font = body_font
		for item in [status_label, stats_label, tip_label, boss_label]:
			if is_instance_valid(item): item.add_theme_font_override("font", body_font)
		if is_instance_valid(combat_hud_node): combat_hud_node.ui_font = body_font
	if not player.dead:
		var names := ["idle", "run", "attack", "dodge", "hurt", "death", "cast", "idle"]
		recorder.tick(delta, player.global_position, player.aim_angle, names[player.state], Vector2.ZERO)
	var area_names := [Settings.l("CATACOMBS", "КАТАКОМБЫ"), Settings.l("TEMPLE", "ХРАМ"), Settings.l("ABYSS", "БЕЗДНА"), Settings.l("CITADEL", "ЦИТАДЕЛЬ")]
	status_label.text = Settings.l("%s  ·  ROOM %d / 12  ·  ECHOES %d / 5", "%s  ·  ЗАЛ %d / 12  ·  ЭХО %d / 5") % [area_names[mini(room_index / 3, 3)], room_index + 1, GameState.active_echo_count]
	stats_label.text = Settings.l("HP %d / %d   STAMINA %d / %d   SHARDS %d", "ОЗ %d / %d   ВЫНОСЛ. %d / %d   ОСКОЛКИ %d") % [player.hp, player.max_hp, player.stamina, player.max_stamina, GameState.shards()]
	boss_label.text = ""
	for boss in get_tree().get_nodes_in_group("bosses"):
		if not boss.dead:
			var boss_data: Dictionary = DB.BOSSES[boss.kind]
			var phases: Array = boss_data["phases"]
			var phase_name: String = phases[clampi(boss.phase - 1, 0, phases.size() - 1)]["name"]
			var ru_bosses := {"executioner":"ПАЛАЧ", "hollow_knight":"ПУСТОЙ РЫЦАРЬ", "abyssal_beast":"ЗВЕРЬ БЕЗДНЫ", "hollow_king":"ПУСТОЙ КОРОЛЬ"}
			boss_label.text = ("%s   %d / %d   ·   ФАЗА %d" % [ru_bosses.get(boss.kind,boss_data["name"]), boss.hp,boss.max_hp,boss.phase]) if Settings.language == "ru" else ("%s   %d / %d   ·   %s" % [boss_data["name"], boss.hp, boss.max_hp, phase_name])
			break
	var recent_reward: String = str(GameState.run_upgrades.back()) if not GameState.run_upgrades.is_empty() else ""
	var reward_name: String = DB.RUN_UPGRADES[recent_reward]["name"] if DB.RUN_UPGRADES.has(recent_reward) else "—"
	if Settings.language == "ru" and REWARD_RU.has(recent_reward): reward_name = REWARD_RU[recent_reward][0]
	tip_label.text = Settings.l("ROOM CLEARED  ·  REMEMBRANCE: %s", "ЗАЛ ОЧИЩЕН  ·  ВОСПОМИНАНИЕ: %s") % reward_name if room_cleared else ""
	if is_instance_valid(altar_sprite):
		altar_sprite.modulate = Color(1, 0.58, 0.58, 1) if room_cleared and not altar_used else Color(0.45, 0.45, 0.45, 1)
	if room_cleared and is_instance_valid(hearth) and player.global_position.distance_to(hearth.global_position) <= 90.0:
		tip_label.text = Settings.l("THE ECHO HEARTH IS SPENT", "ОЧАГ ОТГОЛОСКОВ УГАС") if hearth_used else Settings.l("ECHO HEARTH  ·  REST AVAILABLE", "ОЧАГ ОТГОЛОСКОВ  ·  ОТДЫХ ДОСТУПЕН")
	if room_cleared and room_index % 3 == 2 and not GameState.artifacts.is_empty():
		var relic: String = GameState.artifacts.back()
		tip_label.text = Settings.l("RELIC: %s — %s", "РЕЛИКВИЯ: %s — %s") % [DB.ARTIFACTS[relic]["name"], DB.ARTIFACTS[relic]["desc"]]
	var drop = nearest_loot()
	if is_instance_valid(drop):
		var suffix := Settings.l("  ·  BAG FULL", "  ·  СУМКА ПОЛНА") if GameState.loot_bag.size() >= Loot.CAPACITY else ""
		tip_label.text = Loot.item_name(drop.item,Settings.language == "ru") + suffix

func _unhandled_input(event: InputEvent) -> void:
	if mode == "inventory":
		if event.is_action_pressed("pause") or event.is_action_pressed("inventory"):
			close_inventory()
			get_viewport().set_input_as_handled()
		return
	if mode == "altar":
		if event.is_action_pressed("pause"):
			choose_curse("")
			get_viewport().set_input_as_handled()
		return
	if mode == "paused":
		if event.is_action_pressed("pause") or event.is_action_pressed("inventory"):
			if chronicle_is_open(): close_chronicle()
			else: resume_game()
			get_viewport().set_input_as_handled()
		return
	if mode != "game": return
	if event.is_action_pressed("pause"):
		show_pause()
		get_viewport().set_input_as_handled()
	elif not pending_rewards.is_empty():
		return
	elif event.is_action_pressed("inventory"):
		show_inventory()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and is_instance_valid(nearest_loot()):
		pickup_loot(nearest_loot())
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and room_cleared:
		if is_instance_valid(hearth) and player.global_position.distance_to(hearth.global_position) <= 90.0:
			rest_at_hearth()
		else:
			next_room()
	elif event.is_action_pressed("curse_altar"):
		show_curse_altar()

func rest_at_hearth() -> bool:
	if mode != "game" or not room_cleared or hearth_used or not is_instance_valid(hearth): return false
	if not is_instance_valid(player) or player.dead or player.global_position.distance_to(hearth.global_position) > 90.0: return false
	hearth_used = true
	hearth.used = true
	player.hp = player.max_hp
	player.stamina = player.max_stamina
	player.mana = player.max_mana
	player.mana_regen_delay = 0.0
	player.mana_changed.emit(player.mana,player.max_mana)
	player.stam_regen_delay = 0.0
	player.cooldowns.clear()
	player.hp_changed.emit(player.hp, player.max_hp)
	player.stamina_changed.emit(player.stamina, player.max_stamina)
	if recorder: recorder.record_event("interact", {"object": "echo_hearth"})
	AudioMgr.sfx("altar", 0.03, -3)
	write_checkpoint()
	return true

func show_curse_altar() -> void:
	if mode != "game" or not room_cleared or altar_used or not is_instance_valid(altar_sprite): return
	if player.global_position.distance_to(altar_sprite.global_position) > 100.0: return
	mode = "altar"
	altar_ui = CanvasLayer.new()
	altar_ui.layer = 50 if is_instance_valid(inventory_host) else 20
	altar_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	if is_instance_valid(inventory_host): inventory_host.add_child(altar_ui)
	else: add_child(altar_ui)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.025, 0.94)
	shade.size = Vector2(1280,720)
	altar_ui.add_child(shade)
	var title := Label.new()
	title.text = Settings.l("THE CURSED ALTAR", "ПРОКЛЯТЫЙ АЛТАРЬ")
	title.position = Vector2(100,60)
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf") if Settings.language == "ru" else display_font)
	altar_ui.add_child(title)
	var story := Label.new()
	story.text = Settings.l("THE WANDERER: Every gift leaves a scar. Choose one, or walk away.", "СТРАННИК: Каждый дар оставляет шрам. Примите его или уходите.")
	story.position = Vector2(100,120)
	story.add_theme_font_size_override("font_size", 18)
	story.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf") if Settings.language == "ru" else body_font)
	altar_ui.add_child(story)
	var available := []
	var all: Array = DB.CURSES.keys()
	var offset := posmod(GameState.run_seed + room_index * 37, all.size())
	for i in all.size():
		var id: String = all[(offset + i) % all.size()]
		if not GameState.curses.has(id): available.append(id)
	for i in mini(3, available.size()):
		var id: String = available[i]
		var choice := Button.new()
		choice.theme = menu_theme
		if Settings.language == "ru":
			choice.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf"))
			choice.add_theme_font_size_override("font_size", 16)
		var curse_ru := {
			"wrath": "Гнев мёртвых — +35% урона, −25 к максимуму здоровья.",
			"glass": "Стеклянная душа — +60% критического урона, −30% здоровья.",
			"haste": "Горящая кровь — +25% скорости атаки, −20% восстановления выносливости.",
			"echo_curse": "Проклятие хора — +50% урона Echo, −2 защиты.",
			"swiftness": "Неутомимые ноги — +20% скорости движения, −15 выносливости.",
			"greed": "Могильная жадность — +50% осколков, +15% здоровья врагов."
		}
		choice.text = curse_ru.get(id, DB.CURSES[id]["name"]) if Settings.language == "ru" else DB.CURSES[id]["name"] + "    —    " + DB.CURSES[id]["desc"]
		choice.position = Vector2(100,190 + 80 * i)
		choice.custom_minimum_size = Vector2(990,60)
		choice.pressed.connect(func(): choose_curse(id))
		altar_ui.add_child(choice)
		if i == 0: choice.grab_focus()
	var decline := Button.new()
	decline.theme = menu_theme
	if Settings.language == "ru":
		decline.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf"))
		decline.add_theme_font_size_override("font_size", 17)
	decline.text = Settings.l("LEAVE WITHOUT A CURSE", "УЙТИ БЕЗ ПРОКЛЯТИЯ")
	decline.position = Vector2(100,510)
	decline.custom_minimum_size = Vector2(400,55)
	decline.pressed.connect(func(): choose_curse(""))
	altar_ui.add_child(decline)
	get_tree().paused = true

func choose_curse(id: String) -> void:
	if mode != "altar": return
	if id != "" and (not DB.CURSES.has(id) or GameState.curses.has(id)): return
	altar_used = true
	if id != "":
		GameState.add_curse(id)
		player._refresh_stats()
		player.hp = minf(player.hp, player.max_hp)
		player.stamina = minf(player.stamina, player.max_stamina)
		for echo in get_tree().get_nodes_in_group("echoes"):
			echo.dmg_mult = 1.0 + float(GameState.stats.get("echo_dmg", 0.0))
		if recorder: recorder.record_event("interact", {"object": "curse_altar", "choice": id})
		AudioMgr.sfx("altar")
	get_tree().paused = false
	if is_instance_valid(altar_ui): altar_ui.queue_free()
	mode = "game"
	write_checkpoint()

func show_pause() -> void:
	if mode != "game" or player.dead: return
	mode = "paused"
	pause_ui = CanvasLayer.new()
	pause_ui.layer = 60 if is_instance_valid(inventory_host) else 20
	pause_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	if is_instance_valid(inventory_host): inventory_host.add_child(pause_ui)
	else: add_child(pause_ui)
	var shade := ColorRect.new()
	shade.color = Color(0.015,0.012,0.03,0.88)
	shade.size = Vector2(1280,720)
	pause_ui.add_child(shade)
	var title := Label.new()
	title.text = Settings.l("PAUSED  /  CHARACTER", "ПАУЗА  /  ПЕРСОНАЖ")
	title.position = Vector2(100,70)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf") if Settings.language == "ru" else display_font)
	pause_ui.add_child(title)
	var details := Label.new()
	var ability_e := str(GameState.abilities.get("e", ""))
	var ability_r := str(GameState.abilities.get("r", ""))
	var e_name: String = DB.ABILITIES[ability_e]["name"] if DB.ABILITIES.has(ability_e) else "—"
	var r_name: String = DB.ABILITIES[ability_r]["name"] if DB.ABILITIES.has(ability_r) else "—"
	details.text = "Weapon: %s  +%d\nHealth: %d / %d    Stamina: %d / %d\nDamage: %.1f    Defense: %.1f    Critical: %.0f%%\nAbilities: Shadow Dash  /  %s  /  %s\nRun upgrades: %d    Artifacts: %d    Curses: %d\n\nCheckpoint: room %d, %s\nReturning to title restarts this room from the checkpoint." % [DB.weapon(GameState.weapon_id)["name"], GameState.weapon_level, player.hp, player.max_hp, player.stamina, player.max_stamina, GameState.stats["damage"], GameState.stats["defense"], 100.0 * GameState.stats["crit"], e_name, r_name, GameState.run_upgrades.size(), GameState.artifacts.size(), GameState.curses.size(), room_index+1, "cleared" if room_cleared else "uncleared"]
	if Settings.language == "ru":
		details.text = "Оружие: %s  +%d\nЗдоровье: %d / %d    Выносливость: %d / %d\nУрон: %.1f    Защита: %.1f    Критический удар: %.0f%%\nУмения: %s  /  %s\nДары: %d    Реликвии: %d    Проклятия: %d\n\nКонтрольная точка: зал %d, %s\nПри возвращении в меню зал начнётся с контрольной точки." % [DB.weapon(GameState.weapon_id)["name"], GameState.weapon_level, player.hp, player.max_hp, player.stamina, player.max_stamina, GameState.stats["damage"], GameState.stats["defense"], 100.0 * GameState.stats["crit"], e_name, r_name, GameState.run_upgrades.size(), GameState.artifacts.size(), GameState.curses.size(), room_index+1, "очищен" if room_cleared else "не очищен"]
	if player.uses_mana():
		details.text += Settings.l("\nMana: %d / %d", "\nМана: %d / %d") % [player.mana,player.max_mana]
	details.position = Vector2(100,160)
	details.add_theme_font_size_override("font_size", 19)
	details.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf") if Settings.language == "ru" else body_font)
	pause_ui.add_child(details)
	var inventory := Label.new()
	var lines: Array[String] = [Settings.l("RELICS", "РЕЛИКВИИ")]
	for id in GameState.artifacts:
		if DB.ARTIFACTS.has(id): lines.append("• " + DB.ARTIFACTS[id]["name"])
	if GameState.artifacts.is_empty(): lines.append(Settings.l("— none —", "— нет —"))
	lines.append("")
	lines.append(Settings.l("CURSES", "ПРОКЛЯТИЯ"))
	for id in GameState.curses:
		if DB.CURSES.has(id): lines.append("• " + DB.CURSES[id]["name"])
	if GameState.curses.is_empty(): lines.append(Settings.l("— none —", "— нет —"))
	inventory.text = "\n".join(lines)
	inventory.position = Vector2(815,160)
	inventory.add_theme_font_size_override("font_size", 18)
	inventory.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf") if Settings.language == "ru" else body_font)
	pause_ui.add_child(inventory)
	var resume := Button.new()
	resume.name = "ResumeButton"
	resume.text = Settings.l("RESUME", "ПРОДОЛЖИТЬ")
	resume.theme = menu_theme
	resume.position = Vector2(100,500)
	resume.custom_minimum_size = Vector2(260,48)
	resume.pressed.connect(resume_game)
	pause_ui.add_child(resume)
	var settings_button := Button.new()
	settings_button.name = "SettingsButton"
	settings_button.text = Settings.l("SETTINGS", "НАСТРОЙКИ")
	settings_button.position = Vector2(380,500)
	settings_button.custom_minimum_size = Vector2(260,48)
	settings_button.theme = menu_theme
	settings_button.pressed.connect(show_paused_settings)
	pause_ui.add_child(settings_button)
	var chronicle := Button.new()
	chronicle.name = "ChronicleButton"
	chronicle.text = Settings.l("CHRONICLE", "ЛЕТОПИСЬ")
	chronicle.position = Vector2(660,500)
	chronicle.custom_minimum_size = Vector2(260,48)
	chronicle.theme = menu_theme
	chronicle.pressed.connect(show_chronicle)
	pause_ui.add_child(chronicle)
	var title_button := Button.new()
	title_button.name = "TitleButton"
	title_button.text = Settings.l("RETURN TO TITLE (CHECKPOINT)", "В МЕНЮ (КОНТРОЛЬНАЯ ТОЧКА)")
	title_button.theme = menu_theme
	title_button.position = Vector2(100,560)
	title_button.custom_minimum_size = Vector2(260,48)
	if is_instance_valid(inventory_host):
		title_button.pressed.connect(func(): resume_game(); inventory_host.closed.emit())
	else:
		title_button.pressed.connect(func(): resume_game(); show_menu(); _guard_menu_return())
	pause_ui.add_child(title_button)
	get_tree().paused = true
	resume.grab_focus()

func chronicle_is_open() -> bool:
	return is_instance_valid(pause_ui) and is_instance_valid(pause_ui.get_node_or_null("ChronicleScreen"))

func show_chronicle() -> void:
	if mode != "paused" or not is_instance_valid(pause_ui) or chronicle_is_open(): return
	var screen = preload("res://scripts/ui/chronicle_screen.gd").new()
	var stored = SaveSys.meta().get("story_flags",{})
	screen.flags = stored.duplicate(true) if stored is Dictionary else {}
	screen.close_requested.connect(close_chronicle)
	pause_ui.add_child(screen)

func close_chronicle() -> void:
	if not chronicle_is_open(): return
	var screen = pause_ui.get_node("ChronicleScreen")
	pause_ui.remove_child(screen)
	screen.queue_free()
	var button = pause_ui.get_node_or_null("ChronicleButton")
	if button: button.grab_focus()

func show_paused_settings() -> void:
	if mode != "paused": return
	mode = "settings_paused"
	if is_instance_valid(pause_ui): pause_ui.queue_free()
	settings_overlay = CanvasLayer.new()
	settings_overlay.layer = 61 if is_instance_valid(inventory_host) else 21
	settings_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	if is_instance_valid(inventory_host): inventory_host.add_child(settings_overlay)
	else: add_child(settings_overlay)
	var screen = preload("res://scripts/ui/settings_screen.gd").new()
	screen.name = "SettingsScreen"
	screen.theme = menu_theme
	screen.on_back = back_to_pause
	settings_overlay.add_child(screen)

func back_to_pause() -> void:
	if mode != "settings_paused": return
	body_font = load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf")
	menu_theme.default_font = body_font
	if is_instance_valid(settings_overlay): settings_overlay.queue_free()
	get_tree().paused = false
	mode = "game"
	show_pause()

func resume_game() -> void:
	get_tree().paused = false
	if is_instance_valid(pause_ui): pause_ui.queue_free()
	mode = "game"

func next_room() -> void:
	if not room_cleared or not pending_rewards.is_empty(): return
	recorder.finish(player.global_position, player.aim_angle, "idle", Vector2.ZERO)
	finished_recordings.append(recorder.to_dict())
	carry_hp = player.hp
	carry_mana = player.mana
	room_index += 1
	if room_index >= 12:
		GameState.end_run(true)
		mode = "ending"
		world.queue_free()
		clear_ui()
		label("THE HOLLOW KING FALLS", Vector2(330,150), 40)
		label("The crown waits. What will you do with the cycle?", Vector2(365,230), 21)
		button("TAKE THE THRONE", Vector2(490,310), func(): show_ending("throne"))
		button("RELEASE THE DEAD", Vector2(490,370), func(): show_ending("release"))
		AudioMgr.play_music("ending")
	else:
		make_room()

func show_ending(id: String) -> void:
	clear_ui()
	var ending: Dictionary = DB.ENDINGS[id]
	if not SaveSys.meta()["endings"].has(id): SaveSys.meta()["endings"].append(id)
	SaveSys.save_game()
	label(ending["title"], Vector2(190,120), 36)
	label(ending["text"], Vector2(190,230), 20)
	button("RETURN TO TITLE", Vector2(490,510), show_menu)

func _commit_death() -> void:
	if death_committed or mode != "game": return
	death_committed = true
	recorder.finish(player.global_position, player.aim_angle, "death", Vector2.ZERO)
	finished_recordings.append(recorder.to_dict())
	for entry in finished_recordings:
		if entry.get("s", []).size() > 1:
			SaveSys.add_echo(entry["room"], entry, false)
	GameState.end_run(false)
	GameState.award("first_death")
	if SaveSys.echo_count() > 0: GameState.award("first_echo")

func on_player_died() -> void:
	if mode != "game": return
	_commit_death()
	mode = "death"
	clear_ui()
	label("YOU DIED", Vector2(430,235), 70)
	label("YOUR PAST SELF WILL FIGHT BESIDE YOU.", Vector2(380,325), 21)
	button("TRY AGAIN", Vector2(490,390), start_game)
	button("TITLE", Vector2(490,450), show_menu)
