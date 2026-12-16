extends Control
## Settings page: changes apply immediately and persist in settings.cfg.
var on_back: Callable
var heading_font: Font
var sigil_font: Font
var pending_action := ""
var feedback := ""
var page := "settings"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(1280,720)
	heading_font = load("res://assets/fonts/Cinzel.ttf")
	sigil_font = load("res://assets/fonts/AfterlifeSigil.ttf")
	show_page()

func clear_page() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

func text(value: String, pos: Vector2, font_size: int, color := Color("e7ddd0"), font: Font = null) -> Label:
	var l := Label.new()
	l.text = value
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if font: l.add_theme_font_override("font",font)
	add_child(l)
	return l

func action_button(value: String, pos: Vector2, dimensions: Vector2, fn: Callable) -> Button:
	var b := Button.new()
	b.text = value
	b.position = pos
	b.size = dimensions
	b.custom_minimum_size = dimensions
	b.pressed.connect(fn)
	b.focus_entered.connect(func(): AudioMgr.sfx("ui_move", 0.05, -10))
	add_child(b)
	return b

func backdrop() -> void:
	var bg = preload("res://scripts/ui/menu_art.gd").new()
	bg.ambient = false
	bg.size = Vector2(1280,720)
	add_child(bg)
	var veil := ColorRect.new()
	veil.color = Color(0.014,0.014,0.023,0.82)
	veil.size = Vector2(1280,720)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

func show_page() -> void:
	if theme: theme.default_font = load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf")
	page = "settings"
	pending_action = ""
	clear_page()
	backdrop()
	text("THE SANCTUM  /  CONFIGURATION", Vector2(74,55), 13, Color("c4ad80"), sigil_font)
	text(Settings.l("Settings", "Настройки"), Vector2(70,82), 40, Color("eee4d1"), heading_font if Settings.language == "en" else null)
	text(Settings.l("Settings save immediately; some apply next run.", "Настройки сохраняются сразу; некоторые действуют в новом забеге."), Vector2(74,145), 19, Color("a7a3a2"))
	text("AUDIO", Vector2(74,205), 16, Color("c4ad80"), sigil_font)
	add_slider(Settings.l("Music", "Музыка"), Vector2(74,239), Settings.music_volume, func(v): Settings.set_music_volume(v); Settings.save_settings())
	add_slider(Settings.l("Sound effects", "Звуковые эффекты"), Vector2(74,314), Settings.sfx_volume, func(v): Settings.set_sfx_volume(v); Settings.save_settings())
	text("DISPLAY", Vector2(74,402), 16, Color("c4ad80"), sigil_font)
	var resolution := OptionButton.new()
	resolution.position = Vector2(74,437)
	resolution.custom_minimum_size = Vector2(230,47)
	for res in Settings.RESOLUTIONS: resolution.add_item("%d × %d" % [res.x,res.y])
	resolution.select(Settings.resolution_index)
	resolution.item_selected.connect(func(index):
		Settings.resolution_index = index
		Settings.apply_video()
		Settings.save_settings())
	add_child(resolution)
	action_button(Settings.l("Window: ", "Окно: ") + (Settings.l("Fullscreen", "На весь экран") if Settings.fullscreen else Settings.l("Windowed", "Оконный")), Vector2(318,437), Vector2(270,47), func():
		Settings.fullscreen = not Settings.fullscreen
		Settings.apply_video()
		Settings.save_settings()
		show_page())
	action_button("V-Sync: " + (Settings.l("On", "Вкл") if Settings.vsync else Settings.l("Off", "Выкл")), Vector2(74,495), Vector2(230,47), func():
		Settings.vsync = not Settings.vsync
		Settings.apply_video()
		Settings.save_settings()
		show_page())
	var language_button := action_button("LANGUAGE / ЯЗЫК: " + ("РУССКИЙ" if Settings.language == "ru" else "ENGLISH"), Vector2(318,495), Vector2(310,47), func():
		Settings.language = "en" if Settings.language == "ru" else "ru"
		Settings.save_settings()
		show_page())
	language_button.add_theme_font_override("font", load("res://assets/fonts/DejaVuSerif.ttf"))
	language_button.add_theme_font_size_override("font_size", 15)
	var camera_option := action_button(Settings.l("2.5D CAMERA: ", "КАМЕРА 2.5D: ") + (Settings.l("CLOSE", "БЛИЖЕ") if Settings.camera_25d_close else Settings.l("WIDE", "ОБЗОР")), Vector2(74,550), Vector2(554,40), func():
		Settings.camera_25d_close = not Settings.camera_25d_close
		Settings.save_settings()
		show_page())
	camera_option.name = "Camera25DOption"
	action_button(Settings.l("BLOOD: ", "КРОВЬ: ") + (Settings.l("ON", "ВКЛ") if Settings.blood_enabled else Settings.l("OFF", "ВЫКЛ")), Vector2(700,535), Vector2(410,47), func():
		Settings.blood_enabled = not Settings.blood_enabled
		Settings.save_settings()
		show_page())
	var gore_option := action_button(Settings.l("DISMEMBERMENT: ", "РАСЧЛЕНЕНИЕ: ") + (Settings.l("ON", "ВКЛ") if Settings.dismemberment_enabled else Settings.l("OFF", "ВЫКЛ")), Vector2(700,590), Vector2(410,47), func():
		Settings.dismemberment_enabled = not Settings.dismemberment_enabled
		Settings.save_settings()
		show_page())
	gore_option.name = "DismembermentOption"
	gore_option.add_theme_font_size_override("font_size",17)
	text("CONTROLS", Vector2(700,205), 16, Color("c4ad80"), sigil_font)
	add_slider(Settings.l("Gamepad deadzone", "Мёртвая зона стика"), Vector2(700,239), Settings.gamepad_deadzone, func(v):
		Settings.gamepad_deadzone = clampf(v,0.05,0.5)
		Settings.apply_control_settings()
		Settings.save_settings(), 0.05, 0.5)
	action_button(Settings.l("Invert stick Y: ", "Инверсия стика Y: ") + (Settings.l("On", "Вкл") if Settings.invert_aim_y else Settings.l("Off", "Выкл")), Vector2(700,325), Vector2(410,47), func():
		Settings.invert_aim_y = not Settings.invert_aim_y
		Settings.save_settings()
		show_page())
	text(Settings.l("Mouse aim is absolute; sensitivity is set by your OS.\nGamepad movement / aim: left / right stick.", "Чувствительность мыши задаётся в системе.\nГеймпад: движение / прицел — левый / правый стик."), Vector2(700,392), 17, Color("aaa5a2"))
	action_button(Settings.l("KEYBOARD & MOUSE", "КЛАВИАТУРА И МЫШЬ"), Vector2(700,468), Vector2(410,50), show_bindings)
	action_button(Settings.l("‹  BACK", "‹  НАЗАД"), Vector2(74,600), Vector2(260,48), func():
		AudioMgr.sfx("ui_back",0.05,-6)
		if on_back.is_valid(): on_back.call())
	var rarity_names := [Settings.l("LOWER", "НИЖЕ"),Settings.l("STANDARD", "ОБЫЧНАЯ"),Settings.l("HIGHER", "ВЫШЕ")]
	var rarity_option := action_button(Settings.l("RARITY: ", "РЕДКОСТЬ: ") + rarity_names[clampi(Settings.loot_rarity_profile,0,2)], Vector2(355,600), Vector2(273,48), func():
		Settings.loot_rarity_profile = (Settings.loot_rarity_profile+1) % 3
		Settings.save_settings()
		show_page())
	rarity_option.name = "LootRarityOption"
	rarity_option.add_theme_font_size_override("font_size",14)
	text(Settings.l("Rarity applies to the next new run.", "Редкость действует в новом забеге."),Vector2(74,658),13,Color("aaa5a2"))
	text("AFTERLIFE   /   WORK IN PROGRESS", Vector2(850,650), 12, Color(0.68,0.62,0.52,0.7), sigil_font)

func add_slider(caption: String, pos: Vector2, value: float, callback: Callable, minimum := 0.0, maximum := 1.0) -> void:
	text(caption, pos, 19)
	var amount := text("%d%%" % int(round(value * 100)), pos + Vector2(380,0), 18, Color("c8b58f"))
	var slider := HSlider.new()
	slider.position = pos + Vector2(0,32)
	slider.size = Vector2(445,24)
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 0.01
	slider.value = value
	slider.value_changed.connect(func(v):
		amount.text = "%d%%" % int(round(v * 100))
		callback.call(v))
	add_child(slider)

func show_bindings() -> void:
	page = "bindings"
	pending_action = ""
	clear_page()
	backdrop()
	text("CONTROLS  /  KEYBOARD & MOUSE", Vector2(74,36), 13, Color("c4ad80"), sigil_font)
	text(Settings.l("Controls", "Управление"), Vector2(70,62), 34, Color("eee4d1"), heading_font if Settings.language == "en" else null)
	text(Settings.l("Select an action, then press a key or mouse button. Escape cancels.", "Выберите действие, затем нажмите клавишу или кнопку мыши. Escape — отмена."), Vector2(74,115), 16, Color("aaa5a2"))
	var names := {"move_up":"Move up", "move_down":"Move down", "move_left":"Move left", "move_right":"Move right", "attack":"Light attack", "heavy_attack":"Heavy attack", "dodge":"Dodge", "parry":"Parry", "ability_q":"Ability 1", "ability_e":"Ability 2", "ability_r":"Ability 3", "interact":"Interact / pick up / advance", "inventory":"Inventory", "curse_altar":"Cursed altar", "pause":"Pause"}
	if Settings.language == "ru": names = {"move_up":"Движение вверх", "move_down":"Движение вниз", "move_left":"Движение влево", "move_right":"Движение вправо", "attack":"Лёгкая атака", "heavy_attack":"Тяжёлая атака", "dodge":"Уклонение", "parry":"Парирование", "ability_q":"Способность 1", "ability_e":"Способность 2", "ability_r":"Способность 3", "interact":"Взаимодействие / добыча", "inventory":"Инвентарь", "curse_altar":"Алтарь проклятий", "pause":"Пауза"}
	var rows := 8
	for i in Settings.REBIND_ACTIONS.size():
		var id: String = Settings.REBIND_ACTIONS[i]
		var x := 74.0 + float(i / rows) * 560.0
		var y := 151.0 + float(i % rows) * 46.0
		var b := action_button("%s   ·   %s" % [names[id],Settings.key_name(id)], Vector2(x,y), Vector2(500,40), func():
			pending_action = id
			feedback = Settings.l("Press a key or mouse button: ", "Нажмите клавишу или кнопку мыши: ") + str(names[id])
			show_binding_feedback())
		b.name = "Bind_" + id
		b.add_theme_font_size_override("font_size",17)
		if i == 0: b.grab_focus()
	text(Settings.l("Mouse aims; arrow keys remain secondary movement keys. Gamepad sticks are fixed.", "Мышь — прицел; стрелки остаются дополнительными клавишами движения. Стики закреплены."), Vector2(74,540), 16, Color("aaa5a2"))
	text(Settings.l("Diamond: parryable melee. Face the attacker and time the first instant.", "Ромб: удар можно парировать. Встаньте лицом к врагу и поймайте момент."), Vector2(74,565), 16, Color("aaa5a2"))
	var hint := text(feedback, Vector2(74,592), 16, Color("d6bf90"))
	hint.name = "Feedback"
	action_button(Settings.l("‹  BACK", "‹  НАЗАД"), Vector2(74,635), Vector2(220,46), show_page)
	action_button(Settings.l("CONTROLLER", "ГЕЙМПАД"), Vector2(340,635), Vector2(265,46), show_gamepad_bindings)
	action_button(Settings.l("RESET DEFAULTS", "ВЕРНУТЬ ПО УМОЛЧАНИЮ"), Vector2(790,635), Vector2(350,46), func():
		Settings.reset_bindings()
		feedback = Settings.l("Default bindings restored.", "Назначения восстановлены.")
		show_bindings())

func show_gamepad_bindings() -> void:
	page = "gamepad"
	pending_action = ""
	clear_page()
	backdrop()
	text("CONTROLS  /  CONTROLLER", Vector2(74,36), 13, Color("c4ad80"), sigil_font)
	text(Settings.l("Controller", "Геймпад"), Vector2(70,62), 34, Color("eee4d1"), heading_font if Settings.language == "en" else null)
	text(Settings.l("Select an action, then press a button or trigger. Escape cancels.", "Выберите действие, затем нажмите кнопку или курок. Escape — отмена."), Vector2(74,115), 16, Color("aaa5a2"))
	var names := {"attack":"Light attack", "heavy_attack":"Heavy attack", "dodge":"Dodge", "parry":"Parry", "ability_q":"Ability 1", "ability_e":"Ability 2", "ability_r":"Ability 3", "interact":"Interact / pick up / advance", "inventory":"Inventory", "curse_altar":"Cursed altar", "pause":"Pause"}
	if Settings.language == "ru": names = {"attack":"Лёгкая атака", "heavy_attack":"Тяжёлая атака", "dodge":"Уклонение", "parry":"Парирование", "ability_q":"Способность 1", "ability_e":"Способность 2", "ability_r":"Способность 3", "interact":"Взаимодействие / добыча", "inventory":"Инвентарь", "curse_altar":"Алтарь проклятий", "pause":"Пауза"}
	for i in Settings.PAD_REBIND_ACTIONS.size():
		var id: String = Settings.PAD_REBIND_ACTIONS[i]
		var x := 74.0 + float(i / 6) * 560.0
		var y := 180.0 + float(i % 6) * 55.0
		var b := action_button("%s   ·   %s" % [names[id],Settings.pad_name(id)], Vector2(x,y), Vector2(500,50), func():
			pending_action = id
			feedback = Settings.l("Press a button or trigger: ", "Нажмите кнопку или курок: ") + str(names[id])
			show_binding_feedback())
		b.name = "PadBind_" + id
		b.add_theme_font_size_override("font_size",17)
		if i == 0: b.grab_focus()
	text(Settings.l("Left stick: move  ·  Right stick: aim  ·  Stick axes cannot be reassigned.", "Левый стик — движение  ·  Правый стик — прицел  ·  Стики не переназначаются."), Vector2(74,527), 16, Color("aaa5a2"))
	text(Settings.l("Pause opens character details, settings and return to title.", "Пауза: персонаж, настройки и выход в меню."), Vector2(74,555), 16, Color("aaa5a2"))
	var hint := text(feedback, Vector2(74,592), 16, Color("d6bf90"))
	hint.name = "Feedback"
	action_button(Settings.l("‹  KEYBOARD", "‹  КЛАВИАТУРА"), Vector2(74,635), Vector2(290,46), show_bindings)
	action_button(Settings.l("RESET DEFAULTS", "ВЕРНУТЬ ПО УМОЛЧАНИЮ"), Vector2(790,635), Vector2(350,46), func():
		Settings.reset_bindings()
		feedback = Settings.l("Default bindings restored.", "Назначения восстановлены.")
		show_gamepad_bindings())

func show_binding_feedback() -> void:
	var hint := get_node_or_null("Feedback") as Label
	if hint: hint.text = feedback

func _input(event: InputEvent) -> void:
	if page not in ["bindings", "gamepad"] or pending_action == "": return
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE):
		pending_action = ""
		feedback = Settings.l("Binding cancelled.", "Назначение отменено.")
		show_binding_feedback()
		get_viewport().set_input_as_handled()
		return
	var error := ""
	if page == "bindings" and event is InputEventKey and event.pressed and not event.echo:
		var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		error = Settings.rebind_key(pending_action, code)
	elif page == "bindings" and event is InputEventMouseButton and event.pressed:
		error = Settings.rebind_mouse(pending_action, event.button_index)
	elif page == "gamepad" and ((event is InputEventJoypadButton and event.pressed) or (event is InputEventJoypadMotion and event.axis in [4,5] and event.axis_value > 0.7)):
		error = Settings.rebind_pad(pending_action, event)
	else:
		return
	if error == "":
		feedback = Settings.l("Binding saved.", "Назначение сохранено.")
		if page == "gamepad": show_gamepad_bindings()
		else: show_bindings()
	else:
		feedback = error + Settings.l(" Try another input or Escape.", " Попробуйте другую кнопку или Escape.")
		show_binding_feedback()
	get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if (event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and (event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE))) and pending_action == "":
		if page == "gamepad":
			show_bindings()
		elif page == "bindings":
			show_page()
		elif on_back.is_valid():
			on_back.call()
		get_viewport().set_input_as_handled()
