extends Node3D
## Visual gate only; the arena controls availability and distance to enter.
## Coordinates and collision of the fixed 2D room do not change.
var curtain: Node3D
var locked_seal: MeshInstance3D
var folds: Array[MeshInstance3D] = []
var floor_mist: MeshInstance3D
var elapsed := 0.0
var available := false

func _material(color: Color, emission := false, transparent := false) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = color
 m.roughness = 0.92
 m.cull_mode = BaseMaterial3D.CULL_DISABLED
 if transparent:
  m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
  m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
 if emission:
  m.emission_enabled = true
  m.emission = color
  m.emission_energy_multiplier = 0.65
 return m

func _box(parent: Node3D, label: String, pos: Vector3, size_: Vector3, mat: Material) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 var shape := BoxMesh.new()
 shape.size = size_
 n.mesh = shape
 n.position = pos
 n.material_override = mat
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n

func _ready() -> void:
 name = "BossFogGate"
 var stone := _material(Color("3b3940"))
 var edge := _material(Color("706962"))
 var bronze := _material(Color("a49370"))
 var fog := _material(Color(0.67,0.70,0.71,0.24),true,true)
 var wisps := _material(Color(0.90,0.89,0.78,0.14),true,true)
 var seal := _material(Color("a55a46"),true)
 for side in [-1.0,1.0]:
  _box(self,"Stone jamb",Vector3(0,1.0,side*1.0),Vector3(0.38,2.0,0.32),stone)
  _box(self,"Carved base",Vector3(0,0.16,side*1.0),Vector3(0.48,0.32,0.46),edge)
  _box(self,"Capstone",Vector3(0,1.95,side*1.0),Vector3(0.50,0.18,0.46),edge)
  _box(self,"Jamb ornament",Vector3(-0.20,1.05,side*1.0),Vector3(0.025,0.85,0.055),bronze)
 _box(self,"Lintel",Vector3(0,2.10,0),Vector3(0.40,0.20,2.30),stone)
 _box(self,"Lintel rim",Vector3(-0.22,2.12,0),Vector3(0.04,0.06,2.16),bronze)
 _box(self,"Threshold",Vector3(0,0.035,0),Vector3(0.55,0.07,1.78),edge)
 curtain = Node3D.new()
 curtain.name = "AnimatedFog"
 add_child(curtain)
 _box(curtain,"Misty veil",Vector3(0,1.03,0),Vector3(0.035,1.90,1.70),fog)
 # The wall veil is viewed almost edge-on from the top-down camera. A
 # translucent, animated floorward plume makes the threshold visible without
 # pretending it is a collider or covering any combat warning.
 floor_mist = MeshInstance3D.new()
 floor_mist.name = "TopDownMist"
 var mist_plane := PlaneMesh.new()
 mist_plane.size = Vector2(1.50,2.05)
 floor_mist.mesh = mist_plane
 floor_mist.position = Vector3(-0.42,0.055,0)
 floor_mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mist_shader := Shader.new()
 mist_shader.code = """shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
void fragment() {
 vec2 p = UV;
 float envelope = smoothstep(0.0, 0.18, p.x) * (1.0 - smoothstep(0.72, 1.0, p.x));
 envelope *= smoothstep(0.0, 0.12, p.y) * (1.0 - smoothstep(0.88, 1.0, p.y));
 float a = sin(p.y*31.0 + sin(p.x*9.0 - TIME*1.2)*2.0 + TIME*2.0);
 float b = sin(p.y*17.0 - p.x*13.0 + TIME*1.15);
 float wisp = pow(clamp(0.5 + 0.28*a + 0.22*b, 0.0, 1.0), 2.0);
 ALBEDO = vec3(0.86, 0.83, 0.72);
 ALPHA = envelope * (0.10 + 0.48*wisp);
}
"""
 var mist_material := ShaderMaterial.new()
 mist_material.shader = mist_shader
 floor_mist.material_override = mist_material
 curtain.add_child(floor_mist)
 for i in 9:
  var strand := _box(curtain,"Veil fold %d" % i,Vector3(-0.025,1.03,-0.74+float(i)*0.185),Vector3(0.018,1.75,0.11),wisps)
  folds.append(strand)
 locked_seal = _box(self,"Sealed sigil",Vector3(-0.04,1.1,0),Vector3(0.045,0.55,0.07),seal)
 var cross := _box(locked_seal,"Crossbar",Vector3(0,0,0),Vector3(0.05,0.07,0.46),seal)
 cross.rotation.x = PI/4.0
 visible = false

func sync(arena, dt: float) -> void:
 elapsed += maxf(0.0,dt)
 visible = not arena.boss_test and arena.game.room_index in [1,4,7,10]
 if not visible: return
 position = arena.to_3d(arena.BOSS_GATE_POSITION)
 available = arena.game.room_cleared and arena.game.pending_rewards.is_empty() and not (arena.persistent_run and arena.game.room_index >= arena.LAST_MAIN_ROOM)
 curtain.visible = true
 locked_seal.visible = not available
 if available:
  for i in folds.size():
   folds[i].position.z = -0.74+float(i)*0.185+0.035*sin(elapsed*1.4+float(i)*0.9)
   folds[i].scale.y = 0.95+0.05*sin(elapsed*1.7+float(i)*0.7)
