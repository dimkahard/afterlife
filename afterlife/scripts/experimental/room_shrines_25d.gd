extends Node3D
## Visual proxies only; the existing 2D room owns interaction and rewards.
static var meshes := {}
static var materials := {}
var hearth_root: Node3D
var altar_root: Node3D
var embers: Node3D
var altar_rune: MeshInstance3D
var hearth_light: OmniLight3D
var sparks: Array[MeshInstance3D] = []
var elapsed := 0.0

static func material(key: String, color: Color, emission := false) -> StandardMaterial3D:
 if materials.has(key): return materials[key]
 var m := StandardMaterial3D.new()
 m.albedo_color = color
 m.roughness = 0.85
 if emission:
  m.emission_enabled = true
  m.emission = color
  m.emission_energy_multiplier = 1.2
 materials[key] = m
 return m
static func mesh(key: String, kind: String) -> Mesh:
 if meshes.has(key): return meshes[key]
 var m: Mesh
 if kind == "ring":
  var ring := TorusMesh.new()
  ring.inner_radius = 0.40
  ring.outer_radius = 0.46
  ring.rings = 24
  ring.ring_segments = 6
  m = ring
 elif kind == "pillar":
  var cylinder := CylinderMesh.new()
  cylinder.top_radius = 0.5
  cylinder.bottom_radius = 0.5
  cylinder.height = 1.0
  cylinder.radial_segments = 8
  m = cylinder
 elif kind == "cone":
  var cone := CylinderMesh.new()
  cone.top_radius = 0.0
  cone.bottom_radius = 0.5
  cone.height = 1.0
  cone.radial_segments = 6
  m = cone
 else:
  var box := BoxMesh.new()
  box.size = Vector3.ONE
  m = box
 meshes[key] = m
 return m
static func part(parent: Node3D, name_: String, what: Mesh, where: Vector3, size_: Vector3, material_: Material) -> MeshInstance3D:
 var p := MeshInstance3D.new()
 p.name = name_
 p.mesh = what
 p.position = where
 p.scale = size_
 p.material_override = material_
 p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(p)
 return p
func _ready() -> void:
 var stone := material("stone",Color("444046"))
 var edge := material("edge",Color("807168"))
 var bronze := material("bronze",Color("a38354"))
 var ash := material("ash",Color("776d69"))
 var glow := material("ember",Color("f18034"),true)
 var curse := material("curse",Color("a94652"),true)
 var coal := material("coal",Color("252127"))
 var gold := material("warm gold",Color("e9ac59"),true)
 var dark_metal := material("dark metal",Color("50484a"))
 var pillar := mesh("pillar","pillar")
 var box := mesh("box","box")
 var spike := mesh("cone","cone")
 hearth_root = Node3D.new()
 hearth_root.name = "EchoHearth"
 add_child(hearth_root)
 part(hearth_root,"stone rim",mesh("ring","ring"),Vector3(0,0.07,0),Vector3.ONE,edge)
 part(hearth_root,"stone basin",pillar,Vector3(0,0.055,0),Vector3(0.90,0.11,0.90),stone)
 part(hearth_root,"ash bed",pillar,Vector3(0,0.12,0),Vector3(0.68,0.05,0.68),coal)
 for i in 8:
  var angle := float(i)*TAU/8.0
  var rock := part(hearth_root,"rim stone %d" % i,box,Vector3(cos(angle)*0.43,0.13,sin(angle)*0.43),Vector3(0.20,0.14,0.12),edge)
  rock.rotation.y = -angle
 for i in 3:
  var shard := part(hearth_root,"ash shard %d" % i,spike,Vector3(-0.20+0.20*i,0.28,0),Vector3(0.14,0.42,0.12),ash)
  shard.rotation.z = (float(i)-1.0)*0.22
 embers = Node3D.new()
 embers.name = "EmberGlow"
 hearth_root.add_child(embers)
 for i in 5:
  var a := float(i)*TAU/5.0
  var c := part(embers,"coal %d" % i,pillar,Vector3(cos(a)*0.19,0.17,sin(a)*0.19),Vector3(0.10,0.05,0.10),glow if i%2 == 0 else gold)
  c.rotation.y = a
 var outer_flame := part(embers,"outer flame",spike,Vector3(0,0.37,0.02),Vector3(0.26,0.52,0.22),glow)
 outer_flame.rotation.z = -0.11
 part(embers,"heart of flame",spike,Vector3(0,0.29,0.04),Vector3(0.12,0.30,0.12),gold)
 for i in 5:
  var spark := part(embers,"spark %d" % i,box,Vector3.ZERO,Vector3(0.025,0.045,0.025),gold)
  sparks.append(spark)
 hearth_light = OmniLight3D.new()
 hearth_light.name = "HearthLight"
 hearth_light.position = Vector3(0,0.55,0)
 hearth_light.light_color = Color(1.0,0.40,0.12)
 hearth_light.light_energy = 0.55
 hearth_light.omni_range = 2.4
 hearth_light.shadow_enabled = false
 embers.add_child(hearth_light)
 altar_root = Node3D.new()
 altar_root.name = "CurseAltar"
 add_child(altar_root)
 part(altar_root,"plinth",box,Vector3(0,0.10,0),Vector3(0.9,0.20,0.65),stone)
 part(altar_root,"lower molding",box,Vector3(0,0.22,0),Vector3(0.73,0.09,0.54),bronze)
 part(altar_root,"column",box,Vector3(0,0.45,0),Vector3(0.48,0.56,0.40),stone)
 part(altar_root,"front inset",box,Vector3(0,0.46,0.206),Vector3(0.30,0.37,0.015),coal)
 for side in [-1.0,1.0]:
  part(altar_root,"side inlay",box,Vector3(side*0.22,0.47,0.215),Vector3(0.025,0.47,0.025),bronze)
  var relief := part(altar_root,"diagonal relief",box,Vector3(side*0.075,0.46,0.222),Vector3(0.025,0.22,0.018),bronze)
  relief.rotation.z = side*0.62
 part(altar_root,"altar slab",box,Vector3(0,0.77,0),Vector3(0.8,0.12,0.57),edge)
 for side in [-1.0,1.0]:
  part(altar_root,"altar spike",spike,Vector3(side*0.30,0.97,0),Vector3(0.11,0.40,0.11),bronze)
 altar_rune = part(altar_root,"curse rune",box,Vector3(0,0.84,0),Vector3(0.28,0.025,0.035),curse)
 for side in [-1.0,1.0]:
  var mark := part(altar_rune,"rune arm",box,Vector3(side*0.65,0.6,0),Vector3(0.45,0.8,1.0),curse)
  mark.rotation.y = side*0.65
 part(altar_root,"reliquary base",pillar,Vector3(0,0.86,-0.08),Vector3(0.24,0.06,0.24),dark_metal)
 var monolith := part(altar_root,"reliquary spike",spike,Vector3(0,1.08,-0.08),Vector3(0.17,0.44,0.17),bronze)
 monolith.rotation.z = 0.07

func sync(game, arena, dt: float) -> void:
 elapsed += maxf(dt,0.0)
 var hearth = game.hearth
 hearth_root.visible = is_instance_valid(hearth)
 if hearth_root.visible:
  hearth_root.position = arena.to_3d(hearth.global_position)
  embers.visible = hearth.active and not hearth.used
  embers.scale.y = 1.0+0.10*sin(elapsed*7.0)
  if embers.visible:
   hearth_light.light_energy = 0.48+0.10*sin(elapsed*5.0)+0.05*sin(elapsed*11.0)
   for i in sparks.size():
    var phase := fposmod(elapsed*0.42+float(i)/float(sparks.size()),1.0)
    sparks[i].position = Vector3(0.17*sin(elapsed*1.7+float(i)*2.1),0.26+phase*0.70,0.11*cos(elapsed*1.3+float(i)*2.7))
 altar_root.visible = is_instance_valid(game.altar_sprite)
 if altar_root.visible:
  altar_root.position = arena.to_3d(game.altar_sprite.global_position)
  altar_rune.visible = game.room_cleared and not game.altar_used
