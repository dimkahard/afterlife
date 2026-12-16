extends RefCounted
## Shared targeting and health-transfer rules for the player and allied Echoes.
const RANGE := 150.0

static func find_target(actor: Node2D):
 if not actor.is_inside_tree(): return null
 var nearest = null
 var best := RANGE
 for target in actor.get_tree().get_nodes_in_group("enemies") + actor.get_tree().get_nodes_in_group("bosses"):
  if not is_instance_valid(target) or target.is_queued_for_deletion() or target.dead: continue
  if target.has_method("_is_ethereal") and target._is_ethereal(): continue
  var distance: float = target.global_position.distance_to(actor.global_position)
  if distance < best:
   nearest = target
   best = distance
 return nearest

static func deal_damage(target, source: Node2D, damage: float, echo := false) -> bool:
 if not is_instance_valid(target) or target.is_queued_for_deletion() or target.dead: return false
 var previous: float = target.hp
 target.take_damage(damage,source,{"drain":true,"echo":echo})
 # A target may reject damage (e.g. an ethereal Wraith); never heal on a miss.
 return is_instance_valid(target) and target.hp < previous
