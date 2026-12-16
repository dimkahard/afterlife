extends Control
## Permanent skill tree, built from lightweight vector art (no external textures).
const TreeData = preload("res://scripts/skills/skill_tree.gd")
var on_back: Callable
var selected := "iron_root"
var detail_title: Label
var detail_text: Label
var detail_state: Label
var buy: Button
var balance: Label
var node_buttons := {}
var font_: Font
var gold := Color("c5a66e")
var parchment := Color("e4d6bd")
var muted := Color("8e8c8b")
var branch_colors := [Color("ba7764"), Color("87a9c3"), Color("98b7a7")]

func _ready() -> void:
 size = Vector2(1280,720)
 font_ = load("res://assets/fonts/DejaVuSerif.ttf")
 var heading := _label(Settings.l("THE THREE PATHS", "ТРИ ПУТИ"),Vector2(68,30),30,Vector2(750,45))
 heading.add_theme_color_override("font_color",Color("eee0c8"))
 _label(Settings.l("PERMANENT SKILLS  /  KEEP YOUR ECHOES", "ПОСТОЯННЫЕ НАВЫКИ  /  СОХРАНИТЕ СВОИ ЭХО"),Vector2(70,76),13,Vector2(750,25))
 balance = _label("",Vector2(870,98),16,Vector2(335,28))
 detail_title = _label("",Vector2(875,178),24,Vector2(310,80))
 detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 detail_text = _label("",Vector2(875,275),17,Vector2(310,175))
 detail_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 detail_state = _label("",Vector2(875,463),15,Vector2(310,58))
 detail_state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 buy = Button.new()
 buy.position = Vector2(866,552)
 buy.size = Vector2(325,48)
 buy.pressed.connect(_buy_selected)
 add_child(buy)
 var back := Button.new()
 back.text = Settings.l("BACK", "НАЗАД")
 back.position = Vector2(70,635)
 back.size = Vector2(210,44)
 back.pressed.connect(func(): if on_back.is_valid(): on_back.call())
 add_child(back)
 for id in TreeData.ORDER:
  var b := Button.new()
  b.name = "Node_"+id
  b.position = _node_pos(id)-Vector2(45,45)
  b.size = Vector2(90,90)
  b.focus_mode = Control.FOCUS_ALL
  b.flat = true
  b.tooltip_text = _name(id)
  b.pressed.connect(_select.bind(id))
  b.focus_entered.connect(_focus_node.bind(id))
  add_child(b)
  node_buttons[id] = b
 _refresh()

func _label(text: String, pos: Vector2, size_: int, extent: Vector2) -> Label:
 var label := Label.new()
 label.position = pos
 label.size = extent
 label.text = text
 label.add_theme_font_override("font",font_)
 label.add_theme_font_size_override("font_size",size_)
 label.add_theme_color_override("font_color",parchment)
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(label)
 return label

func _name(id: String) -> String:
 return str(TreeData.NODES[id]["ru" if Settings.language == "ru" else "en"])

func _node_pos(id: String) -> Vector2:
 var d: Dictionary = TreeData.NODES[id]
 return Vector2(185.0 + int(d.branch)*245.0, 205.0 + int(d.tier)*110.0)

func _select(id: String) -> void:
 selected = id
 _refresh()
func _focus_node(id: String) -> void:
 selected = id
 _refresh()
func _buy_selected() -> void:
 GameState.learn_skill(selected)
 _refresh()

func _refresh() -> void:
 var d: Dictionary = TreeData.NODES[selected]
 var ru: bool = Settings.language == "ru"
 balance.text = Settings.l("SHARDS: %d", "ОСКОЛКИ: %d") % GameState.shards()
 detail_title.text = _name(selected)
 detail_text.text = str(d["desc_ru" if ru else "desc_en"])
 var learned: bool = GameState.skill_learned(selected)
 var legacy: bool = not str(d.get("ability","")).is_empty() and d["ability"] in SaveSys.meta().get("legacy_skill_abilities",[])
 var parent: String = d.requires
 if legacy and not learned:
  detail_state.text = Settings.l("AVAILABLE FROM OLD SAVE", "ДОСТУПНО В СТАРОМ СОХРАНЕНИИ")
 elif learned:
  detail_state.text = Settings.l("LEARNED  /  PERMANENT", "ИЗУЧЕНО  /  НАВСЕГДА")
 elif not parent.is_empty() and not GameState.skill_requirement_met(parent):
  detail_state.text = Settings.l("REQUIRES: ", "ТРЕБУЕТСЯ: ")+_name(parent)
 elif GameState.shards() < int(d.cost):
  detail_state.text = Settings.l("NOT ENOUGH SHARDS", "НЕДОСТАТОЧНО ОСКОЛКОВ")
 else:
  detail_state.text = Settings.l("AVAILABLE TO LEARN", "МОЖНО ИЗУЧИТЬ")
 buy.text = Settings.l("LEARN  ·  %d SHARDS", "ИЗУЧИТЬ  ·  %d ОСКОЛКОВ") % int(d.cost)
 buy.disabled = not GameState.can_learn_skill(selected)
 queue_redraw()

func _draw() -> void:
 draw_rect(Rect2(0,0,1280,720),Color("101116"))
 draw_rect(Rect2(42,119,765,487),Color("181a20"))
 draw_rect(Rect2(42,119,765,487),Color("62543e"),false,1.0)
 draw_rect(Rect2(841,126,370,487),Color("19191e"))
 draw_rect(Rect2(841,126,370,487),Color("8b7452"),false,1.0)
 draw_line(Vector2(70,112),Vector2(1208,112),Color("675840"),1.0)
 # Gothic arch frames and linked tiers, all purely decorative.
 for branch in 3:
  var x: float = 185.0+branch*245.0
  var c: Color = branch_colors[branch]
  draw_line(Vector2(x-93,570),Vector2(x-93,181),Color(c.r,c.g,c.b,0.22),1.0)
  draw_line(Vector2(x+93,570),Vector2(x+93,181),Color(c.r,c.g,c.b,0.22),1.0)
  draw_line(Vector2(x-93,181),Vector2(x,139),Color(c.r,c.g,c.b,0.30),1.0)
  draw_line(Vector2(x,139),Vector2(x+93,181),Color(c.r,c.g,c.b,0.30),1.0)
  for id in TreeData.ORDER:
   var item: Dictionary = TreeData.NODES[id]
   if int(item.branch) != branch or int(item.tier) == 0: continue
   var p: Vector2 = _node_pos(id)
   var lit: bool = GameState.skill_requirement_met(str(item.requires))
   draw_line(p-Vector2(0,68),p-Vector2(0,42),c if lit else Color("44444a"),2.0)
  var branch_name: String = [["BLOOD","КРОВЬ"],["SOUL","ДУША"],["ECHO","ЭХО"]][branch][1 if Settings.language == "ru" else 0]
  draw_string(font_,Vector2(x-72,163),branch_name,HORIZONTAL_ALIGNMENT_CENTER,144,15,c)
 for id in TreeData.ORDER:
  var d: Dictionary = TreeData.NODES[id]
  var p := _node_pos(id)
  var c: Color = branch_colors[int(d.branch)]
  var learned: bool = GameState.skill_learned(id) or (not str(d.get("ability","")).is_empty() and d["ability"] in SaveSys.meta().get("legacy_skill_abilities",[]))
  var unlocked: bool = GameState.skill_requirement_met(str(d.requires))
  var border: Color = c if learned else (Color("b7a27c") if unlocked else Color("55545a"))
  draw_circle(p,39,Color("101218"))
  draw_arc(p,39,0,TAU,48,border,2.0,true)
  draw_arc(p,33,0,TAU,48,Color(border.r,border.g,border.b,0.4),1.0,true)
  if selected == id:
   draw_arc(p,45,0,TAU,48,Color("f0dca6"),2.0,true)
   draw_colored_polygon(PackedVector2Array([p+Vector2(0,-52),p+Vector2(4,-47),p+Vector2(0,-42),p+Vector2(-4,-47)]),gold)
  _icon(str(d.icon),p,c if unlocked or learned else Color("666770"))
  var title := _name(id)
  draw_rect(Rect2(p.x-99,p.y+42,198,18),Color("181a20"))
  draw_string(font_,Vector2(p.x-105,p.y+56),title,HORIZONTAL_ALIGNMENT_CENTER,210,13,parchment if unlocked or learned else muted)
  if learned: draw_circle(p+Vector2(28,28),4,Color("d0bb80"))
 draw_string(font_,Vector2(868,158),Settings.l("SELECTED PATH", "ВЫБРАННЫЙ ПУТЬ"),HORIZONTAL_ALIGNMENT_LEFT,-1,12,gold)
 draw_string(font_,Vector2(70,625),Settings.l("Skills persist after death. Active skills are equipped before a run.","Навыки сохраняются после смерти. Активные умения выбираются перед забегом."),HORIZONTAL_ALIGNMENT_LEFT,745,12,muted)

func _icon(kind: String, p: Vector2, c: Color) -> void:
 # Nine original vector emblems, legible at gameplay UI scale.
 match kind:
  "heart", "blood":
   draw_circle(p+Vector2(-7,-5),8,c); draw_circle(p+Vector2(7,-5),8,c)
   draw_colored_polygon(PackedVector2Array([p+Vector2(-15,-3),p+Vector2(15,-3),p+Vector2(0,17)]),c)
   if kind == "blood": draw_line(p+Vector2(0,-11),p+Vector2(0,10),Color("251d24"),3)
  "shield":
   draw_colored_polygon(PackedVector2Array([p+Vector2(-15,-14),p+Vector2(15,-14),p+Vector2(12,7),p+Vector2(0,18),p+Vector2(-12,7)]),c)
   draw_line(p+Vector2(0,-11),p+Vector2(0,13),Color("292a2f"),2)
  "wind":
   for y in [-7,0,7]: draw_arc(p+Vector2(-2,y),12,-2.3,0.25,20,c,2.0,true)
  "soul", "drain":
   draw_colored_polygon(PackedVector2Array([p+Vector2(0,-18),p+Vector2(12,0),p+Vector2(0,18),p+Vector2(-12,0)]),c)
   draw_line(p+Vector2(0,-12),p+Vector2(0,12),Color("25343a"),2)
   if kind == "drain": draw_arc(p,23,0.4,4.4,28,c,2,true)
  "nova":
   draw_circle(p,7,c)
   for i in 8:
    var ray := Vector2.from_angle(TAU*float(i)/8.0)
    draw_line(p+ray*12,p+ray*20,c,2.5,true)
  "wave":
   for r in [8,14,20]: draw_arc(p+Vector2(-9,0),r,-1.1,1.1,20,c,2.5,true)
  "echo":
   draw_circle(p+Vector2(0,-8),6,c)
   draw_arc(p+Vector2(0,15),16,3.3,6.1,24,c,3,true)
  "bond":
   draw_arc(p+Vector2(-7,0),10,-2.5,2.5,24,c,3,true)
   draw_arc(p+Vector2(7,0),10,0.6,5.6,24,c,3,true)
