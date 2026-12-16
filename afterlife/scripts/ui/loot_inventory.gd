extends Control
## Paused in-run equipment screen, built from compact local assets.
signal equip_requested(index: int)
signal discard_requested(index: int)
signal close_requested
const Loot = preload("res://scripts/loot/loot_data.gd")
const Comparison = preload("res://scripts/loot/loot_comparison.gd")
const SlotArt = preload("res://scripts/ui/inventory_slot_art.gd")
var selected := -1
var discard_armed := false
var ui_theme: Theme
var body: Font

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	size = Vector2(1280,720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	ui_theme = preload("res://scripts/ui/ui_style.gd").make()
	body = load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf")
	ui_theme.default_font = body
	rebuild()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color(0.012,0.012,0.021,0.96))
	# Pointed gables and thin double borders, avoiding a plain boxed menu.
	for rect in [Rect2(45,50,700,610),Rect2(770,50,465,610)]:
		var p := PackedVector2Array([Vector2(rect.position.x,rect.end.y),Vector2(rect.position.x,rect.position.y+42),Vector2(rect.get_center().x,rect.position.y),Vector2(rect.end.x,rect.position.y+42),rect.end])
		draw_colored_polygon(p,Color(0.035,0.032,0.04,0.98))
		for i in p.size(): draw_line(p[i],p[(i+1)%p.size()],Color(0.55,0.43,0.27,0.8),1.4)
		draw_line(Vector2(rect.position.x+20,rect.position.y+60),Vector2(rect.end.x-20,rect.position.y+60),Color(0.62,0.5,0.33,0.35),1)
	draw_line(Vector2(810,245),Vector2(1190,245),Color(.62,.5,.33,.30),1.0)
	for x in [64,726,789,1216]:
		draw_line(Vector2(x,128),Vector2(x,634),Color(0.4,0.32,0.25,0.3),1)

func _label(text: String, pos: Vector2, width: float, font_size: int, color := Color("e2d4ba")) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(width,50)
	l.add_theme_font_override("font",body)
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _button(text: String, pos: Vector2, dimensions: Vector2) -> Button:
	var b := preload("res://scripts/ui/inventory_drag_slot.gd").new()
	b.inventory_screen = self
	b.text = text
	b.theme = ui_theme
	b.position = pos
	b.size = dimensions
	add_child(b)
	return b

func _slot_art(button: Button, pos: Vector2, dimensions: Vector2, item: Dictionary, is_selected: bool, is_equipped: bool) -> void:
	var art := SlotArt.new()
	art.name = button.name + "Art"
	art.position = pos
	art.size = dimensions
	art.occupied = not item.is_empty()
	art.rarity_color = Loot.color(item) if Loot.valid(item) else Color("b8b5ad")
	art.selected = is_selected
	art.equipped = is_equipped
	add_child(art)
	button.mouse_entered.connect(func(): art.hovered = true; art.queue_redraw())
	button.mouse_exited.connect(func(): art.hovered = button.has_focus(); art.queue_redraw())
	button.focus_entered.connect(func(): art.hovered = true; art.queue_redraw())
	button.focus_exited.connect(func(): art.hovered = button.is_hovered(); art.queue_redraw())

# A separate, non-interactive 3D presentation of the actual hero model. It is
# never the live combat actor and never changes authoritative equipment state.
func _equipment_portrait() -> void:
	var frame := preload("res://scripts/ui/inventory_portrait_niche.gd").new()
	frame.position = Vector2(280,205)
	frame.size = Vector2(230,200)
	add_child(frame)
	var viewport := SubViewport.new()
	viewport.name = "EquipmentPortrait"
	viewport.size = Vector2i(456,396)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	viewport.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025,0.022,0.031,0.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b0a7a3")
	env.ambient_light_energy = 0.85
	environment.environment = env
	world.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35,-30,0)
	light.light_color = Color("ffe3b0")
	light.light_energy = 1.2
	world.add_child(light)
	var portrait := preload("res://scripts/experimental/hero_25d.gd").new()
	portrait.name = "PortraitHero"
	portrait.model_scene = preload("res://assets/models/inventory_hero.glb")
	world.add_child(portrait)
	portrait.rotation_degrees.y = -16.0
	var armor_id := ""
	var ai: int = GameState.equipped_armor_index
	if ai >= 0 and ai < GameState.loot_bag.size() and Loot.is_armor(GameState.loot_bag[ai]):
		armor_id = str(GameState.loot_bag[ai].get("armor",""))
	portrait.set_armor_visual(armor_id)
	# The portrait uses separately authored armor geometry on identical pivots.
	# Hide only this copy's gameplay overlays, never the live hero's meshes.
	for group_list in portrait.armor_parts.values():
		for group in group_list: group.visible = false
	for id in ["Brute", "Hunter"]:
		for suffix in ["Body", "Arm-1", "Arm1"]:
			var piece := portrait.model.find_child("Portrait" + id + suffix,true,false) as Node3D
			if piece: piece.visible = armor_id == ("brute_plate" if id == "Brute" else "hunter_mantle")
	var weapon: String = {"broken_blade":"blade", "reaper":"scythe", "twin_daggers":"daggers", "abyssal_staff":"staff", "grave_sabre":"grave_sabre", "hunter_fang":"hunter_fang"}.get(GameState.weapon_id,"blade")
	for key in portrait.weapons:
		portrait.weapons[key].visible = key == weapon
	portrait.offhand.visible = weapon == "daggers"
	for key in ["grave_sabre", "hunter_fang"]:
		portrait.weapons[key].get_node("RareGlow").visible = key == weapon and GameState.equipped_weapon_index >= 0
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.75 if weapon == "scythe" else (2.5 if weapon == "staff" else 2.20)
	camera.position = Vector3(0,1.1,4.5)
	world.add_child(camera)
	camera.look_at(Vector3(0,0.86,0),Vector3.UP)
	camera.current = true
	var image := TextureRect.new()
	image.name = "EquipmentPortraitImage"
	image.position = Vector2(281,206)
	image.size = Vector2(228,198)
	image.texture = viewport.get_texture()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(image)

# Validate again after deferral: the bag may have changed while dragging.
# Emit the existing request so combat restrictions and stat/recording logic
# remain authoritative. Dragging to the already equipped slot is a no-op.
func _equip_from_drag(index: int, kind: String, snapshot: Dictionary) -> void:
	if not is_inside_tree() or index < 0 or index >= GameState.loot_bag.size(): return
	if GameState.loot_bag[index] != snapshot or not Loot.valid(snapshot): return
	var matches := (kind == "Weapon" and Loot.is_weapon(snapshot)) or (kind == "Armor" and Loot.is_armor(snapshot)) or (kind == "Relic" and not Loot.is_weapon(snapshot) and not Loot.is_armor(snapshot))
	if not matches: return
	var equipped_index := GameState.equipped_weapon_index if kind == "Weapon" else (GameState.equipped_armor_index if kind == "Armor" else GameState.equipped_loot_index)
	if index == equipped_index: return
	discard_armed = false
	selected = index
	equip_requested.emit(index)
	rebuild()

func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var ru := Settings.language == "ru"
	_label(Settings.l("THE RELIQUARY", "ХРАНИЛИЩЕ"),Vector2(90,120),560,30)
	_label(Settings.l("RUN EQUIPMENT  ·  %d / %d", "ДОБЫЧА ЗАБЕГА  ·  %d / %d") % [GameState.loot_bag.size(),Loot.CAPACITY],Vector2(90,166),560,17,Color("aa9b84"))
	_label(Settings.l("EQUIPMENT", "СНАРЯЖЕНИЕ"),Vector2(810,120),390,25)
	var worn_heading := _label(Settings.l("CURRENTLY EQUIPPED", "СЕЙЧАС НАДЕТО"),Vector2(810,155),390,12,Color("9e9485"))
	worn_heading.name = "CurrentlyEquippedHeading"
	var equipped: int = GameState.equipped_loot_index
	var equipped_name := Settings.l("Empty", "Пусто")
	if equipped >= 0 and equipped < GameState.loot_bag.size(): equipped_name = Loot.item_name(GameState.loot_bag[equipped],ru)
	_label(Settings.l("Relic: ", "Реликвия: ") + equipped_name,Vector2(810,175),390,15,Color("c8b793"))
	var weapon_name := str(DB.weapon(GameState.weapon_id).get("name",""))
	if ru:
		weapon_name = {"broken_blade":"Сломанный клинок", "reaper":"Коса жнеца", "twin_daggers":"Парные кинжалы", "abyssal_staff":"Посох бездны"}.get(GameState.weapon_id,weapon_name)
	if GameState.equipped_weapon_index >= 0 and GameState.equipped_weapon_index < GameState.loot_bag.size():
		weapon_name = Loot.item_name(GameState.loot_bag[GameState.equipped_weapon_index],ru)
	_label(Settings.l("Weapon: ", "Оружие: ") + weapon_name,Vector2(810,196),390,15,Color("c8b793"))
	var armor_name := Settings.l("Empty", "Пусто")
	if GameState.equipped_armor_index >= 0 and GameState.equipped_armor_index < GameState.loot_bag.size():
		armor_name = Loot.item_name(GameState.loot_bag[GameState.equipped_armor_index],ru)
	_label(Settings.l("Armor: ", "Броня: ") + armor_name,Vector2(810,217),390,15,Color("c8b793"))
	# Three actual equipment slots, separate from the twelve bag slots.
	var gear := [
		{"id":"Weapon", "index":GameState.equipped_weapon_index, "label":Settings.l("WEAPON", "ОРУЖИЕ")},
		{"id":"Armor", "index":GameState.equipped_armor_index, "label":Settings.l("ARMOR", "БРОНЯ")},
		{"id":"Relic", "index":equipped, "label":Settings.l("RELIC", "РЕЛИКВИЯ")},
	]
	_label(Settings.l("EQUIPPED", "НАДЕТО"),Vector2(90,208),200,16,Color("aa9b84"))
	_equipment_portrait()
	for n in gear.size():
		var spec: Dictionary = gear[n]
		var index: int = int(spec.index)
		var p: Vector2 = [Vector2(105,250),Vector2(540,235),Vector2(540,325)][n]
		var gear_slot := _button("", p, Vector2(120,52))
		gear_slot.name = "Equipment" + str(spec.id)
		gear_slot.equipment_type = str(spec.id)
		gear_slot.bag_index = index
		var icon_path := ""
		if index >= 0 and index < GameState.loot_bag.size():
			var worn: Dictionary = GameState.loot_bag[index]
			icon_path = Loot.icon_path(worn)
			gear_slot.tooltip_text = Loot.item_name(worn,ru) + "\n" + Loot.description(worn,ru)
			gear_slot.pressed.connect(func(): selected = index; discard_armed = false; rebuild())
		elif spec.id == "Weapon":
			# The run's starting weapon is not an item in the bag.
			icon_path = "res://assets/sprites/weapons/icon_%s.png" % GameState.weapon_id
			gear_slot.tooltip_text = weapon_name + "\n" + Settings.l("Starting weapon", "Оружие забега")
			gear_slot.focus_mode = Control.FOCUS_NONE
		else:
			gear_slot.tooltip_text = Settings.l("Empty slot — drag matching gear here", "Пустая ячейка — перетащите подходящий предмет")
			gear_slot.focus_mode = Control.FOCUS_NONE
		var slot_item: Dictionary = GameState.loot_bag[index] if index >= 0 and index < GameState.loot_bag.size() else {}
		# Starting equipment has an icon but is not a bag item.
		if spec.id == "Weapon" and index < 0: slot_item = {"starting_weapon":true}
		_slot_art(gear_slot, p, Vector2(120,52), slot_item, index >= 0 and index == selected, false)
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			var gear_icon := TextureRect.new()
			gear_icon.name = "EquipmentIcon" + str(spec.id)
			gear_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			gear_icon.texture = load(icon_path)
			gear_icon.position = p + Vector2(44,8)
			gear_icon.size = Vector2(32,32)
			gear_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			gear_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			gear_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(gear_icon)
		var caption := _label(str(spec.label),p + Vector2(-15,51),150,12,Color("c8b793"))
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label(Settings.l("SATCHEL  ·  12 SLOTS", "СУМКА  ·  12 ЯЧЕЕК"),Vector2(90,415),560,16,Color("aa9b84"))
	var legend := _label(Settings.l("◇ EQUIPPED  ·  COLOR: RARITY  ·  DRAG TO GEAR", "◇ НАДЕТО  ·  ЦВЕТ: РЕДКОСТЬ  ·  ПЕРЕТАЩИТЕ НА СЛОТ"),Vector2(90,641),560,12,Color("b6a991"))
	legend.name = "SlotLegend"
	for i in Loot.CAPACITY:
		var p := Vector2(90 + (i % 4)*150, 442 + (i / 4)*70)
		var slot := _button("",p,Vector2(118,60))
		slot.name = "Slot%d" % i
		slot.bag_index = i if i < GameState.loot_bag.size() else -1
		var entry: Dictionary = GameState.loot_bag[i] if i < GameState.loot_bag.size() else {}
		var worn_here := i == equipped or i == GameState.equipped_weapon_index or i == GameState.equipped_armor_index
		_slot_art(slot, p, Vector2(118,60), entry, i == selected and not entry.is_empty(), worn_here and not entry.is_empty())
		if i < GameState.loot_bag.size():
			var item: Dictionary = GameState.loot_bag[i]
			slot.tooltip_text = Loot.item_name(item,ru) + "\n" + Loot.rarity_name(item,ru) + ("\n" + Settings.l("Equipped", "Надето") if worn_here else "") + "\n" + Loot.description(item,ru)
			slot.pressed.connect(func(): selected = i; discard_armed = false; rebuild())
			var icon := TextureRect.new()
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.texture = load(Loot.icon_path(item))
			icon.position = p + Vector2(42,5)
			icon.size = Vector2(34,34)
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.modulate = Color.WHITE
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(icon)
		else:
			slot.disabled = true
	var selected_heading := _label(Settings.l("SELECTED ITEM", "ВЫБРАННЫЙ ПРЕДМЕТ"),Vector2(810,249),390,12,Color("9e9485"))
	selected_heading.name = "SelectedItemHeading"
	if selected >= 0 and selected < GameState.loot_bag.size():
		var item: Dictionary = GameState.loot_bag[selected]
		var item_color: Color = Loot.color(item)
		_label(Loot.rarity_name(item,ru),Vector2(810,270),380,15,item_color)
		_label(Loot.item_name(item,ru),Vector2(810,296),385,23,item_color)
		_label(Loot.description(item,ru),Vector2(810,352),385,19)
		var item_equipped: int = GameState.equipped_weapon_index if Loot.is_weapon(item) else (GameState.equipped_armor_index if Loot.is_armor(item) else equipped)
		var comparison := Settings.l("Starting weapon", "Оружие забега") if Loot.is_weapon(item) else Settings.l("Empty slot", "Ячейка пуста")
		if item_equipped == selected:
			comparison = Settings.l("Currently equipped", "Сейчас надето")
		else:
			var current: Dictionary = {}
			if item_equipped >= 0 and item_equipped < GameState.loot_bag.size():
				current = GameState.loot_bag[item_equipped]
				comparison = Settings.l("Replaces: ", "Заменит: ") + Loot.item_name(current,ru)
			var differences: Array[String] = []
			if Loot.is_weapon(item):
				# Compare base weapon data, not derived damage, reach bonuses or DPS.
				differences = Comparison.weapon_lines(DB.weapon(item.weapon), DB.weapon(GameState.weapon_id), ru)
			else:
				differences = Comparison.modifier_lines(item, current, ru)
			if differences.size() > 0:
				if Loot.is_weapon(item):
					comparison += "\n" + Settings.l("Base: ", "База: ") + " · ".join(differences.slice(0,2))
					if differences.size() > 2: comparison += "\n" + " · ".join(differences.slice(2))
				else:
					comparison += "\n" + Settings.l("Change: ", "Разница: ") + "\n".join(differences)
			else:
				comparison += "\n" + Settings.l("No modifier change", "Изменений свойств нет")
		var compare_label := _label(comparison,Vector2(810,409),365,15,Color("a59a8d"))
		compare_label.name = "Comparison"
		var equip := _button(Settings.l("UNEQUIP", "СНЯТЬ") if selected == item_equipped else Settings.l("EQUIP", "НАДЕТЬ"),Vector2(810,490),Vector2(170,48))
		equip.name = "EquipButton"
		equip.add_theme_color_override("font_color",Color("fff0cf"))
		equip.add_theme_color_override("font_disabled_color",Color("77716e"))
		equip.pressed.connect(func(): equip_requested.emit(selected); rebuild())
		var discard := _button(Settings.l("CONFIRM", "ПОДТВЕРДИТЬ") if discard_armed else Settings.l("DISCARD", "ВЫБРОСИТЬ"),Vector2(995,490),Vector2(190,48))
		discard.name = "DiscardButton"
		discard.add_theme_color_override("font_color",Color("f2dfc3"))
		discard.add_theme_color_override("font_disabled_color",Color("77716e"))
		var hero = get_tree().get_first_node_in_group("player")
		if Loot.is_weapon(item) and is_instance_valid(hero) and (hero.attacking or hero.dodging or hero.state == hero.S.CAST or hero.state == hero.S.HURT or hero.state == hero.S.PARRY):
			equip.disabled = true
			if item_equipped == selected: discard.disabled = true
			_label(Settings.l("Finish the current action first", "Сначала завершите действие"),Vector2(810,545),375,14,Color("c99079"))
		discard.pressed.connect(func():
			if not discard_armed: discard_armed = true; rebuild()
			else: discard_requested.emit(selected); selected = -1; discard_armed = false; rebuild())
	else:
		_label(Settings.l("Select an item to inspect and equip it.", "Выберите предмет, чтобы осмотреть и надеть его."),Vector2(810,275),350,19,Color("a99f93"))
	var close := _button(Settings.l("CLOSE", "ЗАКРЫТЬ"),Vector2(810,575),Vector2(375,46))
	close.name = "CloseButton"
	close.pressed.connect(func(): close_requested.emit())
