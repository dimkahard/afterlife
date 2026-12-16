extends RefCounted
## Common collision/feedback rules for the player and friendly recorded Echoes.
## Eligibility is explicit: unknown damage types cannot accidentally be parried.
const DURATION := 0.42
const WINDOW := 0.16
const COST := 16.0
const ARC := 1.05

static func try_block(actor: Node2D, source, info: Dictionary, aim: float) -> bool:
 if not info.get("parryable",false) or not is_instance_valid(source) or not source is Node2D: return false
 var delta: Vector2 = source.global_position - actor.global_position
 if delta.length_squared() < 0.01 or absf(wrapf(delta.angle()-aim,-PI,PI)) > ARC: return false
 # Boss reactions are deliberately shorter; only explicitly tagged melee
 # reaches this path, not a dash, zone or projectile.
 if "stagger" in source:
  var duration := 0.22 if source.is_in_group("bosses") else 0.45
  source.stagger = maxf(source.stagger,duration)
 AudioMgr.sfx("parry",0.05)
 var impact = preload("res://scripts/vfx/impact_feedback.gd").new()
 impact.tint = Color(0.72,0.90,1.0,1.0)
 impact.direction = delta.normalized()
 actor.get_parent().add_child(impact)
 impact.global_position = actor.global_position + delta.normalized()*14.0
 return true
