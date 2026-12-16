extends Control
## Combat-only overlay: health/stamina, equipped abilities and boss health.
var player
var ui_font: Font
var icons := {}
# Only the experimental 2.5D room uses the new compact layout so far.
var souls_layout := false
# Input family is supplied by the arena, so prompts follow the latest device.
var use_gamepad_prompts := false

func ability_binding(slot: String) -> String:
	var action := "ability_" + slot
	if not use_gamepad_prompts: return Settings.key_name(action)
	# Compact conventional controller glyph names; the full localized name
	# remains available in Settings. Use the currently installed event.
	var ev = Settings._installed_pad.get(action)
	if ev is InputEventJoypadMotion: return "LT" if ev.axis == 4 else "RT"
	if ev is InputEventJoypadButton:
		var labels := {0:"A",1:"B",2:"X",3:"Y",4:"LB",5:"RB",6:"BACK",7:"START",8:"R3",11:"↑",12:"↓",13:"←",14:"→"}
		return labels.get(ev.button_index,"#%d" % ev.button_index)
	return "—"
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1280,720)
	ui_font = load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf")
	for id in DB.ABILITIES:
		var icon_name: String = DB.ABILITIES[id].get("icon", "soul")
		var path := "res://assets/ui/icon_%s.png" % icon_name
		if ResourceLoader.exists(path): icons[id] = load(path)
func _process(_delta: float) -> void:
	if is_instance_valid(player): queue_redraw()
func _draw() -> void:
	if not is_instance_valid(player) or ui_font == null: return
	if souls_layout:
		_draw_compact()
		return
	# Restrained layered bars rather than an opaque information panel.
	var plaque := PackedVector2Array([Vector2(13,24),Vector2(25,12),Vector2(420,12),Vector2(440,25),Vector2(440,90),Vector2(430,101),Vector2(25,101),Vector2(13,89)])
	_panel(plaque)
	_diamond(Vector2(23,55),4,Color(0.78,0.61,0.39,0.9))
	draw_line(Vector2(34,98),Vector2(412,98),Color(0.68,0.55,0.38,0.4),1)
	_bar(Rect2(29,38,capacity_width(player.max_hp,1.85,74,360),10), player.hp / maxf(1.0,player.max_hp), Color(0.59,0.11,0.12), Color(0.11,0.04,0.05))
	if player.uses_mana():
		_bar(Rect2(29,55,capacity_width(player.max_mana,1.55,55,350),8), player.mana / maxf(1.0,player.max_mana), Color(0.18,0.37,0.65), Color(0.03,0.06,0.13))
	_bar(Rect2(29,72 if player.uses_mana() else 57,capacity_width(player.max_stamina,1.48,60,350),8), player.stamina / maxf(1.0,player.max_stamina), Color(0.36,0.53,0.28), Color(0.06,0.11,0.06))
	var index := 0
	for slot in ["q","e","r"]:
		var id: String = str(GameState.abilities.get(slot,""))
		var x := 815.0 + index * 145.0
		var crest := PackedVector2Array([Vector2(x,32),Vector2(x+9,23),Vector2(x+47,23),Vector2(x+68,13),Vector2(x+89,23),Vector2(x+127,23),Vector2(x+136,32),Vector2(x+136,82),Vector2(x+126,91),Vector2(x+10,91),Vector2(x,82)])
		_panel(crest)
		_diamond(Vector2(x+68,18),2.5,Color(0.8,0.65,0.42,0.85))
		if DB.ABILITIES.has(id):
			if icons.has(id): draw_texture_rect(icons[id],Rect2(x+9,47,26,26),false)
			var remaining: float = float(player.cooldowns.get(id,0.0))
			var text: String = "%.1f%s" % [remaining, Settings.l("s", "с")] if remaining > 0.05 else Settings.l("READY", "ГОТОВО")
			var color := Color("a7a09a") if remaining > 0.05 else Color("c8d9be")
			var short_names := {"shadow_dash":"SHADOW", "soul_strike":"SOUL STRIKE", "phantom_blade":"PHANTOM", "blood_pact":"BLOOD PACT", "abyssal_wave":"ABYSS WAVE", "soul_drain":"SOUL DRAIN", "ashen_nova":"ASH NOVA"}
			var ru_names := {"shadow_dash":"РЫВОК", "soul_strike":"ДУША", "phantom_blade":"ПРИЗРАК", "blood_pact":"КРОВЬ", "abyssal_wave":"БЕЗДНА", "soul_drain":"ПОГЛОЩ.", "ashen_nova":"ВСПЫШКА"}
			var shown: String = str(ru_names.get(id,"УМЕНИЕ")) if Settings.language == "ru" else str(short_names.get(id,"ABILITY"))
			draw_string(ui_font,Vector2(x+42,41),shown,HORIZONTAL_ALIGNMENT_LEFT,89,12,Color("ddd1c0"))
			draw_string(ui_font,Vector2(x+42,67),text,HORIZONTAL_ALIGNMENT_LEFT,89,15,color)
		else:
			draw_string(ui_font,Vector2(x+42,58),Settings.l("EMPTY", "ПУСТО"),HORIZONTAL_ALIGNMENT_LEFT,85,14,Color("777579"))
		index += 1
	for boss in get_tree().get_nodes_in_group("bosses"):
		if not boss.dead:
			_bar(Rect2(350,635,580,12),boss.hp / maxf(1.0,boss.max_hp),Color(0.66,0.12,0.16),Color(0.16,0.07,0.08))
			break


# Width reflects capacity, not current fill. Bounds keep extreme builds inside
# the HUD; resource values and gameplay are never capped by these visual limits.
static func capacity_width(maximum: float, pixels_per_unit: float, min_width: float, max_width: float) -> float:
	return clampf(maxf(maximum,0.0) * pixels_per_unit, min_width, max_width)

func _draw_compact() -> void:
	# Functional data only: no decorative “mana” bar for a resource not in game.
	var dark := Color(0.025,0.022,0.026,0.76)
	var gold := Color(0.68,0.57,0.39,0.72)
	var panel_width := maxf(capacity_width(player.max_hp,1.85,74.0,440.0),capacity_width(player.max_stamina,1.48,60.0,370.0))
	if player.uses_mana(): panel_width = maxf(panel_width,capacity_width(player.max_mana,1.55,55.0,370.0))
	# Width follows maximum resource capacity, not the current fill.
	draw_rect(Rect2(57,19,panel_width+27,61 if player.uses_mana() else 47),Color(0.018,0.016,0.021,0.75))
	draw_circle(Vector2(44,48),25,Color(0.03,0.03,0.035,0.83))
	draw_arc(Vector2(44,48),23,0,TAU,48,gold,1.5,true)
	draw_arc(Vector2(44,48),17,0,TAU,40,Color(0.45,0.38,0.30,0.62),1.0,true)
	_diamond(Vector2(44,48),8,Color(0.61,0.48,0.29,0.85))
	var hp_width := capacity_width(player.max_hp,1.85,74.0,440.0)
	var stamina_width := capacity_width(player.max_stamina,1.48,60.0,370.0)
	_bar(Rect2(70,27,hp_width,12),player.hp/maxf(1.0,player.max_hp),Color(0.62,0.13,0.14),dark)
	if player.uses_mana():
		var mana_width := capacity_width(player.max_mana,1.55,55.0,370.0)
		_bar(Rect2(70,46,mana_width,10),player.mana/maxf(1.0,player.max_mana),Color(0.18,0.37,0.65),dark)
		_bar(Rect2(70,63,stamina_width,10),player.stamina/maxf(1.0,player.max_stamina),Color(0.37,0.53,0.28),dark)
	else:
		_bar(Rect2(70,48,stamina_width,10),player.stamina/maxf(1.0,player.max_stamina),Color(0.37,0.53,0.28),dark)
	# Four separate framed slots: actual ability icons and the current weapon.
	var index := 0
	for slot in ["q","e","r"]:
		var x := 25.0 + float(index)*57.0
		_slot(Rect2(x,602,49,49),dark,gold)
		var id: String = str(GameState.abilities.get(slot,""))
		if icons.has(id): draw_texture_rect(icons[id],Rect2(x+7,609,35,35),false)
		var remaining: float = float(player.cooldowns.get(id,0.0))
		if remaining > 0.05:
			draw_rect(Rect2(x+2,604,45,45),Color(0,0,0,0.55))
			draw_string(ui_font,Vector2(x+4,633),"%.1f" % remaining,HORIZONTAL_ALIGNMENT_CENTER,41,14,Color("f2e8d4"))
		# Slot label is taken from the live rebindable action, never a fixed key.
		draw_rect(Rect2(x,653,49,18),Color(0.018,0.016,0.021,0.85))
		var binding := ability_binding(slot)
		var binding_size := 11
		while binding_size > 7 and ui_font.get_string_size(binding,HORIZONTAL_ALIGNMENT_LEFT,-1,binding_size).x > 44:
			binding_size -= 1
		draw_string(ui_font,Vector2(x+2,666),binding,HORIZONTAL_ALIGNMENT_CENTER,45,binding_size,Color("e7d9bd"))
		index += 1
	_slot(Rect2(206,602,49,49),dark,gold)
	if player.weapon_sprite and player.weapon_sprite.texture:
		draw_texture_rect(player.weapon_sprite.texture,Rect2(211,607,39,39),false)
	var weapon_names := {"grave_sabre":["Grave Sabre","Могильная сабля"],"hunter_fang":["Hunter's Fang","Клык охотника"]}
	if weapon_names.has(player.weapon_id):
		var nm: Array = weapon_names[player.weapon_id]
		draw_string(ui_font,Vector2(25,689),str(nm[1] if Settings.language == "ru" else nm[0]),HORIZONTAL_ALIGNMENT_LEFT,300,13,Color("dccca8"))
	for boss in get_tree().get_nodes_in_group("bosses"):
		if not boss.dead:
			var names := {"executioner":["THE EXECUTIONER","ПАЛАЧ"],"abyssal_beast":["ABYSSAL BEAST","ЗВЕРЬ БЕЗДНЫ"],"hollow_knight":["HOLLOW KNIGHT","ПУСТОЙ РЫЦАРЬ"],"hollow_king":["HOLLOW KING","ПУСТОЙ КОРОЛЬ"]}
			var title: Array = names.get(boss.kind,["UNKNOWN FOE","НЕИЗВЕСТНЫЙ ВРАГ"])
			# Keep the boss name legible over candles and pale floor detail.
			draw_rect(Rect2(344,602,592,53),Color(0.018,0.016,0.021,0.80))
			draw_string(ui_font,Vector2(355,624),str(title[1] if Settings.language == "ru" else title[0]),HORIZONTAL_ALIGNMENT_LEFT,570,16,Color("e3d7c1"))
			_bar(Rect2(350,635,580,12),boss.hp/maxf(1.0,boss.max_hp),Color(0.66,0.12,0.16),Color(0.16,0.07,0.08))
			break

func _slot(rect: Rect2, background: Color, edge: Color) -> void:
	draw_rect(rect,background)
	draw_rect(rect,edge,false,1.0)
	draw_rect(rect.grow(-3),Color(edge.r,edge.g,edge.b,0.23),false,1.0)
	_diamond(rect.position+Vector2(rect.size.x/2.0,-2),2,edge)

func _panel(points: PackedVector2Array) -> void:
	draw_colored_polygon(points, Color(0.018,0.016,0.022,0.83))
	var edge := Color(0.65,0.52,0.34,0.75)
	for i in points.size(): draw_line(points[i],points[(i+1)%points.size()],edge,1.0)

func _diamond(at: Vector2, radius: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([at+Vector2(0,-radius),at+Vector2(radius,0),at+Vector2(0,radius),at+Vector2(-radius,0)]),color)

func _bar(rect: Rect2, ratio: float, fill: Color, background: Color) -> void:
	var left := rect.position
	var w := rect.size.x
	var h := rect.size.y
	var shape := PackedVector2Array([left+Vector2(0,h/2),left+Vector2(5,0),left+Vector2(w-5,0),left+Vector2(w,h/2),left+Vector2(w-5,h),left+Vector2(5,h)])
	draw_colored_polygon(shape,background)
	var inner := Rect2(left+Vector2(4,2),Vector2(maxf(0,w-8)*clampf(ratio,0.0,1.0),maxf(0,h-4)))
	draw_rect(inner,fill)
	draw_line(inner.position,inner.position+Vector2(inner.size.x,0),Color(1,0.8,0.7,0.25),1.0)
	var edge := Color(0.72,0.58,0.40,0.8)
	for i in shape.size(): draw_line(shape[i],shape[(i+1)%shape.size()],edge,1.0)
	_diamond(left+Vector2(0,h/2),3,edge)
	_diamond(left+Vector2(w,h/2),3,edge)
