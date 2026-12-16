extends SceneTree
## Renders the exact in-game GLB models, not an AI illustration.
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1100,720)
 var stage := Node3D.new()
 root.add_child(stage)
 current_scene = stage
 var env := WorldEnvironment.new()
 var environment := Environment.new()
 environment.background_mode = Environment.BG_COLOR
 environment.background_color = Color(0.025,0.027,0.039)
 environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 environment.ambient_light_color = Color(0.68,0.68,0.72)
 environment.ambient_light_energy = 0.8
 env.environment = environment
 stage.add_child(env)
 var hero = load("res://assets/models/ashen_hero.glb").instantiate()
 var lost = load("res://assets/models/lost_enemy.glb").instantiate()
 stage.add_child(hero)
 stage.add_child(lost)
 hero.position.x = -0.82
 lost.position.x = 0.82
 hero.rotation.y = -0.30
 lost.rotation.y = 0.30
 var hero_weapon: Node3D = hero.find_child("WeaponPivot",true,false)
 hero_weapon.position.z += 0.08
 hero_weapon.rotation.z = -0.56
 var enemy_weapon: Node3D = lost.find_child("WeaponPivot",true,false)
 enemy_weapon.position.z += 0.07
 enemy_weapon.rotation.z = -0.50
 for name_ in ["Weapon_scythe","Weapon_daggers","Weapon_staff","Weapon_offhand"]:
  hero.find_child(name_,true,false).visible = false
 var floor_mesh := PlaneMesh.new()
 floor_mesh.size = Vector2(20,20)
 var floor := MeshInstance3D.new()
 floor.mesh = floor_mesh
 var floor_mat := StandardMaterial3D.new()
 floor_mat.albedo_color = Color(0.075,0.073,0.09)
 floor_mat.roughness = 1.0
 floor.material_override = floor_mat
 floor.position.y = -0.02
 stage.add_child(floor)
 var light := DirectionalLight3D.new()
 light.rotation_degrees = Vector3(-42,-25,0)
 light.light_energy = 1.3
 light.light_color = Color(1.0,0.86,0.70)
 stage.add_child(light)
 var fill := OmniLight3D.new()
 fill.position = Vector3(3,3,4)
 fill.light_energy = 3.0
 fill.omni_range = 10.0
 fill.light_color = Color(0.55,0.70,1.0)
 stage.add_child(fill)
 var camera := Camera3D.new()
 camera.projection = Camera3D.PROJECTION_ORTHOGONAL
 camera.size = 3.0
 camera.position = Vector3(0,2.3,7)
 stage.add_child(camera)
 camera.look_at(Vector3(0,0.70,0),Vector3.UP)
 camera.current = true
 var canvas := CanvasLayer.new()
 stage.add_child(canvas)
 var font: Font = load("res://assets/fonts/DejaVuSerif.ttf")
 for spec in [["AFTERLIFE  ·  ЭКСПЕРИМЕНТАЛЬНЫЕ 3D-МОДЕЛИ",45,26,22],["ГЕРОЙ",405,635,20],["ПОТЕРЯННЫЙ",785,635,20],["Рендер игровых GLB · рабочие модели без финальной полировки",45,682,14]]:
  var label := Label.new()
  label.text = spec[0]
  label.position = Vector2(spec[1],spec[2])
  label.add_theme_font_override("font",font)
  label.add_theme_font_size_override("font_size",spec[3])
  label.add_theme_color_override("font_color",Color("dfceae"))
  canvas.add_child(label)
 await create_timer(3.0).timeout
 await RenderingServer.frame_post_draw
 var image := root.get_texture().get_image()
 var result := image.save_png("res://model_preview.png")
 print("MODEL_PREVIEW_RESULT=",result," SIZE=",image.get_size())
 quit(0 if result == OK else 1)
