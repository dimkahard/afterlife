extends Control
## Standalone visible ending UI. The run controller owns all persistence.
## This screen deliberately does not end a run or mutate saves on its own.
signal ending_chosen(id: String)
signal return_to_title

const FONT = preload("res://assets/fonts/DejaVuSerif.ttf")
const GOLD := Color("c5a76a")
const PALE := Color("e6ded0")
# Optional synchronous gate: a future host can refuse transition if persistence
# fails. Screen alone does not read/write the save system.
var commit_choice: Callable
var commit_return: Callable
var chosen := ""
var _content: Control

func _ready() -> void:
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter = Control.MOUSE_FILTER_STOP
 process_mode = Node.PROCESS_MODE_ALWAYS
 _content = Control.new()
 _content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 _content.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(_content)
 resized.connect(queue_redraw)
 _show_choice()

func _draw() -> void:
 var s := size
 draw_rect(Rect2(Vector2.ZERO,s),Color("090a10"))
 # Symmetric throne silhouette remains readable without external image assets.
 var cx := s.x*.5
 var sy := s.y/720.0
 var sx := s.x/1280.0
 var poly := PackedVector2Array([
  Vector2(cx-160*sx,510*sy), Vector2(cx-130*sx,360*sy),
  Vector2(cx-94*sx,320*sy), Vector2(cx-78*sx,174*sy),
  Vector2(cx-40*sx,238*sy), Vector2(cx,125*sy),
  Vector2(cx+40*sx,238*sy), Vector2(cx+78*sx,174*sy),
  Vector2(cx+94*sx,320*sy), Vector2(cx+130*sx,360*sy),
  Vector2(cx+160*sx,510*sy)])
 draw_colored_polygon(poly, Color(0.17,0.15,0.17,0.47))
 for offset in [0.0,18.0,36.0]:
  draw_arc(Vector2(cx,330*sy), (175.0+offset)*minf(sx,sy),PI*1.08,PI*1.92,64,Color(0.55,0.43,0.29,0.20),1.0,true)
 draw_line(Vector2(120*sx,92*sy),Vector2(s.x-120*sx,92*sy),Color(0.65,0.52,0.34,0.40),1.0)
 draw_line(Vector2(120*sx,626*sy),Vector2(s.x-120*sx,626*sy),Color(0.65,0.52,0.34,0.40),1.0)
 for i in 21:
  var x := fmod(float(i*193+47),1100.0)+90.0
  var y := fmod(float(i*i*43+112),440.0)+110.0
  draw_circle(Vector2(x*sx,y*sy), (1.0+float(i%3)*.35)*minf(sx,sy),Color(0.73,0.60,0.40,0.30))
 # Dark translucent field keeps text legible over the silhouette.
 draw_rect(Rect2(Vector2(0,270*sy),Vector2(s.x,270*sy)), Color(0.025,0.027,0.04,0.72))

func _l(en: String, ru: String) -> String:
 return Settings.l(en,ru)

func _clear_content() -> void:
 for child in _content.get_children():
  _content.remove_child(child)
  child.queue_free()

func _label(text: String, y: float, height: float, font_size: int, color: Color) -> Label:
 var l := Label.new()
 l.text = text
 l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 l.set_anchors_preset(Control.PRESET_TOP_WIDE)
 l.offset_left = 100
 l.offset_right = -100
 l.offset_top = y
 l.offset_bottom = y+height
 l.add_theme_font_override("font",FONT)
 l.add_theme_font_size_override("font_size",font_size)
 l.add_theme_color_override("font_color",color)
 l.mouse_filter = Control.MOUSE_FILTER_IGNORE
 _content.add_child(l)
 return l

func _button(text: String, y: float, callback: Callable) -> Button:
 var b := Button.new()
 b.text = text
 b.set_anchors_preset(Control.PRESET_CENTER_TOP)
 b.offset_left = -245
 b.offset_right = 245
 b.offset_top = y
 b.offset_bottom = y+52
 b.add_theme_font_override("font",FONT)
 b.add_theme_font_size_override("font_size",18)
 b.add_theme_color_override("font_color",PALE)
 b.add_theme_color_override("font_hover_color",Color("fff2d1"))
 b.add_theme_color_override("font_focus_color",Color("fff2d1"))
 var normal := StyleBoxFlat.new()
 normal.bg_color = Color(0.10,0.09,0.11,0.93)
 normal.border_color = Color(0.62,0.49,0.31,0.70)
 normal.set_border_width_all(1)
 normal.set_content_margin_all(10)
 var hover := normal.duplicate() as StyleBoxFlat
 hover.bg_color = Color(0.20,0.16,0.15,0.98)
 hover.border_color = GOLD
 b.add_theme_stylebox_override("normal",normal)
 b.add_theme_stylebox_override("hover",hover)
 b.add_theme_stylebox_override("pressed",hover)
 b.add_theme_stylebox_override("focus",hover)
 b.pressed.connect(callback)
 _content.add_child(b)
 return b

func _show_choice() -> void:
 _clear_content()
 _label(_l("THE CYCLE FALLS SILENT", "ЦИКЛ ЗАМИРАЕТ"),115,48,31,PALE)
 _label(_l("The Hollow King has fallen. The crown waits for your answer.","Пустой Король повержен. Корона ждёт твоего решения."),288,60,19,Color("c6b9a9"))
 var first := _button(_l("TAKE THE THRONE", "ЗАНЯТЬ ТРОН"),385,func(): _choose("throne"))
 _button(_l("RELEASE THE DEAD", "ОТПУСТИТЬ МЁРТВЫХ"),453,func(): _choose("release"))
 first.grab_focus()

func _choose(id: String) -> void:
 if chosen != "" or id not in ["throne","release"]: return
 if commit_choice.is_valid() and commit_choice.call(id) != true: return
 chosen = id
 ending_chosen.emit(id)
 _show_epilogue(id)

func _show_epilogue(id: String) -> void:
 _clear_content()
 var throne := id == "throne"
 var title := _l("THE EMPTY THRONE","ПУСТОЙ ТРОН") if throne else _l("RELEASE","ОСВОБОЖДЕНИЕ")
 var body := _l("You take the throne, not to rule, but to hold the door shut.\nYour echoes keep vigil beside you.\nThe dead will sleep. You will not — but you are not alone.","Ты занимаешь трон не ради власти, а чтобы удержать дверь закрытой.\nТвои эха остаются на страже рядом с тобой.\nМёртвые уснут. Ты — нет. Но ты больше не один.") if throne else _l("The crown dissolves into pale light.\nYour echoes bow once, then fade into silence.\nYou walk toward the horizon, and this time you do not look back.","Корона рассыпается бледным светом.\nТвои эха склоняют головы и растворяются в тишине.\nТы идёшь навстречу рассвету и на этот раз не оглядываешься.")
 _label(title,145,52,33,PALE)
 _label(body,285,125,19,Color("d5c9b7"))
 var button := _button(_l("RETURN TO TITLE", "ВЕРНУТЬСЯ В МЕНЮ"),476,_return_pressed)
 button.grab_focus()

# Reopen an already-persisted epilogue without recording a second choice.
func restore_ending(id: String) -> bool:
 if chosen != "" or id not in ["throne","release"] or not is_instance_valid(_content): return false
 chosen = id
 _show_epilogue(id)
 return true

func _return_pressed() -> void:
 if commit_return.is_valid() and commit_return.call() != true: return
 return_to_title.emit()

func show_save_error(message: String) -> void:
 var old := _content.get_node_or_null("SaveError")
 if old: old.queue_free()
 var error_label := _label(message,548,60,16,Color("f2b59b"))
 error_label.name = "SaveError"
