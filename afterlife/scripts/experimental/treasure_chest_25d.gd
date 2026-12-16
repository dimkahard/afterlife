extends Node3D
## Purely visual chest, interaction and loot are authoritative in 2D simulation.
var lid: Node3D
var body: Node3D
const OPEN_SECONDS := 0.65
const OPEN_ANGLE := -1.24
var visual_open := 0.0
var initialized := false
func part(parent: Node3D, label: String, size_: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
 var box := BoxMesh.new()
 box.size = size_
 var mat := StandardMaterial3D.new()
 mat.albedo_color = color
 mat.roughness = .85
 var obj := MeshInstance3D.new()
 obj.name = label
 obj.mesh = box
 obj.position = at
 obj.material_override = mat
 obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(obj)
 return obj
func _ready() -> void:
 name = "TreasureChestVisual"
 var wood := Color("674839")
 var dark := Color("2e2529")
 var metal := Color("b18e5e")
 body = Node3D.new()
 add_child(body)
 part(body,"Foot",Vector3(.92,.08,.56),Vector3(0,.04,0),dark)
 part(body,"Chest body",Vector3(.84,.38,.48),Vector3(0,.26,0),wood)
 for x in [-.31,.31]:
  part(body,"Body iron band",Vector3(.065,.40,.50),Vector3(x,.26,0),metal)
 part(body,"Key plate",Vector3(.12,.13,.035),Vector3(0,.28,.25),metal)
 part(body,"Keyhole",Vector3(.025,.05,.012),Vector3(0,.29,.27),dark)
 # An inset makes the cavity visible when the hinged lid lifts.
 part(body,"Dark interior",Vector3(.70,.012,.34),Vector3(0,.457,0),dark)
 for x in [-.39,.39]:
  part(body,"Upper side rim",Vector3(.06,.035,.48),Vector3(x,.46,0),wood)
 for z in [-.21,.21]:
  part(body,"Upper end rim",Vector3(.75,.035,.06),Vector3(0,.46,z),wood)
 lid = Node3D.new()
 lid.position = Vector3(0,.47,-.24)
 add_child(lid)
 part(lid,"Wooden lid",Vector3(.90,.18,.50),Vector3(0,.09,.24),wood)
 for x in [-.31,.31]:
  part(lid,"Lid iron band",Vector3(.07,.19,.52),Vector3(x,.09,.24),metal)
 part(lid,"Lid rim",Vector3(.90,.04,.04),Vector3(0,.06,.49),metal)
func sync(at: Vector3, opened: bool, dt: float) -> void:
 position = at
 # The gameplay state and reward are committed first; this motion is visual.
 # Already-open chests restored from a checkpoint do not replay the animation.
 if not initialized:
  visual_open = 1.0 if opened else 0.0
  initialized = true
 else:
  visual_open = move_toward(visual_open,1.0 if opened else 0.0,maxf(dt,0.0)/OPEN_SECONDS)
 var eased := smoothstep(0.0,1.0,visual_open)
 lid.rotation.x = OPEN_ANGLE * eased
