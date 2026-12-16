extends Control
## Background only; the 3D portrait remains a separate transparent viewport.
func _ready() -> void:
 mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
 var w := size.x
 var h := size.y
 draw_rect(Rect2(Vector2.ZERO,size),Color("09090f"))
 # Restrained halo uses blended circles; darkness stays at the frame edges.
 for r in range(90,10,-8):
  draw_circle(Vector2(w*.5,h*.46),float(r),Color(.29,.23,.16,.012))
 var frame := PackedVector2Array([Vector2(8,h-8),Vector2(8,42),Vector2(w*.5,9),Vector2(w-8,42),Vector2(w-8,h-8),Vector2(8,h-8)])
 draw_polyline(frame,Color("645138"),1.2,true)
 var inner := PackedVector2Array([Vector2(14,h-14),Vector2(14,47),Vector2(w*.5,17),Vector2(w-14,47),Vector2(w-14,h-14)])
 draw_polyline(inner,Color(.56,.44,.29,.32),1.0,true)
 draw_line(Vector2(22,h-15),Vector2(w-22,h-15),Color(.56,.44,.29,.28),1)
