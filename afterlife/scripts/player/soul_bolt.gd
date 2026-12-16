extends Area2D
## Soul bolt projectile (player).

var dir := Vector2.RIGHT
var speed := 500.0
var from_echo := false
var dmg := 10.0
var from_player := true
var pierce := false
var life := 2.0
var _hit_set := []

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 7.0
	cs.shape = c
	add_child(cs)

	var spr := Sprite2D.new()
	spr.texture = load("res://assets/vfx/soul_bolt.png")
	add_child(spr)

	rotation = dir.angle()
	z_index = 6

func _physics_process(delta: float) -> void:
	var start := global_position
	var step := minf(delta, maxf(0.0, life))
	var end := start + dir * speed * step
	global_position = end
	life -= delta
	# Sweep the travelled segment, so fast projectiles cannot tunnel at low FPS.
	var groups := ["enemies", "bosses", "hostile_echoes"] if from_player else ["player", "echoes"]
	var targets: Array[Dictionary] = []
	var segment := end - start
	var length_squared := segment.length_squared()
	for g in groups:
		for t in get_tree().get_nodes_in_group(g):
			if not is_instance_valid(t) or t.dead or t in _hit_set: continue
			if t.is_in_group("echoes") and t.dispersed: continue
			var fraction := clampf((t.global_position-start).dot(segment) / length_squared, 0.0, 1.0) if length_squared > 0.0001 else 0.0
			var nearest := start + segment * fraction
			if t.global_position.distance_to(nearest) < 18.0:
				targets.append({"node":t, "at":fraction})
	targets.sort_custom(func(a,b): return a.at < b.at)
	for hit in targets:
		var target = hit.node
		if not is_instance_valid(target) or target.dead or target in _hit_set: continue
		if target.has_method("take_damage"): target.take_damage(dmg, self, {"ranged": true, "echo": from_echo})
		_hit_set.append(target)
		if not pierce:
			global_position = start + segment * float(hit.at)
			_explode()
			return
	if life <= 0.0: queue_free()

func _explode() -> void:
	var v := preload("res://scripts/vfx/floating_vfx.gd").new()
	v.kind = "spark"
	get_parent().add_child(v)
	v.global_position = global_position
	queue_free()
