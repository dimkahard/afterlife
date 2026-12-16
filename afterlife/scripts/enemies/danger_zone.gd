extends Node2D
## Stationary warning followed by a single delayed area hit.
var radius := 75.0
var delay := 0.8
var damage := 20.0
var source
var elapsed := 0.0
var exploded := false
var echo_damage_mult := 1.0
var echo_dispersal := 3.0
var warning_color := Color(1.0, 0.32, 0.24, 0.85)
func _physics_process(dt: float) -> void:
	# Telegraphs are cancelled if the attacker dies and pause while staggered.
	if not exploded and source != null and source != self:
		if not is_instance_valid(source):
			queue_free()
			return
		if "dead" in source and source.dead:
			queue_free()
			return
		if "stagger" in source and source.stagger > 0.0: return
	elapsed += dt
	if not exploded and elapsed >= delay:
		exploded = true
		for victim in get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("echoes"):
			if not is_instance_valid(victim) or victim.dead: continue
			if victim.global_position.distance_to(global_position) <= radius:
				var echo_victim := victim.is_in_group("echoes")
				victim.take_damage(damage * (echo_damage_mult if echo_victim else 1.0), source if is_instance_valid(source) else self, {"area": true})
				if echo_victim and is_instance_valid(victim) and not victim.dead: victim.disperse(echo_dispersal)
		AudioMgr.sfx("hit", 0.08, -3)
	if elapsed >= delay + 0.25: queue_free()
	queue_redraw()
func _draw() -> void:
	if not exploded:
		draw_circle(Vector2.ZERO, radius, Color(0.8, 0.12, 0.13, 0.10 + 0.16 * elapsed / maxf(delay, 0.1)))
		draw_arc(Vector2.ZERO, radius, 0, TAU, 48, warning_color, 3)
		var progress := clampf(elapsed / maxf(delay, 0.1), 0.0, 1.0)
		draw_arc(Vector2.ZERO, radius * 0.82, -PI/2, -PI/2 + TAU * progress, 40, warning_color, 2)
		# Border ticks communicate a hazard even when colour differences are subtle.
		for i in 12:
			var dir := Vector2.from_angle(TAU * float(i)/12.0)
			draw_line(dir*radius*0.91,dir*radius,Color(warning_color.r,warning_color.g,warning_color.b,0.58),1.5)
	else:
		draw_circle(Vector2.ZERO, radius, Color(1.0, 0.5, 0.25, 0.4 * (1.0 - (elapsed - delay) / 0.25)))
