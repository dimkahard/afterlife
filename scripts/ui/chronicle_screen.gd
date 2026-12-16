extends Control
## Read-only chronicle over an already-paused game; the host owns pause state.
signal close_requested
const Entries = preload("res://scripts/game/chronicle_entries.gd")
const FONT = preload("res://assets/fonts/DejaVuSerif.ttf")
var flags: Dictionary = {}
var selected := 0
var detail_title: Label
var detail_body: Label
var buttons: Array[Button] = []

func _ready() -> void:
 name = "ChronicleScreen"
 process_mode = Node.PROCESS_MODE_ALWAYS
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter = Control.MOUSE_FILTER_STOP
 var bg := ColorRect.new()
 bg.color = Color("0c0c13")
 bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 bg.mouse_filter = Control.MOUSE_FILTER_STOP
 add_child(bg)
 var panel := Panel.new()
 panel.position = Vector2(55,32)
 panel.size = Vector2(1170,654)
 panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var panel_style := StyleBoxFlat.new()
 panel_style.bg_color = Color("111018")
 panel_style.border_color = Color("69573f")
 panel_style.set_border_width_all(1)
 panel.add_theme_stylebox_override("panel",panel_style)
 add_child(panel)
 var rule := ColorRect.new()
 rule.position = Vector2(76,140)
 rule.size = Vector2(1128,1)
 rule.color = Color("6b573e")
 rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(rule)
 _label(Settings.l("CHRONICLE OF THE ECHOES","ЛЕТОПИСЬ ОТГОЛОСКОВ"),Vector2(76,48),Vector2(1100,50),30,Color("e6dbc8"))
 _label(Settings.l("Fragments appear as you reach each region.","Свидетельства открываются по мере путешествия."),Vector2(76,105),Vector2(1100,35),16,Color("ac9c86"))
 for i in Entries.ENTRIES.size():
  var entry: Dictionary = Entries.ENTRIES[i]
  var unlocked: bool = Entries.is_unlocked(flags,entry)
  var b := Button.new()
  b.name = "Entry%d" % i
  b.position = Vector2(76,160+i*69)
  b.size = Vector2(370,54)
  b.text = Settings.l(entry.en_title,entry.ru_title) if unlocked else Settings.l("???  ·  NOT YET DISCOVERED","???  ·  ЕЩЁ НЕ ОТКРЫТО")
  b.disabled = not unlocked
  _style_button(b)
  b.add_theme_font_override("font",FONT)
  b.add_theme_font_size_override("font_size",16)
  b.pressed.connect(_select.bind(i))
  add_child(b)
  buttons.append(b)
 detail_title = _label("",Vector2(500,160),Vector2(690,45),22,Color("d7bd8b"))
 detail_title.name = "EntryTitle"
 detail_body = _label("",Vector2(500,225),Vector2(690,300),19,Color("e3d7c5"))
 detail_body.name = "EntryBody"
 detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 var close := Button.new()
 close.name = "CloseButton"
 close.position = Vector2(76,605)
 close.size = Vector2(240,48)
 close.text = Settings.l("BACK TO PAUSE","НАЗАД К ПАУЗЕ")
 _style_button(close)
 close.add_theme_font_override("font",FONT)
 close.add_theme_font_size_override("font_size",16)
 close.pressed.connect(func(): close_requested.emit())
 add_child(close)
 var chosen := -1
 for i in Entries.ENTRIES.size():
  if Entries.is_unlocked(flags,Entries.ENTRIES[i]):
   chosen = i
   break
 if chosen >= 0:
  _select(chosen)
  buttons[chosen].grab_focus()
 else:
  detail_title.text = Settings.l("NO FRAGMENTS YET","СВИДЕТЕЛЬСТВ ПОКА НЕТ")
  detail_body.text = Settings.l("Enter the catacombs to begin the chronicle.","Войдите в катакомбы, чтобы начать летопись.")
  close.grab_focus()

func _select(index: int) -> void:
 if index < 0 or index >= Entries.ENTRIES.size(): return
 var entry: Dictionary = Entries.ENTRIES[index]
 if not Entries.is_unlocked(flags,entry): return
 selected = index
 detail_title.text = Settings.l(entry.en_title,entry.ru_title)
 detail_body.text = Settings.l(entry.en,entry.ru)

func _label(text: String, at: Vector2, extent: Vector2, size_: int, color: Color) -> Label:
 var l := Label.new()
 l.text = text
 l.position = at
 l.size = extent
 l.add_theme_font_override("font",FONT)
 l.add_theme_font_size_override("font_size",size_)
 l.add_theme_color_override("font_color",color)
 l.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(l)
 return l

func _style_button(button: Button) -> void:
 var normal := StyleBoxFlat.new()
 normal.bg_color = Color("1d1920")
 normal.border_color = Color("66543d")
 normal.set_border_width_all(1)
 normal.set_content_margin_all(8)
 var focus := normal.duplicate() as StyleBoxFlat
 focus.bg_color = Color("30251f")
 focus.border_color = Color("d1aa6b")
 var disabled := normal.duplicate() as StyleBoxFlat
 disabled.bg_color = Color("15141b")
 disabled.border_color = Color("35303a")
 button.add_theme_stylebox_override("normal",normal)
 button.add_theme_stylebox_override("hover",focus)
 button.add_theme_stylebox_override("focus",focus)
 button.add_theme_stylebox_override("pressed",focus)
 button.add_theme_stylebox_override("disabled",disabled)
 button.add_theme_color_override("font_color",Color("dfd4c3"))
 button.add_theme_color_override("font_disabled_color",Color("77717a"))
