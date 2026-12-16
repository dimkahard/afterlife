extends RefCounted
## Extra geometry for the inventory copy only. The animated combat asset is not
## modified. Named armor decorations live under the real armor visibility groups.
static func material(color: String, metal := 0.0) -> StandardMaterial3D:
 var m := StandardMaterial3D.new()
 m.albedo_color = Color(color)
 m.metallic = metal
 m.roughness = .72
 return m
static func oval(parent: Node3D, title: String, pos: Vector3, size_: Vector3, mat: Material) -> MeshInstance3D:
 var obj := MeshInstance3D.new()
 obj.name = title
 var mesh := SphereMesh.new()
 mesh.radius = .5
 mesh.height = 1.0
 mesh.radial_segments = 16
 mesh.rings = 8
 obj.mesh = mesh
 obj.position = pos
 obj.scale = size_
 obj.material_override = mat
 obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(obj)
 return obj
static func bar(parent: Node3D, title: String, pos: Vector3, size_: Vector3, mat: Material, angle := 0.0) -> MeshInstance3D:
 var obj := MeshInstance3D.new()
 obj.name = title
 var mesh := BoxMesh.new()
 mesh.size = Vector3.ONE
 obj.mesh = mesh
 obj.position = pos
 obj.scale = size_
 obj.rotation.z = angle
 obj.material_override = mat
 obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(obj)
 return obj
static func apply(hero: Node3D) -> void:
 var head: Node3D = hero.head
 # Replace the mask-like flat visor of the tiny gameplay model, not the actor.
 for old in ["Visor","Soul eye","Soul eye_001"]:
  var part := head.find_child(old,true,false) as Node3D
  if part: part.visible = false
 var shadow := material("161b20")
 var skin := material("8d7d6b")
 var hood := material("3b444e")
 var trim := material("907952",.4)
 var dark_steel := material("454b4c",.45)
 var thread := material("827967")
 var eye := material("a8d4d1")
 # Recessed face, brows, narrow eyes and a folded scarf. Materials are muted so
 # they read as a hood rather than an oversized bright mask.
 oval(head,"Portrait face shadow",Vector3(0,.10,.176),Vector3(.205,.17,.040),shadow)
 oval(head,"Portrait face",Vector3(0,.095,.197),Vector3(.156,.128,.024),skin)
 oval(head,"Portrait scarf",Vector3(0,.045,.204),Vector3(.170,.065,.032),hood)
 bar(head,"Scarf upper fold",Vector3(0,.064,.224),Vector3(.132,.009,.008),thread)
 for side in [-1,1]:
  var x := float(side)
  bar(head,"Hood edge %s" % side,Vector3(x*.105,.135,.180),Vector3(.026,.146,.03),hood,-x*.25)
  bar(head,"Eye %s" % side,Vector3(x*.037,.118,.211),Vector3(.025,.008,.006),eye)
  bar(head,"Brow %s" % side,Vector3(x*.037,.133,.209),Vector3(.038,.010,.007),shadow,x*.16)
  bar(head,"Hood stitched seam %s" % side,Vector3(x*.123,.142,.192),Vector3(.006,.11,.007),trim,-x*.25)
 # Layered cloth and travel fittings deliberately follow the copied pivots.
 var body: Node3D = hero.body
 for side in [-1,1]:
  var x := float(side)
  bar(body,"Portrait leather strap %s" % side,Vector3(x*.12,.255,.16),Vector3(.026,.29,.025),thread,x*.32)
  oval(body,"Portrait strap rivet %s" % side,Vector3(x*.08,.31,.181),Vector3(.022,.022,.012),trim)
  bar(body,"Portrait tabard seam %s" % side,Vector3(x*.065,-.105,.177),Vector3(.009,.28,.008),thread,x*.12)
  var arm: Node3D = hero.left_arm if side < 0 else hero.right_arm
  for j in 2:
   bar(arm,"Portrait bracer band %s %s" % [side,j],Vector3(0,-.27-float(j)*.065,.089),Vector3(.125,.012,.016),trim)
  var knee: Node3D = hero.left_knee if side < 0 else hero.right_knee
  bar(knee,"Portrait greave ridge %s" % side,Vector3(0,-.10,.103),Vector3(.014,.18,.012),dark_steel)
  for j in 2:
   bar(knee,"Portrait boot band %s %s" % [side,j],Vector3(0,-.25-float(j)*.03,.15),Vector3(.12,.010,.01),trim)
 # Ornament follows visibility of existing chest armor, not empty/base state.
 var brute: Node3D = hero.armor_parts.brute_plate[0]
 for side in [-1,1]:
  var x := float(side)
  bar(brute,"Portrait breastplate bevel %s" % side,Vector3(x*.12,.26,.18),Vector3(.018,.24,.018),trim,x*.16)
  for j in 3:
   oval(brute,"Portrait chest rivet %s %s" % [side,j],Vector3(x*.12,.20+float(j)*.06,.194),Vector3(.018,.018,.01),trim)
 var hunter: Node3D = hero.armor_parts.hunter_mantle[0]
 for side in [-1,1]:
  bar(hunter,"Portrait cloak stitch %s" % side,Vector3(float(side)*.20,.46,.17),Vector3(.1,.012,.01),trim,float(side)*.18)
