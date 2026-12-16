extends RefCounted
## Only observes the authoritative fighter state. +Z on the models is forward.
## Never changes AI targets, attacks, physics, recordings, or gameplay RNG.
static func valid_target(candidate) -> bool:
 if not is_instance_valid(candidate) or candidate.is_queued_for_deletion(): return false
 if candidate.dead: return false
 if candidate.is_in_group("echoes") and candidate.dispersed: return false
 return true

static func direction(source, state: String) -> Vector2:
 # Freeze at death; do not make a fallen enemy rotate to follow a target.
 if state == "death": return Vector2.ZERO
 # Windup and recovery display the same point already committed in combat.
 if state in ["windup", "recover"]: return source.attack_point - source.global_position
 # A committed dash moves in this direction, even if the target runs away.
 if state == "dash" and source.dash_direction.length_squared() > 0.0001:
  return source.dash_direction
 var target = source.target
 if not valid_target(target):
  # On the first render an enemy may not yet have had an AI physics tick.
  # Mirror the actual nearest-live-target rule for presentation only.
  target = null
  if source.is_inside_tree():
   var nearest := INF
   for candidate in source.get_tree().get_nodes_in_group("player") + source.get_tree().get_nodes_in_group("echoes"):
    if not valid_target(candidate): continue
    var distance: float = source.global_position.distance_squared_to(candidate.global_position)
    if distance < nearest:
     nearest = distance
     target = candidate
 if valid_target(target): return target.global_position - source.global_position
 return Vector2.ZERO
