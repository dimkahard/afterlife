extends MeshInstance3D
## Shared soft visual-only ground shadow. No light shadows, physics, RNG or collisions.
static var shadow_mesh: ArrayMesh
static var shadow_material: StandardMaterial3D
func _ready() -> void:
	if shadow_mesh == null:
		var verts := PackedVector3Array()
		var colors := PackedColorArray()
		const SEGMENTS := 32
		for i in SEGMENTS:
			var a := TAU*float(i)/SEGMENTS
			var b := TAU*float(i+1)/SEGMENTS
			verts.append(Vector3.ZERO)
			verts.append(Vector3(cos(a),0,sin(a)))
			verts.append(Vector3(cos(b),0,sin(b)))
			colors.append(Color(0.015,0.01,0.02,0.40))
			colors.append(Color(0.015,0.01,0.02,0.0))
			colors.append(Color(0.015,0.01,0.02,0.0))
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_COLOR] = colors
		shadow_mesh = ArrayMesh.new()
		shadow_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		shadow_material = StandardMaterial3D.new()
		shadow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shadow_material.vertex_color_use_as_albedo = true
		shadow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shadow_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		shadow_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mesh = shadow_mesh
	material_override = shadow_material
	position.y = 0.018
	scale = Vector3(0.5,1.0,0.34)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
