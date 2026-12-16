extends Node2D
## Short-lived, capped visual-only blood; never changes collisions or recordings.
var age := 0.0
var drops: Array[Dictionary] = []
var intensity := 1.0
func _ready() -> void:
	add_to_group("blood_fx")
	z_index = -1
	# Isolate cosmetic scatter from the global gameplay RNG (e.g. critical hits).
	# The instance ID varies the cosmetic pattern but is never saved or used in combat.
	var visual_rng := RandomNumberGenerator.new()
	visual_rng.seed = int(get_instance_id()) ^ 49584127
	for i in 12:
		var angle := visual_rng.randf_range(0, TAU)
		drops.append({"velocity": Vector2.from_angle(angle) * visual_rng.randf_range(22.0, 100.0) * intensity, "size": visual_rng.randf_range(1.5,3.5)})
	var existing := get_tree().get_nodes_in_group("blood_fx").filter(func(node): return not node.is_queued_for_deletion())
	while existing.size() > 32:
		existing.pop_front().queue_free()
func _process(delta: float) -> void:
	age += delta
	if age >= 8.0:
		queue_free()
		return
	queue_redraw()
func _draw() -> void:
	var fade := clampf((8.0-age)/3.0,0.0,1.0)
	var spread := minf(age * 2.0,1.0)
	for drop in drops:
		var offset: Vector2 = drop["velocity"] * spread * 0.30
		var size_: float = drop["size"] * (1.0 if age < 0.5 else 0.8)
		draw_rect(Rect2(offset,Vector2(size_,size_)),Color(0.40,0.025,0.04,0.78*fade))
		if age < 0.35: draw_rect(Rect2(offset + Vector2(-1,-1),Vector2(2,2)),Color(0.8,0.12,0.10,0.8))
