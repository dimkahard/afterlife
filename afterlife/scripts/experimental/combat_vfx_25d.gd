extends MeshInstance3D
## Visual projection of existing 2D hit and blood events, not new damage.
## Reuses source ages/drops; no random calls, physics objects or persistent marks.
var geometry := ImmediateMesh.new()
var material := StandardMaterial3D.new()
var blood_quads := 0
var spark_quads := 0
var nova_quads := 0

func _ready() -> void:
	mesh = geometry
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _triangle(a: Vector3,b: Vector3,c: Vector3,color: Color) -> void:
	geometry.surface_set_color(color)
	geometry.surface_add_vertex(a)
	geometry.surface_add_vertex(b)
	geometry.surface_add_vertex(c)

func _quad(center: Vector3, x: Vector3, y: Vector3, color: Color) -> void:
	var a := center-x-y
	var b := center+x-y
	var c := center+x+y
	var d := center-x+y
	_triangle(a,b,c,color)
	_triangle(a,c,d,color)

func rebuild(arena, camera: Camera3D) -> void:
	blood_quads = 0
	spark_quads = 0
	nova_quads = 0
	geometry.clear_surfaces()
	geometry.surface_begin(Mesh.PRIMITIVE_TRIANGLES,material)
	if is_instance_valid(arena.game) and is_instance_valid(arena.game.world):
		for source in arena.game.world.get_children():
			if source.is_queued_for_deletion(): continue
			if source.get_script() == preload("res://scripts/vfx/blood.gd") and Settings.blood_enabled:
				_add_blood(source,arena,camera)
			elif source.get_script() == preload("res://scripts/vfx/impact_feedback.gd"):
				_add_sparks(source,arena,camera)
			elif source.get_script() == preload("res://scripts/player/ashen_nova.gd"):
				_add_nova(source,arena,camera)
	# A transparent degenerate triangle keeps the surface legal on quiet frames.
	_triangle(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Color(0,0,0,0))
	geometry.surface_end()

func _add_blood(source, arena, camera: Camera3D) -> void:
	var age: float = maxf(float(source.age),0.0)
	var fade := clampf((8.0-age)/3.0,0.0,1.0)
	var spread := minf(age*2.0,1.0)
	var right := camera.global_basis.x.normalized()
	var up := camera.global_basis.y.normalized()
	for i in source.drops.size():
		var drop: Dictionary = source.drops[i]
		var velocity: Vector2 = drop.velocity
		var ground_point: Vector2 = source.global_position + velocity*spread*0.30
		var radius: float = maxf(float(drop.size)/64.0*1.35,0.025)
		var ground: Vector3 = arena.to_3d(ground_point,0.027)
		_quad(ground,Vector3(radius,0,0),Vector3(0,0,radius*0.65),Color(0.38,0.025,0.035,0.74*fade))
		blood_quads += 1
		# Flecks exist only while the same 2D blood source is in its initial burst.
		if age < 0.35:
			var t := clampf(age/0.35,0.0,1.0)
			var loft := 0.16 + sin(t*PI)*0.35
			# In-flight drops travel farther than the settled stain; this is
			# still derived from the source's existing velocity, never RNG.
			var air_point: Vector2 = source.global_position + velocity*(0.08+0.32*t)
			var airborne: Vector3 = arena.to_3d(air_point,loft + 0.35) + camera.global_basis.z.normalized()*0.32
			var size := radius * (0.55-0.20*t)
			_quad(airborne,right*size,up*size,Color(0.95,0.13,0.10,0.90*(1.0-t)))
			blood_quads += 1

func _add_sparks(source, arena, camera: Camera3D) -> void:
	var t: float = clampf(float(source.age)/float(source.DURATION),0.0,1.0)
	var d: Vector2 = source.direction.normalized() if source.direction.length_squared() > 0.001 else Vector2.RIGHT
	var right := camera.global_basis.x.normalized()
	var up := camera.global_basis.y.normalized()
	for i in 7:
		var ray := Vector2.from_angle(d.angle()+TAU*float(i)/7.0)
		var p: Vector2 = source.global_position + ray * (18.0+27.0*t)
		var pos: Vector3 = arena.to_3d(p,0.85+0.16*sin(t*PI)) + camera.global_basis.z.normalized()*0.35
		var size := (0.022 if i%2 == 0 else 0.015)*(1.0-0.4*t)
		var color: Color = source.tint
		color.a *= 1.0-t
		_quad(pos,right*size,up*size*3.0,color)
		spark_quads += 1

func _add_nova(source, arena, camera: Camera3D) -> void:
	# Same instantaneous hit radius and lifetime as the authoritative 2D effect.
	var t: float = clampf(source.age/source.DURATION,0.0,1.0)
	var color: Color = source.tint()
	var fade := 1.0-t
	var radius: float = source.RADIUS
	for i in 48:
		var angle := TAU*(float(i)+0.5)/48.0
		var v := Vector2.from_angle(angle)
		var center: Vector3 = arena.to_3d(source.global_position+v*radius,0.08)
		var radial := Vector3(v.x,0,v.y)
		var tangent := Vector3(-v.y,0,v.x)
		_quad(center,radial*(0.045+0.03*fade),tangent*0.115,Color(color.r,color.g,color.b,0.48*fade))
		nova_quads += 1
	var right := camera.global_basis.x.normalized()
	var up := camera.global_basis.y.normalized()
	for i in 12:
		var v := Vector2.from_angle(TAU*float(i)/12.0)
		var center: Vector3 = arena.to_3d(source.global_position+v*radius*(0.54+0.26*t),0.2+0.48*t)
		_quad(center,right*0.025,up*(0.08+0.05*fade),Color(color.r,color.g,color.b,0.85*fade))
		nova_quads += 1
