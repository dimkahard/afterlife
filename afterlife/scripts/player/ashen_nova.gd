extends Node2D
## A single instantaneous pulse. Visual rings do not apply damage a second time.
const RADIUS := 110.0
const DURATION := 0.42
var age := 0.0
var allegiance := "player"

static func cast(source: Node2D, damage: float, side: String) -> void:
 if not is_instance_valid(source) or not is_instance_valid(source.get_parent()): return
 var ring = load("res://scripts/player/ashen_nova.gd").new()
 ring.allegiance = side
 source.get_parent().add_child(ring)
 ring.global_position = source.global_position
 var groups: Array = ["player", "echoes"] if side == "hostile" else ["enemies", "bosses", "hostile_echoes"]
 var seen: Array = []
 for group in groups:
  for target in source.get_tree().get_nodes_in_group(group):
   if not is_instance_valid(target) or target in seen or target == source or target.dead: continue
   seen.append(target)
   if target.global_position.distance_to(source.global_position) > RADIUS: continue
   if target.has_method("_is_ethereal") and target._is_ethereal(): continue
   target.take_damage(damage,source,{"echo":side == "echo", "mirror":side == "hostile", "heavy":true, "nova":true})

func _ready() -> void:
 z_index = 8
 set_process(true)

func _process(dt: float) -> void:
 age += maxf(dt,0.0)
 if age >= DURATION:
  queue_free()
  return
 queue_redraw()

func tint() -> Color:
 if allegiance == "echo": return Color(0.38,0.78,1.0,1.0)
 if allegiance == "hostile": return Color(1.0,0.22,0.24,1.0)
 return Color(1.0,0.57,0.22,1.0)

func _draw() -> void:
 var t := clampf(age / DURATION,0.0,1.0)
 var c := tint()
 draw_circle(Vector2.ZERO,RADIUS,Color(c.r,c.g,c.b,0.12*(1.0-t)))
 draw_arc(Vector2.ZERO,RADIUS,0,TAU,64,Color(c.r,c.g,c.b,0.9*(1.0-t)),3.0,true)
 draw_arc(Vector2.ZERO,RADIUS*(1.0-0.3*t),0,TAU,64,Color(c.r,c.g,c.b,0.5*(1.0-t)),1.0,true)
 for i in 12:
  var d := Vector2.from_angle(TAU*float(i)/12.0)
  draw_line(d*(RADIUS-12),d*RADIUS,Color(c.r,c.g,c.b,0.7*(1.0-t)),2.0,true)
