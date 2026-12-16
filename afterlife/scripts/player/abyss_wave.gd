extends Area2D
## Abyssal Wave: cone-ish traveling wave that knocks back.

var dir := Vector2.RIGHT
var from_echo := false
var dmg := 20.0
var speed := 380.0
var life := 0.9
var _hit := []

func _ready() -> void:
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/vfx/abyss_wave.png")
	add_child(spr)
	z_index = 6
	rotation = dir.angle()

func _physics_process(delta: float) -> void:
	global_position += dir * speed * delta
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	for g in ["enemies", "bosses", "hostile_echoes"]:
		for t in get_tree().get_nodes_in_group(g):
			if not is_instance_valid(t) or t.dead or t in _hit:
				continue
			if t.global_position.distance_to(global_position) < 52.0:
				_hit.append(t)
				t.take_damage(dmg, self, {"knockback": dir * 300.0, "heavy": true, "echo": from_echo})
				if t.has_method("apply_knockback"):
					t.apply_knockback(dir * 260.0)
