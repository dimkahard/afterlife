extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var art = load("res://scripts/experimental/rare_weapon_25d.gd")
 seed(82349)
 var expected := randi()
 seed(82349)
 var sabre: Node3D = art.build("grave_sabre")
 var second: Node3D = art.build("grave_sabre")
 var fang: Node3D = art.build("hunter_fang")
 assert(randi() == expected)
 for weapon in [sabre,fang]:
  for name_ in ["Blade","Left honed edge","Right honed edge","Dark fuller","Guard","Guard gem","Pommel","Pommel gem","Etched mark 0"]:
   var node = weapon.get_node_or_null(name_)
   assert(node is MeshInstance3D and node.mesh and node.mesh.get_surface_count() == 1)
   var points: PackedVector3Array = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
   assert(points.size() >= 3)
  assert(not weapon.get_node("RareGlow").visible)
  assert(weapon.get_node("RareGlow/GoldenAura").material_override.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
  assert(weapon.get_node("RareGlow/GuardAura").mesh.get_surface_count() == 1)
  var aura_mesh = weapon.get_node("RareGlow/GoldenAura").mesh
  var aura_arrays: Array = aura_mesh.surface_get_arrays(0)
  var coords: PackedVector3Array = aura_arrays[Mesh.ARRAY_VERTEX]
  var colors: PackedColorArray = aura_arrays[Mesh.ARRAY_COLOR]
  assert(coords.size() >= 12 and coords.size() == colors.size() and coords.size()%2 == 0)
  for i in range(0,coords.size(),2):
   assert(colors[i].a > 0.5 and colors[i+1].a == 0.0)
   assert(absf(coords[i+1].x) >= absf(coords[i].x))
  assert(not weapon.has_node("RareGlow/InternalRune"))
  for node in weapon.find_children("*","PhysicsBody3D",true,false): assert(false)
 assert(sabre.get_node("Blade").mesh == second.get_node("Blade").mesh)
 assert(sabre.get_node("Blade").mesh != fang.get_node("Blade").mesh)
 # Sword point aligned to the handle, rather than an accidental crooked tip.
 var verts: PackedVector3Array = sabre.get_node("Blade").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var tip := Vector3.ZERO
 for v in verts:
  if v.y > tip.y: tip = v
 assert(absf(tip.x) < 0.001 and tip.y > 1.2)
 var poses = load("res://scripts/experimental/attack_pose_25d.gd")
 var a: Dictionary = poses.sample("grave_sabre","active",0.0,0,true)
 var b: Dictionary = poses.sample("hunter_fang","active",0.0,0,true)
 assert(absf(a.right-b.right) > 0.2)
 for kind in ["grave_sabre","hunter_fang"]:
  var pre: Dictionary = poses.sample(kind,"windup",1.0,0,true)
  var contact: Dictionary = poses.sample(kind,"active",0.0,0,true)
  var end: Dictionary = poses.sample(kind,"active",1.0,0,true)
  var recover: Dictionary = poses.sample(kind,"recover",0.0,0,true)
  for key in pre:
   assert(absf(pre[key]-contact[key]) < 0.001)
   assert(absf(end[key]-recover[key]) < 0.001)
 sabre.free()
 second.free()
 fang.free()
 print("PASS distinct detailed weapon meshes, centered sword tip, shared resources, glow and RNG")
 quit()
