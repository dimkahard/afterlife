extends Node3D
## Static room-specific dressing. Groups remain off the central fight space.
## Host hides whole groups near real actors and warnings. No physics/RNG.
var room_index := -1
var box := BoxMesh.new()
var shard := CylinderMesh.new()
var bone_mesh := CylinderMesh.new()
var materials := {}
func _ready() -> void:
 name = "AbyssInterior"
 box.size = Vector3.ONE
 shard.top_radius = 0.0
 shard.bottom_radius = 0.5
 shard.height = 1.0
 shard.radial_segments = 5
 bone_mesh.top_radius = 0.5
 bone_mesh.bottom_radius = 0.5
 bone_mesh.height = 1.0
 bone_mesh.radial_segments = 6
 for data in [["black","202536"],["rock","4b5261"],["bone","7b7d78"],["metal","72666d"],["glow","50a6ae"]]:
  var m := StandardMaterial3D.new()
  m.albedo_color = Color(data[1])
  m.roughness = 0.85
  if data[0] == "glow":
   m.emission_enabled = true
   m.emission = m.albedo_color
   m.emission_energy_multiplier = 0.7
  materials[data[0]] = m
func item(parent: Node3D, label: String, mesh: Mesh, pos: Vector3, size_: Vector3, material_key: String) -> MeshInstance3D:
 var n := MeshInstance3D.new()
 n.name = label
 n.mesh = mesh
 n.position = pos
 n.scale = size_
 n.material_override = materials[material_key]
 n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n
func group(label: String, at: Vector3) -> Node3D:
 var n := Node3D.new()
 n.name = label
 n.position = at
 add_child(n)
 return n
func crystal_group(at: Vector3, variant: int) -> void:
 var n := group("Collapsed crystals and stones",at)
 item(n,"Broken slab",box,Vector3(0,0.08,0),Vector3(1.35,0.16,0.75),"black").rotation.y = 0.16
 for i in 3:
  var x := (float(i)-1.0)*0.31
  var height := 0.70+float((i+variant)%3)*0.24
  var stone := item(n,"Mineral shard",shard,Vector3(x,height*0.5+0.13,0),Vector3(0.32,height,0.30),"rock" if i != 1 else "glow")
  stone.rotation.z = (float(i)-1.0)*0.19
 item(n,"Rubble",box,Vector3(-0.62,0.08,0.28),Vector3(0.27,0.16,0.22),"rock").rotation.y = 0.55
func ruins(at: Vector3, variant: int) -> void:
 var n := group("Fallen abyssal reliquary",at)
 item(n,"Cracked plinth",box,Vector3(0,0.09,0),Vector3(1.32,0.18,0.66),"black")
 item(n,"Fallen pillar",box,Vector3(-0.08,0.23,0),Vector3(1.05,0.28,0.30),"rock").rotation.y = 0.20
 for x in [-0.44,0.22,0.48]:
  item(n,"Bone fragment",box,Vector3(x,0.20,0.28),Vector3(0.17,0.07,0.045),"bone").rotation.y = x*2.0
 if variant == 1: item(n,"Embedded ore",shard,Vector3(0.36,0.43,-0.08),Vector3(0.19,0.45,0.19),"glow")
func _fossil_bone(n: Node3D, a: Vector3, b: Vector3, thickness: float) -> void:
 var delta := b-a
 var bone := item(n,"Worn fossil bone",bone_mesh,(a+b)*.5,Vector3(thickness,delta.length(),thickness),"bone")
 bone.quaternion = Quaternion(Vector3.UP,delta.normalized())

func fossil_group(at: Vector3, flip := false) -> void:
 # Curving, incomplete rib fragments form an edge landmark, never a collider.
 var n := group("Ancient abyssal skeleton",at)
 n.rotation.y = (PI if flip else 0.0) + .26
 var spine := [Vector3(-1.10,.16,-.08),Vector3(-.66,.18,-.04),Vector3(-.23,.20,0),Vector3(.18,.18,.02),Vector3(.58,.16,.06),Vector3(.95,.15,.11)]
 for i in range(spine.size()-1):
  _fossil_bone(n,spine[i],spine[i+1],.13-float(i)*.008)
 for i in range(5):
  var origin: Vector3 = spine[i+1]
  var reach: float = [.66,.80,.74,.58,.42][i]
  for side in [-1.0,1.0]:
   if i == 4 and side > 0: continue # weathered break
   var mid := origin+Vector3(.05,.12,side*reach*.52)
   var tip := origin+Vector3(-.20,.08,side*reach)
   _fossil_bone(n,origin,mid,.085)
   _fossil_bone(n,mid,tip,.055)

func set_room(index: int) -> void:
 if index == room_index: return
 room_index = index
 for child in get_children(): child.free()
 if index == 6:
  crystal_group(Vector3(-6.9,0,-4.0),0)
  crystal_group(Vector3(6.9,0,-4.0),1)
  ruins(Vector3(-5.8,0,4.0),0)
  ruins(Vector3(5.8,0,4.0),1)
  fossil_group(Vector3(0,0,-4.05))
 elif index == 7:
  ruins(Vector3(-7.0,0,-4.0),1)
  ruins(Vector3(7.0,0,-4.0),0)
  crystal_group(Vector3(-4.5,0,4.1),2)
  crystal_group(Vector3(4.5,0,4.1),0)
  fossil_group(Vector3(0,0,-4.05),true)
 elif index == 8:
  fossil_group(Vector3(0,0,-4.08))
  crystal_group(Vector3(-7.0,0,-4.1),0)
  crystal_group(Vector3(7.0,0,-4.1),1)
  ruins(Vector3(-5.8,0,4.1),0)
  ruins(Vector3(5.8,0,4.1),1)
