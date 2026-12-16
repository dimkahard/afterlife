extends SceneTree
## Four instantiated in-game hero proxies and their actual weapon meshes.
func _initialize(): call_deferred("run")
func run():
 root.size = Vector2i(1280,720)
 var stage := Node3D.new()
 root.add_child(stage)
 current_scene = stage
 var environment := Environment.new()
 environment.background_mode = Environment.BG_COLOR
 environment.background_color = Color(0.025,0.027,0.039)
 environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 environment.ambient_light_color = Color(0.70,0.70,0.75)
 environment.ambient_light_energy = 0.9
 var env := WorldEnvironment.new()
 env.environment = environment
 stage.add_child(env)
 var names := ["blade","scythe","daggers","staff"]
 for i in 4:
  var hero = load("res://scripts/experimental/hero_25d.gd").new()
  stage.add_child(hero)
  hero.position = Vector3((float(i)-1.5)*1.72,0,0)
  hero.rotation.y = -0.22
  for key in hero.weapons: hero.weapons[key].visible = key == names[i]
  hero.offhand.visible = names[i] == "daggers"
 var ground := MeshInstance3D.new()
 var plane := PlaneMesh.new()
 plane.size = Vector2(20,20)
 ground.mesh = plane
 ground.position.y = -0.02
 var floor_mat := StandardMaterial3D.new()
 floor_mat.albedo_color = Color(0.075,0.073,0.09)
 floor_mat.roughness = 1.0
 ground.material_override = floor_mat
 stage.add_child(ground)
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-42,-25,0)
 sun.light_energy = 1.3
 sun.light_color = Color(1.0,0.86,0.70)
 stage.add_child(sun)
 var fill := OmniLight3D.new()
 fill.position = Vector3(3,3,4)
 fill.light_energy = 3.0
 fill.omni_range = 10.0
 fill.light_color = Color(0.55,0.70,1.0)
 stage.add_child(fill)
 var camera := Camera3D.new()
 camera.projection = Camera3D.PROJECTION_ORTHOGONAL
 camera.size = 4.5
 camera.position = Vector3(0,2.3,8)
 stage.add_child(camera)
 camera.look_at(Vector3(0,0.90,0),Vector3.UP)
 camera.current = true
 var canvas := CanvasLayer.new()
 stage.add_child(canvas)
 var font: Font = load("res://assets/fonts/DejaVuSerif.ttf")
 var lines = [["AFTERLIFE  ·  ОРУЖИЕ ДЛЯ ЭКСПЕРИМЕНТА 2.5D",40,30,22], ["КЛИНОК",173,595,19], ["КОСА",478,595,19], ["КИНЖАЛЫ",747,595,19], ["ПОСОХ",1060,595,19], ["Рендер игровых моделей · детали и анимации в работе",40,676,14]]
 for spec in lines:
  var label := Label.new()
  label.text = spec[0]
  label.position = Vector2(spec[1],spec[2])
  label.add_theme_font_override("font",font)
  label.add_theme_font_size_override("font_size",spec[3])
  label.add_theme_color_override("font_color",Color("dfceae"))
  canvas.add_child(label)
 await create_timer(2.0).timeout
 await RenderingServer.frame_post_draw
 var image := root.get_texture().get_image()
 var result := image.save_png("res://weapons_preview.png")
 print("WEAPONS_PREVIEW_RESULT=",result," SIZE=",image.get_size())
 quit(0 if result == OK else 1)
