extends Node2D
## Phantom Blade: seeking spectral blade from Phantom Blade ability.

var from_echo := false
var dmg := 15.0
var target = null
var dir := Vector2.RIGHT
var speed := 420.0
var life := 1.2
var _hit := false

func _ready() -> void:
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/vfx/slash.png")
	spr.modulate = Color(0.7, 0.85, 1.0, 0.9)
	add_child(spr)
	z_index = 6
	rotation = dir.angle()

func _physics_process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if target and is_instance_valid(target) and not target.dead:
		var to: Vector2 = target.global_position - global_position
		dir = dir.slerp(to.normalized(), 8.0 * delta)
	rotation = dir.angle()
	global_position += dir * speed * delta
	if _hit:
		return
	var groups := ["enemies", "bosses", "hostile_echoes"]
	for g in groups:
		for t in get_tree().get_nodes_in_group(g):
			if not is_instance_valid(t) or t.dead:
				continue
			if t.global_position.distance_to(global_position) < 24.0:
				t.take_damage(dmg, self, {"echo": from_echo})
				_hit = true
				queue_free()
				return
