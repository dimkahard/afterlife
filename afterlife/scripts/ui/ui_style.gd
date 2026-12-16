extends RefCounted
## Reusable theme for the dark, restrained UI.
static func make() -> Theme:
	var theme := Theme.new()
	theme.default_font = load("res://assets/fonts/PixelifySans.ttf")
	theme.default_font_size = 19
	theme.set_color("font_color", "Label", Color("ded5c9"))
	theme.set_color("font_color", "Button", Color("d9d0c5"))
	theme.set_color("font_hover_color", "Button", Color("fff3db"))
	theme.set_color("font_focus_color", "Button", Color("fff3db"))
	theme.set_color("font_pressed_color", "Button", Color("fff1d5"))
	theme.set_color("font_disabled_color", "Button", Color(0.5,0.48,0.49,0.52))
	var idle := _gothic("idle")
	var hover := _gothic("hover")
	var pressed := _gothic("pressed")
	var focus := _gothic("hover")
	var disabled := _gothic("disabled")
	theme.set_stylebox("normal", "Button", idle)
	theme.set_stylebox("hover", "Button", hover)
	theme.set_stylebox("pressed", "Button", pressed)
	theme.set_stylebox("focus", "Button", focus)
	theme.set_stylebox("disabled", "Button", disabled)
	return theme

static func _box(fill: Color, edge: Color, thickness: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(thickness)
	box.set_corner_radius_all(2)
	box.set_content_margin_all(10)
	return box

static func _gothic(state: String) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load("res://assets/ui/gothic_button_%s.png" % state)
	box.set_texture_margin(SIDE_LEFT, 48)
	box.set_texture_margin(SIDE_RIGHT, 48)
	box.set_texture_margin(SIDE_TOP, 16)
	box.set_texture_margin(SIDE_BOTTOM, 16)
	box.set_content_margin(SIDE_LEFT, 30)
	box.set_content_margin(SIDE_RIGHT, 30)
	box.set_content_margin(SIDE_TOP, 5)
	box.set_content_margin(SIDE_BOTTOM, 5)
	return box
