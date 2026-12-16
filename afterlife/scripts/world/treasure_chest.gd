extends Node2D
## Authoritative, non-blocking interactable. Rewards are owned by main.gd.
var opened := false
func _ready() -> void:
 z_index = 4
func _draw() -> void:
 var dark := Color("241e24")
 var wood := Color("624334")
 var gold := Color("b9955d")
 draw_rect(Rect2(-21,-10,42,21),dark)
 draw_rect(Rect2(-18,-8,36,16),wood)
 draw_rect(Rect2(-18,-8,36,16),gold,false,1.5)
 if opened:
  draw_rect(Rect2(-18,-19,36,9),wood)
  draw_rect(Rect2(-18,-19,36,9),gold,false,1.5)
 else:
  draw_rect(Rect2(-18,-12,36,8),wood)
  draw_line(Vector2(-17,-12),Vector2(17,-12),gold,2)
  draw_rect(Rect2(-3,-6,6,6),gold)
