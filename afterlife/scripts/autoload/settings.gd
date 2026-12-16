extends Node
## Settings: audio, video, controls. Stored in user://settings.cfg

const CFG_PATH := "user://settings.cfg"

var music_volume: float = 0.8      # 0..1
var sfx_volume: float = 0.9        # 0..1
var fullscreen: bool = false
var resolution_scale: int = 1       # legacy setting
var resolution_index: int = 0
const RESOLUTIONS := [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080)]
const REBIND_ACTIONS := ["move_up", "move_down", "move_left", "move_right", "attack", "heavy_attack", "dodge", "parry", "ability_q", "ability_e", "ability_r", "interact", "inventory", "curse_altar", "pause"]
const PAD_REBIND_ACTIONS := ["attack", "heavy_attack", "dodge", "parry", "ability_q", "ability_e", "ability_r", "interact", "inventory", "curse_altar", "pause"]
var gamepad_deadzone: float = 0.22
var invert_aim_y := false
var key_bindings := {}
# Primary keyboard or mouse event per action; additional arrows/pad stay intact.
var _installed_keys := {}
var _default_bindings := {}
var pad_bindings := {}
var _installed_pad := {}
var _default_pad := {}
var mouse_sensitivity: float = 1.0
var shake_intensity: float = 1.0    # 0..1.5 camera shake multiplier
var show_damage_numbers: bool = true
var vsync: bool = true
var language := "en" # Russian translation is currently partial.
var blood_enabled := true
# Separate option; blood off always suppresses dismemberment as well.
var dismemberment_enabled := true
# Presentation only; the fixed combat geometry never changes.
var camera_25d_close := true
# Rarity distribution is locked at run start to prevent rerolls on reload.
# 0 = scarce, 1 = standard, 2 = generous. It does not change loot frequency.
var loot_rarity_profile := 1
func gore_visible() -> bool:
	return blood_enabled and dismemberment_enabled

func l(english: String, russian: String) -> String:
	return russian if language == "ru" else english


func _ready() -> void:
	# This action must exist before loading saved bindings, not only after the
	# main scene has entered the tree.
	if not InputMap.has_action("curse_altar"):
		InputMap.add_action("curse_altar")
		var altar_key := InputEventKey.new()
		altar_key.physical_keycode = KEY_C
		InputMap.action_add_event("curse_altar", altar_key)
		var altar_pad := InputEventJoypadButton.new()
		altar_pad.button_index = JOY_BUTTON_DPAD_UP
		InputMap.action_add_event("curse_altar", altar_pad)
	# Register before saved controls are loaded so older settings migrate safely.
	if not InputMap.has_action("parry"):
		InputMap.add_action("parry")
		var parry_key := InputEventKey.new()
		parry_key.physical_keycode = KEY_X
		InputMap.action_add_event("parry",parry_key)
		var parry_pad := InputEventJoypadButton.new()
		parry_pad.button_index = JOY_BUTTON_RIGHT_STICK
		InputMap.action_add_event("parry",parry_pad)
	for action in REBIND_ACTIONS:
		for event in InputMap.action_get_events(action):
			if event is InputEventKey or event is InputEventMouseButton:
				_installed_keys[action] = event
				_default_bindings[action] = event.duplicate()
				break
	for action in PAD_REBIND_ACTIONS:
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				_installed_pad[action] = event
				_default_pad[action] = event.duplicate()
				break
	load_settings()
	apply_video()
	apply_audio()
	apply_control_settings()

func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(CFG_PATH) != OK:
		return
	music_volume = float(cf.get_value("audio", "music_volume", music_volume))
	sfx_volume = float(cf.get_value("audio", "sfx_volume", sfx_volume))
	fullscreen = bool(cf.get_value("video", "fullscreen", fullscreen))
	resolution_scale = int(cf.get_value("video", "resolution_scale", resolution_scale))
	resolution_index = clampi(int(cf.get_value("video", "resolution_index", maxi(resolution_scale - 1, 0))), 0, RESOLUTIONS.size() - 1)
	mouse_sensitivity = float(cf.get_value("controls", "mouse_sensitivity", mouse_sensitivity))
	shake_intensity = float(cf.get_value("video", "shake_intensity", shake_intensity))
	show_damage_numbers = bool(cf.get_value("video", "show_damage_numbers", show_damage_numbers))
	vsync = bool(cf.get_value("video", "vsync", vsync))
	blood_enabled = bool(cf.get_value("video", "blood_enabled", true))
	dismemberment_enabled = bool(cf.get_value("video", "dismemberment_enabled", true))
	camera_25d_close = bool(cf.get_value("video", "camera_25d_close", true))
	loot_rarity_profile = clampi(int(cf.get_value("gameplay", "loot_rarity_profile", 1)),0,2)
	var saved_language := str(cf.get_value("interface", "language", "en"))
	language = saved_language if saved_language in ["en", "ru"] else "en"
	gamepad_deadzone = clampf(float(cf.get_value("controls", "gamepad_deadzone", gamepad_deadzone)), 0.05, 0.5)
	invert_aim_y = bool(cf.get_value("controls", "invert_aim_y", false))
	var saved_bindings = cf.get_value("controls", "key_bindings", {})
	if saved_bindings is Dictionary:
		key_bindings = saved_bindings
	var saved_pad = cf.get_value("controls", "pad_bindings", {})
	if saved_pad is Dictionary: pad_bindings = saved_pad

func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "music_volume", music_volume)
	cf.set_value("audio", "sfx_volume", sfx_volume)
	cf.set_value("video", "fullscreen", fullscreen)
	cf.set_value("video", "resolution_scale", resolution_scale)
	cf.set_value("video", "resolution_index", resolution_index)
	cf.set_value("video", "shake_intensity", shake_intensity)
	cf.set_value("video", "show_damage_numbers", show_damage_numbers)
	cf.set_value("video", "vsync", vsync)
	cf.set_value("video", "blood_enabled", blood_enabled)
	cf.set_value("video", "dismemberment_enabled", dismemberment_enabled)
	cf.set_value("video", "camera_25d_close", camera_25d_close)
	cf.set_value("gameplay", "loot_rarity_profile", clampi(loot_rarity_profile,0,2))
	cf.set_value("interface", "language", language)
	cf.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	cf.set_value("controls", "gamepad_deadzone", gamepad_deadzone)
	cf.set_value("controls", "invert_aim_y", invert_aim_y)
	cf.set_value("controls", "key_bindings", key_bindings)
	cf.set_value("controls", "pad_bindings", pad_bindings)
	cf.save(CFG_PATH)

func apply_video() -> void:
	if vsync:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	resolution_index = clampi(resolution_index, 0, RESOLUTIONS.size() - 1)
	var screen_size: Vector2i = RESOLUTIONS[resolution_index]
	var base_w := screen_size.x
	var base_h := screen_size.y
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(base_w, base_h))
		# center
		var screen := DisplayServer.screen_get_usable_rect()
		var pos := Vector2i((screen.size.x - base_w) / 2, (screen.size.y - base_h) / 2)
		DisplayServer.window_set_position(screen.position + pos)

func apply_control_settings() -> void:
	gamepad_deadzone = clampf(gamepad_deadzone, 0.05, 0.5)
	for action in ["move_left", "move_right", "move_up", "move_down", "aim_left", "aim_right", "aim_up", "aim_down"]:
		if InputMap.has_action(action): InputMap.action_set_deadzone(action, gamepad_deadzone)
	for action in key_bindings:
		if action not in REBIND_ACTIONS: continue
		var stored = key_bindings[action]
		# Backwards compatible with existing integer-only key settings.
		if stored is int and stored > 0:
			_install_key(action, stored)
		elif stored is Dictionary and stored.get("type", "") == "mouse" and int(stored.get("button", 0)) in [1,2,3,8,9]:
			_install_mouse(action, int(stored.button))
	for action in pad_bindings:
		if action not in PAD_REBIND_ACTIONS: continue
		var stored = pad_bindings[action]
		if not stored is Dictionary: continue
		if stored.get("type", "") == "button" and int(stored.get("button", -1)) in range(0,21):
			var event := InputEventJoypadButton.new()
			event.button_index = int(stored.button)
			_install_pad(action, event)
		elif stored.get("type", "") == "trigger" and int(stored.get("axis", -1)) in [4,5]:
			var event := InputEventJoypadMotion.new()
			event.axis = int(stored.axis)
			event.axis_value = 1.0
			_install_pad(action, event)

	# A newly introduced default must never steal an existing saved binding.
	# If an old setup already uses it, leave parry unbound until reassigned.
	for action in REBIND_ACTIONS:
		if action == "parry": continue
		for other in InputMap.action_get_events(action):
			var key = _installed_keys.get("parry")
			if key and ((key is InputEventKey and other is InputEventKey and key.physical_keycode == other.physical_keycode and key.physical_keycode != 0) or (key is InputEventMouseButton and other is InputEventMouseButton and key.button_index == other.button_index)):
				InputMap.action_erase_event("parry",key)
				_installed_keys.erase("parry")
			var pad = _installed_pad.get("parry")
			if pad and ((pad is InputEventJoypadButton and other is InputEventJoypadButton and pad.button_index == other.button_index) or (pad is InputEventJoypadMotion and other is InputEventJoypadMotion and pad.axis == other.axis and signf(pad.axis_value) == signf(other.axis_value))):
				InputMap.action_erase_event("parry",pad)
				_installed_pad.erase("parry")

func _install_event(action: String, event: InputEvent) -> void:
	if action not in REBIND_ACTIONS: return
	if _installed_keys.has(action): InputMap.action_erase_event(action, _installed_keys[action])
	InputMap.action_add_event(action, event)
	_installed_keys[action] = event

func _install_key(action: String, code: int) -> void:
	if action not in REBIND_ACTIONS or code <= 0: return
	var event := InputEventKey.new()
	event.physical_keycode = code
	_install_event(action, event)

func _install_mouse(action: String, button: int) -> void:
	if action not in REBIND_ACTIONS or button not in [1,2,3,8,9]: return
	var event := InputEventMouseButton.new()
	event.button_index = button
	_install_event(action, event)

# Empty means success; controller inputs and secondary arrow keys are preserved.
func rebind_key(action: String, code: int) -> String:
	if action not in REBIND_ACTIONS or code <= 0: return l("Unsupported key.", "Эту клавишу назначить нельзя.")
	if code in [KEY_ESCAPE, KEY_F12]: return l("Escape and F12 are reserved.", "Escape и F12 зарезервированы.")
	for other in REBIND_ACTIONS:
		for event in InputMap.action_get_events(other):
			if event is InputEventKey and (event.physical_keycode == code or (event.physical_keycode == 0 and event.keycode == code)):
				if other != action or event != _installed_keys.get(action):
					return l("That key is already in use.", "Эта клавиша уже назначена.")
	_install_key(action, code)
	key_bindings[action] = code
	save_settings()
	return ""

func rebind_mouse(action: String, button: int) -> String:
	if action not in REBIND_ACTIONS or button not in [1,2,3,8,9]:
		return l("Use a mouse button, not the wheel.", "Используйте кнопку мыши, не колесо.")
	for other in REBIND_ACTIONS:
		if other == action: continue
		for event in InputMap.action_get_events(other):
			if event is InputEventMouseButton and event.button_index == button:
				return l("That mouse button is already in use.", "Эта кнопка мыши уже назначена.")
	_install_mouse(action, button)
	key_bindings[action] = {"type":"mouse", "button":button}
	save_settings()
	return ""

func _install_pad(action: String, event: InputEvent) -> void:
	if action not in PAD_REBIND_ACTIONS: return
	event.device = -1
	if _installed_pad.has(action): InputMap.action_erase_event(action, _installed_pad[action])
	InputMap.action_add_event(action, event)
	_installed_pad[action] = event

func rebind_pad(action: String, incoming: InputEvent) -> String:
	if action not in PAD_REBIND_ACTIONS: return l("Cannot rebind this action.", "Это действие изменить нельзя.")
	var event: InputEvent
	var data := {}
	if incoming is InputEventJoypadButton and incoming.pressed and incoming.button_index in range(0,21):
		var b := InputEventJoypadButton.new()
		b.button_index = incoming.button_index
		event = b
		data = {"type":"button", "button":incoming.button_index}
	elif incoming is InputEventJoypadMotion and incoming.axis in [4,5] and incoming.axis_value > 0.7:
		var m := InputEventJoypadMotion.new()
		m.axis = incoming.axis
		m.axis_value = 1.0
		event = m
		data = {"type":"trigger", "axis":incoming.axis}
	else: return l("Use a button or trigger; sticks are reserved.", "Используйте кнопку или курок: стики закреплены.")
	for other in PAD_REBIND_ACTIONS:
		if other == action: continue
		for existing in InputMap.action_get_events(other):
			if event is InputEventJoypadButton and existing is InputEventJoypadButton and existing.button_index == event.button_index:
				return l("That controller button is already in use.", "Эта кнопка геймпада уже назначена.")
			if event is InputEventJoypadMotion and existing is InputEventJoypadMotion and existing.axis == event.axis and existing.axis_value > 0:
				return l("That trigger is already in use.", "Этот курок уже назначен.")
	_install_pad(action,event)
	pad_bindings[action] = data
	save_settings()
	return ""

func pad_name(action: String) -> String:
	if not _installed_pad.has(action): return "—"
	var e = _installed_pad[action]
	if e is InputEventJoypadMotion:
		return l("Left trigger", "Левый курок") if e.axis == 4 else l("Right trigger", "Правый курок")
	if e is InputEventJoypadButton:
		var names := {0:l("South / A", "Нижняя / A"),1:l("East / B", "Правая / B"),2:l("West / X", "Левая / X"),3:l("North / Y", "Верхняя / Y"),4:l("Left bumper", "Левый бампер"),5:l("Right bumper", "Правый бампер"),6:l("Back / Select", "Назад / Select"),7:l("Start", "Старт"),8:l("Right stick click", "Нажатие правого стика"),11:l("D-pad up", "Крестовина вверх"),12:l("D-pad down", "Крестовина вниз"),13:l("D-pad left", "Крестовина влево"),14:l("D-pad right", "Крестовина вправо")}
		return names.get(e.button_index, l("Button ", "Кнопка ") + str(e.button_index))
	return "—"

func reset_bindings() -> void:
	for action in REBIND_ACTIONS:
		if _default_bindings.has(action): _install_event(action, _default_bindings[action].duplicate())
	for action in PAD_REBIND_ACTIONS:
		if _default_pad.has(action): _install_pad(action, _default_pad[action].duplicate())
	key_bindings.clear()
	pad_bindings.clear()
	save_settings()

func key_name(action: String) -> String:
	if not _installed_keys.has(action): return "—"
	var event = _installed_keys[action]
	if event is InputEventMouseButton:
		var names := {1:l("Mouse 1", "ЛКМ"),2:l("Mouse 2", "ПКМ"),3:l("Mouse 3", "СКМ"),8:l("Mouse 4", "Мышь 4"),9:l("Mouse 5", "Мышь 5")}
		return names.get(event.button_index, "Mouse %d" % event.button_index)
	if event is InputEventKey: return event.as_text_physical_keycode()
	return "—"

func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	apply_audio()

func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	apply_audio()

func apply_audio() -> void:
	var bus_idx := AudioServer.get_bus_index("Master")
	# Dedicated buses
	for bus_name in ["Music", "SFX"]:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx == -1:
			AudioServer.add_bus()
			idx = AudioServer.get_bus_count() - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
		if bus_name == "Music":
			AudioServer.set_bus_mute(idx, music_volume <= 0.0)
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(music_volume, 0.0001)))
		else:
			AudioServer.set_bus_mute(idx, sfx_volume <= 0.0)
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(sfx_volume, 0.0001)))
	# silence unused
	if bus_idx == -1:
		pass
