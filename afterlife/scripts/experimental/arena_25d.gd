extends Node3D
## 2.5D presentation over the authoritative fixed 2D combat simulation.
## Sandbox tests restore state; the limited main route uses real checkpoints.
signal closed
signal finale_ready
const UNIT := 64.0
const ROOM_CENTER := Vector2(640, 360)
const BOSS_GATE_POSITION := Vector2(1190, 220)
const BOSS_GATE_RADIUS := 88.0
const CLOSE_CAMERA_SIZE := 8.8
const WIDE_CAMERA_SIZE := 13.8
const CAMERA_OFFSET := Vector3(0,16,9)
const ROOM_HALF := Vector2(10.0,5.625)
const LAST_MAIN_ROOM := 10 # The final boss room remains unfinished.
const GAME_KEYS := ["in_run", "current_area", "current_room", "run_seed", "run_loot_rarity_profile", "souls", "kills_this_run", "run_upgrades", "loot_bag", "equipped_loot_index", "equipped_weapon_index", "equipped_armor_index", "base_weapon_id", "artifacts", "curses", "weapon_id", "weapon_level", "abilities", "unlocked_abilities_run", "stats", "cheat_death_used", "boss_no_damage", "active_echo_count"]
var persistent_run := false
var resume_checkpoint := false
var start_weapon := "broken_blade"
var start_ability_e := "soul_strike"
var start_ability_r := "phantom_blade"
var stored_save: Dictionary
var stored_state: Dictionary = {}
var saved_write_flag := false
var floor_3d: MeshInstance3D
var catacomb_architecture: Node3D
var catacomb_interior: Node3D
var citadel_architecture: Node3D
var citadel_interior: Node3D
var abyss_architecture: Node3D
var abyss_interior: Node3D
var temple_architecture: Node3D
var temple_interior: Node3D
var architecture_build_parent: Node3D
var visual_area := -1
var visual_floor_room := -1
var simulation: SubViewport
var game
var camera: Camera3D
var camera_focus := Vector2.ZERO
var proxies := {}
var effect_proxies := {}
var loot_proxies := {}
var treasure_chest_visual: Node3D
var treasure_chest_source_id := 0
var room_shrines: Node3D
var boss_fog_gate: Node3D
var hud: CanvasLayer
var header: Label
var stats_line: Label
var combat_hud: Control
var instructions: Label
var last_input_is_pad := false
var hud_language_25d := ""
var threat_edges: Control
var combat_vfx_3d: MeshInstance3D
var danger_zones_3d: MeshInstance3D
var marker_mesh: ImmediateMesh
var marker_material: StandardMaterial3D
var parry_warning_count := 0 # diagnostic; counts actual drawn glyphs
var test_active := false
var finale_error := ""
var finale_uncertain := false
var finale_transitioning := false
var boss_test := false # false: first room; true: chosen fixed boss room
var boss_room_index := 2 # isolated boss tests: 02, 05, 08, 11

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not persistent_run:
		stored_save = SaveSys.data.duplicate(true)
		saved_write_flag = SaveSys.writes_suspended
		SaveSys.writes_suspended = true
		for key in GAME_KEYS:
			var value = GameState.get(key)
			stored_state[key] = value.duplicate(true) if value is Array or value is Dictionary else value
	_build_world()
	_build_simulation()
	_sync_area_visuals()
	room_shrines = preload("res://scripts/experimental/room_shrines_25d.gd").new()
	add_child(room_shrines)
	boss_fog_gate = preload("res://scripts/experimental/boss_fog_gate_25d.gd").new()
	add_child(boss_fog_gate)
	_build_hud()
	test_active = true

func _exit_tree() -> void:
	test_active = false
	# The simulation child may already have exited when this callback runs.
	# Release the shared SceneTree pause here, without calling the detached child.
	if is_instance_valid(game) and game.mode in ["inventory", "altar", "paused", "settings_paused"]:
		get_tree().paused = false
		game.mode = "game"
	if is_instance_valid(simulation):
		remove_child(simulation)
		simulation.queue_free()
	if not persistent_run:
		SaveSys.data = stored_save.duplicate(true)
		for key in stored_state: GameState.set(key, stored_state[key])
		SaveSys.writes_suspended = saved_write_flag

func _material(color: Color, tex: Texture2D = null, repeats := Vector3.ONE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.94
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if tex:
		m.albedo_texture = tex
		m.uv1_scale = repeats
	return m

func _box(size_: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size_
	var obj := MeshInstance3D.new()
	obj.mesh = box
	obj.material_override = material
	obj.position = at
	obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if is_instance_valid(architecture_build_parent): architecture_build_parent.add_child(obj)
	else: add_child(obj)
	return obj

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025,0.025,0.04)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48,0.49,0.58)
	env.ambient_light_energy = 0.85
	world_env.environment = env
	add_child(world_env)
	var plane := PlaneMesh.new()
	plane.size = Vector2(20.0, 11.25)
	var ground := MeshInstance3D.new()
	floor_3d = ground
	ground.mesh = plane
	ground.material_override = _material(Color(0.76,0.74,0.78), load("res://assets/tiles/catacombs_stone1.png"), Vector3(20,11.25,1))
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ground)
	catacomb_architecture = Node3D.new()
	catacomb_architecture.name = "CatacombArchitecture"
	add_child(catacomb_architecture)
	architecture_build_parent = catacomb_architecture
	var wall_mat := _material(Color(0.52,0.50,0.56), load("res://assets/tiles/catacombs_wall.png"), Vector3(8,2,1))
	var cap_mat := _material(Color(0.27,0.26,0.31))
	_box(Vector3(20.5,0.9,0.45), Vector3(0,0.45,-5.63),wall_mat)
	_box(Vector3(20.5,0.9,0.45), Vector3(0,0.45,5.63),wall_mat)
	_box(Vector3(0.45,0.9,11.25), Vector3(-10,0.45,0),wall_mat)
	_box(Vector3(0.45,0.9,11.25), Vector3(10,0.45,0),wall_mat)
	_box(Vector3(20.5,0.10,0.55),Vector3(0,0.95,-5.63),cap_mat)
	_box(Vector3(20.5,0.10,0.55),Vector3(0,0.95,5.63),cap_mat)
	# Pillars sit on the boundary only. Interior collision geometry is unchanged.
	for x in [-9.5,-4.8,0.0,4.8,9.5]:
		for z in [-5.6,5.6]:
			_box(Vector3(0.42,1.55,0.42),Vector3(x,0.78,z),cap_mat)
			_box(Vector3(0.56,0.14,0.56),Vector3(x,1.55,z),wall_mat)
	_build_catacomb_architecture()
	# Fixed decorative reliefs along the far wall. They are visual billboards,
	# not new colliders, so 2D combat and Echo coordinates remain unchanged.
	var reliefs := ["catacombs_ossuary", "catacombs_tomb", "catacombs_bones"]
	for i in 6:
		var relief := Sprite3D.new()
		relief.texture = load("res://assets/environment/%s.png" % reliefs[i % reliefs.size()])
		relief.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		relief.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		relief.pixel_size = 0.017
		relief.shaded = false
		relief.modulate = Color(0.70,0.68,0.66,0.88)
		relief.position = Vector3(-8.3 + i * 3.3,0.76,-5.24)
		catacomb_architecture.add_child(relief)
	architecture_build_parent = null
	catacomb_interior = preload("res://scripts/experimental/catacomb_interior_25d.gd").new()
	add_child(catacomb_interior)
	temple_architecture = preload("res://scripts/experimental/temple_architecture_25d.gd").new()
	add_child(temple_architecture)
	temple_architecture.visible = false
	temple_interior = preload("res://scripts/experimental/temple_interior_25d.gd").new()
	add_child(temple_interior)
	temple_interior.visible = false
	abyss_architecture = preload("res://scripts/experimental/abyss_architecture_25d.gd").new()
	add_child(abyss_architecture)
	abyss_architecture.visible = false
	abyss_interior = preload("res://scripts/experimental/abyss_interior_25d.gd").new()
	add_child(abyss_interior)
	abyss_interior.visible = false
	citadel_architecture = preload("res://scripts/experimental/citadel_architecture_25d.gd").new()
	add_child(citadel_architecture)
	citadel_architecture.visible = false
	citadel_interior = preload("res://scripts/experimental/citadel_interior_25d.gd").new()
	add_child(citadel_interior)
	citadel_interior.visible = false
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-62,-28,0)
	sun.light_energy = 0.75
	sun.light_color = Color(0.72,0.75,0.86)
	add_child(sun)
	# A subtle cool fill affects only 3D actors (layer 2), not the dark floor.
	# This keeps their silhouettes readable without brightening warnings or tiles.
	var actor_fill := DirectionalLight3D.new()
	actor_fill.name = "ActorFill"
	actor_fill.rotation_degrees = Vector3(-48,140,0)
	actor_fill.light_color = Color(0.65,0.78,1.0)
	actor_fill.light_energy = 0.34
	actor_fill.light_cull_mask = 2
	add_child(actor_fill)
	# Separate, low-energy fill on the real player only: not enemies, Echoes,
	# floor, warnings, or the weapon's separate rare-aura effect.
	var hero_fill := DirectionalLight3D.new()
	hero_fill.name = "HeroReadabilityFill"
	hero_fill.rotation_degrees = Vector3(-65,28,0)
	hero_fill.light_color = Color(1.0,0.88,0.70)
	hero_fill.light_energy = 0.52
	hero_fill.light_cull_mask = 4
	add_child(hero_fill)
	for p in [Vector3(-8.2,1.2,-4),Vector3(8.2,1.2,-4),Vector3(-8.2,1.2,4),Vector3(8.2,1.2,4)]:
		var light := OmniLight3D.new()
		light.position = p
		light.light_color = Color(1.0,0.48,0.18)
		light.light_energy = 1.1
		light.omni_range = 4.8
		light.shadow_enabled = false
		add_child(light)
		var flame := Sprite3D.new()
		flame.texture = load("res://assets/tiles/torch.png")
		flame.pixel_size = 0.028
		flame.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		flame.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		flame.position = p
		flame.shaded = false
		add_child(flame)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = CLOSE_CAMERA_SIZE if Settings.camera_25d_close else WIDE_CAMERA_SIZE
	camera.position = CAMERA_OFFSET
	add_child(camera)
	camera.look_at(Vector3.ZERO, Vector3.UP)
	camera.current = true
	combat_vfx_3d = preload("res://scripts/experimental/combat_vfx_25d.gd").new()
	combat_vfx_3d.name = "CombatVFX3D"
	add_child(combat_vfx_3d)
	danger_zones_3d = preload("res://scripts/experimental/danger_zones_25d.gd").new()
	add_child(danger_zones_3d)
	marker_mesh = ImmediateMesh.new()
	var markers := MeshInstance3D.new()
	markers.mesh = marker_mesh
	markers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(markers)
	marker_material = StandardMaterial3D.new()
	marker_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker_material.vertex_color_use_as_albedo = true
	marker_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

func _sync_area_visuals() -> void:
	var area: int = mini(game.room_index / 3, 3)
	if area == 0: catacomb_interior.set_room(game.room_index)
	if area == 1: temple_interior.set_room(game.room_index)
	if area == 2: abyss_interior.set_room(game.room_index)
	if area == 3: citadel_interior.set_room(game.room_index)
	catacomb_interior.visible = area == 0
	temple_interior.visible = area == 1
	abyss_interior.visible = area == 2
	citadel_interior.visible = area == 3
	if area == visual_area and visual_floor_room == game.room_index: return
	visual_area = area
	visual_floor_room = game.room_index
	catacomb_architecture.visible = area == 0
	temple_architecture.visible = area == 1
	abyss_architecture.visible = area == 2
	citadel_architecture.visible = area == 3
	var texture_path := "res://assets/tiles/catacomb_floor_%02d.png" % game.room_index
	var tint := Color(0.94,0.93,0.94)
	if area == 1:
		texture_path = "res://assets/tiles/temple_mosaic_%02d.png" % game.room_index
		tint = Color(0.94,0.96,0.90)
	elif area == 2:
		texture_path = "res://assets/tiles/abyss_bedrock_%02d.png" % game.room_index
		tint = Color(0.94,0.97,1.0)
	elif area == 3:
		texture_path = "res://assets/tiles/citadel_floor_%02d.png" % game.room_index
		tint = Color(0.95,0.94,0.93)
	# Each room uses a unique full-arena map.
	var repeats := Vector3.ONE
	floor_3d.material_override = _material(tint,load(texture_path),repeats)

func _build_catacomb_architecture() -> void:
	# Static boundary-only decoration. It never participates in the 2D collision
	# world, seeded drops, targeting, telegraphs, or Echo coordinates.
	var stone := _material(Color(0.19,0.20,0.24))
	var stone_edge := _material(Color(0.30,0.29,0.31))
	var recess := _material(Color(0.075,0.074,0.09))
	var metal := _material(Color(0.39,0.30,0.20))
	for x in [-8.0,-4.0,0.0,4.0,8.0]:
		# A dark recess, raised plinth and chamfer-like nested buttresses.
		_box(Vector3(2.85,1.24,0.06), Vector3(x,0.65,-5.37),recess)
		for side in [-1.0,1.0]:
			var px: float = x+side*1.35
			_box(Vector3(0.22,1.75,0.28),Vector3(px,0.87,-5.30),stone)
			_box(Vector3(0.32,0.17,0.36),Vector3(px,0.12,-5.29),stone_edge)
			_box(Vector3(0.32,0.14,0.36),Vector3(px,1.72,-5.29),stone_edge)
			# Sloped lintels form a pointed silhouette without new assets.
			var arch := _box(Vector3(1.60,0.12,0.24),Vector3(x+side*0.68,2.02,-5.30),stone_edge)
			arch.rotation.z = side * -0.49
		_box(Vector3(0.13,0.36,0.14),Vector3(x,2.35,-5.30),metal)
		_box(Vector3(0.34,0.09,0.14),Vector3(x,2.32,-5.30),metal)
	# A narrow coping along the near boundary frames the room without obscuring
	# the interior or creating a false gameplay obstacle.
	for x in [-7.5,-2.5,2.5,7.5]:
		_box(Vector3(3.9,0.08,0.18),Vector3(x,0.97,5.48),stone_edge)

func _build_simulation() -> void:
	simulation = SubViewport.new()
	simulation.size = Vector2i(1280,720)
	simulation.render_target_update_mode = SubViewport.UPDATE_DISABLED
	simulation.handle_input_locally = true
	add_child(simulation)
	game = load("res://scenes/main.tscn").instantiate()
	game.checkpoint_presentation = "2.5d" if persistent_run else "2d"
	game.enable_loot = true
	game.enable_treasure_chests = true
	game.chest_requires_persistence = persistent_run
	game.inventory_host = self # render existing inventory on the visible viewport
	game.skip_reward_choice = false # host the real reward choice on the visible viewport
	simulation.add_child(game)
	if persistent_run:
		game.selected_weapon = start_weapon
		game.choice_e = maxi(0,game.ability_choices.find(start_ability_e))
		game.choice_r = maxi(0,game.ability_choices.find(start_ability_r))
	if persistent_run and resume_checkpoint:
		game.continue_game()
	else:
		_start_experimental_room()
	_sync_area_visuals()
	game.player.external_aim_enabled = true
	game.player.external_aim_point = Vector2(900,360)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.layer = 30
	add_child(hud)
	var combat = preload("res://scripts/ui/combat_hud.gd").new()
	combat_hud = combat
	combat.player = game.player
	combat.souls_layout = true
	hud.add_child(combat)
	header = _label(Vector2(510,20),13)
	stats_line = _label(Vector2(25,82),13)
	var stats_bg := StyleBoxFlat.new()
	stats_bg.bg_color = Color(0.018,0.016,0.021,0.80)
	stats_bg.content_margin_left = 8
	stats_bg.content_margin_right = 8
	stats_bg.content_margin_top = 3
	stats_bg.content_margin_bottom = 3
	stats_line.add_theme_stylebox_override("normal",stats_bg)
	instructions = _label(Vector2(90,684),14)
	instructions.size = Vector2(1100,25)
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	threat_edges = preload("res://scripts/experimental/threat_edges_25d.gd").new()
	threat_edges.name = "ThreatEdges"
	hud.add_child(threat_edges)

func _label(where: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = where
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_font_override("font",load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf"))
	l.add_theme_color_override("font_color",Color("e6d6bc"))
	hud.add_child(l)
	return l

func _input(event: InputEvent) -> void:
	if not test_active: return
	if finale_uncertain:
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		last_input_is_pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		last_input_is_pad = false
	if game.mode == "inventory":
		if event.is_action_pressed("pause") or event.is_action_pressed("inventory"):
			game.close_inventory()
			get_viewport().set_input_as_handled()
		return # GUI receives mouse, touch and focus normally; do not forward to combat.
	if game.mode == "altar":
		if event.is_action_pressed("pause"):
			game.choose_curse("")
			get_viewport().set_input_as_handled()
		return
	if game.mode == "settings_paused":
		return # Let the visible settings page handle Escape and rebinding.
	if game.mode == "paused":
		if event.is_action_pressed("pause") or event.is_action_pressed("inventory"):
			game.resume_game()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if game.mode == "game" and is_instance_valid(game.player) and not game.player.dead:
			game.show_pause()
		elif game.mode == "death":
			closed.emit()
		return
	if game.mode == "game" and not game.pending_rewards.is_empty():
		return # GUI receives the choice; combat, inventory and room exit are blocked.
	if game.mode == "game" and is_instance_valid(game.player) and game.player.dead:
		return # Death animation precedes the death screen; no loot, altar or transition.
	if event.is_action_pressed("inventory") and game.mode == "game":
		game.show_inventory()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and game.mode == "game":
		var drop = game.nearest_loot()
		if is_instance_valid(drop):
			game.pickup_loot(drop) # Full bag leaves the item; never retry accidentally.
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("interact") and game.mode == "game" and game.loot_is_emerging_nearby():
		# Do not let a second press skip the room while chest loot emerges.
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and game.mode == "game" and game.chest_nearby():
		var result: String = game.open_treasure_chest()
		if result in ["retry","uncertain"]:
			finale_error = result
			finale_uncertain = result == "uncertain"
		elif result == "ok":
			finale_error = ""
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("curse_altar") and game.mode == "game":
		game.show_curse_altar()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and game.mode == "game" and game.room_cleared:
		if is_instance_valid(game.hearth) and not game.hearth_used and game.player.global_position.distance_to(game.hearth.global_position) <= 90.0:
			game.rest_at_hearth()
		elif boss_test or (not persistent_run and game.room_index >= 2):
			_restart()
		elif persistent_run and game.room_index == 11:
			_begin_finale()
		elif game.room_index not in [1,4,7,10] or _near_boss_fog():
			_advance_room()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and game.mode == "death":
		_restart()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouse:
		var projected := screen_to_arena(event.position)
		if is_instance_valid(game.player): game.player.external_aim_point = projected
	simulation.push_input(event, true)

func _start_experimental_room() -> void:
	game.start_game()
	if persistent_run:
		_sync_area_visuals()
		return
	if boss_test:
		game.room_index = boss_room_index if boss_room_index in [2,5,8,11] else 2
		game.make_room()
	# Only copy validated equipped items into the isolated experiment; never
	# write these changes back to the real checkpoint.
	var run = stored_save.get("run",null)
	if run is Dictionary:
		var bag = run.get("loot_bag",[])
		var loot = preload("res://scripts/loot/loot_data.gd")
		if bag is Array:
			var wi := int(run.get("equipped_weapon",-1))
			if wi >= 0 and wi < mini(bag.size(),loot.CAPACITY) and loot.is_weapon(bag[wi]):
				GameState.equipped_weapon_index = GameState.loot_bag.size()
				GameState.loot_bag.append(bag[wi].duplicate(true))
				GameState.weapon_id = str(bag[wi].weapon)
			var ai := int(run.get("equipped_armor",-1))
			if ai >= 0 and ai < mini(bag.size(),loot.CAPACITY) and loot.is_armor(bag[ai]):
				GameState.equipped_armor_index = GameState.loot_bag.size()
				GameState.loot_bag.append(bag[ai].duplicate(true))
			# Reuses normal stat update and records the armor visual for Echo.
			game._refresh_equipment()

func _near_boss_fog() -> bool:
	return is_instance_valid(game.player) and game.player.global_position.distance_to(BOSS_GATE_POSITION) <= BOSS_GATE_RADIUS

func _advance_room() -> void:
	if game.room_index in [1,4,7,10] and not _near_boss_fog(): return
	if boss_test or game.mode != "game" or not game.room_cleared or game.room_index >= (LAST_MAIN_ROOM if persistent_run else 2) or not is_instance_valid(game.player) or game.player.dead: return
	game.next_room()
	_sync_area_visuals()
	game.player.external_aim_enabled = true
	game.player.external_aim_point = Vector2(900,360)
	for child in hud.get_children():
		if child.get_script() == preload("res://scripts/ui/combat_hud.gd"): child.player = game.player

# Unreachable through the normal route until room 11 is released. The staged
# integration tests place the real persistent simulation here explicitly.
func _begin_finale() -> void:
	if not persistent_run or boss_test or finale_transitioning: return
	if game.mode != "game" or game.room_index != 11 or not game.room_cleared: return
	if not game.pending_rewards.is_empty() or not is_instance_valid(game.player) or game.player.dead: return
	for enemy in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses"):
		if game.world.is_ancestor_of(enemy) and not enemy.dead: return
	if finale_uncertain:
		finale_error = "uncertain"
		return
	var candidate: Dictionary = SaveSys.data.duplicate(true)
	if not preload("res://scripts/game/finale_flow.gd").prepare(candidate):
		finale_error = "retry"
		return
	var status: String = preload("res://scripts/game/finale_save_transaction.gd").persist(SaveSys,candidate)
	if status != "ok":
		finale_uncertain = status == "uncertain"
		finale_error = status
		if finale_uncertain:
			SaveSys.writes_suspended = true
			game.process_mode = Node.PROCESS_MODE_DISABLED
		return
	finale_error = ""
	finale_transitioning = true
	# No further simulation, input or checkpoint writes after the verified save.
	game.process_mode = Node.PROCESS_MODE_DISABLED
	process_mode = Node.PROCESS_MODE_DISABLED
	finale_ready.emit()

func _restart() -> void:
	camera_focus = Vector2.ZERO
	camera.position = CAMERA_OFFSET
	_start_experimental_room()
	_sync_area_visuals()
	game.player.external_aim_enabled = true
	game.player.external_aim_point = Vector2(900,360)
	for child in hud.get_children():
		if child.get_script() == load("res://scripts/ui/combat_hud.gd"): child.player = game.player

func screen_to_arena(screen: Vector2) -> Vector2:
	var origin := camera.project_ray_origin(screen)
	var direction := camera.project_ray_normal(screen)
	if absf(direction.y) < 0.001: return ROOM_CENTER
	var t := -origin.y / direction.y
	var point := origin + direction * t
	return ROOM_CENTER + Vector2(point.x,point.z) * UNIT

func to_3d(pos: Vector2, height := 0.0) -> Vector3:
	var p := (pos - ROOM_CENTER) / UNIT
	return Vector3(p.x, height, p.y)

func _update_camera(dt: float) -> void:
	# Camera motion is visual only: world coordinates, collisions, aim targets,
	# and Echo recordings remain in the original fixed 2D arena.
	camera.size = CLOSE_CAMERA_SIZE if Settings.camera_25d_close else WIDE_CAMERA_SIZE
	var desired := Vector2.ZERO
	if Settings.camera_25d_close:
		var viewport_size: Vector2 = get_viewport().get_visible_rect().size
		var aspect := viewport_size.x / maxf(viewport_size.y,1.0)
		var half_width := camera.size * aspect * 0.5
		var down_component := maxf(absf(camera.global_basis.z.y),0.01)
		var half_depth := camera.size * 0.5 / down_component
		var limit_x := maxf(ROOM_HALF.x-half_width,0.0)
		var limit_z := maxf(ROOM_HALF.y-half_depth,0.0)
		var player_world: Vector2 = (game.player.global_position-ROOM_CENTER)/UNIT
		desired = Vector2(clampf(player_world.x,-limit_x,limit_x),clampf(player_world.y,-limit_z,limit_z))
	var blend := 1.0-exp(-7.0*maxf(dt,0.0))
	camera_focus = camera_focus.lerp(desired,blend)
	camera.position = CAMERA_OFFSET + Vector3(camera_focus.x,0,camera_focus.y)

func _process(_delta: float) -> void:
	if not test_active or not is_instance_valid(game.player): return
	if get_tree().paused:
		instructions.text = ""
		return
	if hud_language_25d != Settings.language:
		hud_language_25d = Settings.language
		var font: Font = load("res://assets/fonts/DejaVuSerif.ttf" if Settings.language == "ru" else "res://assets/fonts/PixelifySans.ttf")
		for text_label in [header,stats_line,instructions]: text_label.add_theme_font_override("font",font)
		for overlay in hud.get_children():
			if overlay.get_script() == preload("res://scripts/ui/combat_hud.gd"): overlay.ui_font = font
	_update_camera(_delta)
	game.player.external_aim_point = screen_to_arena(get_viewport().get_mouse_position())
	_sync_actors(_delta)
	_sync_interior_visibility()
	_sync_projectiles()
	_sync_loot(_delta)
	_sync_treasure_chest(_delta)
	room_shrines.sync(game,self,_delta)
	boss_fog_gate.sync(self,_delta)
	_draw_telegraphs()
	danger_zones_3d.rebuild(self)
	combat_vfx_3d.rebuild(self,camera)
	var threats := get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses") + get_tree().get_nodes_in_group("hostile_echoes")
	threat_edges.update_threats(camera,self,threats)
	if boss_test:
		if game.room_index == 11:
			header.text = Settings.l("HOLLOW KING  ·  2.5D TEST  ·  ECHOES %d / 5", "ПУСТОЙ КОРОЛЬ  ·  ТЕСТ 2.5D  ·  ЭХО %d / 5") % GameState.active_echo_count
		elif game.room_index == 8:
			header.text = Settings.l("ABYSSAL BEAST  ·  2.5D TEST  ·  ECHOES %d / 5", "ЗВЕРЬ БЕЗДНЫ  ·  ТЕСТ 2.5D  ·  ЭХО %d / 5") % GameState.active_echo_count
		elif game.room_index == 5:
			header.text = Settings.l("HOLLOW KNIGHT  ·  2.5D TEST  ·  ECHOES %d / 5", "ПУСТОЙ РЫЦАРЬ  ·  ТЕСТ 2.5D  ·  ЭХО %d / 5") % GameState.active_echo_count
		else:
			header.text = Settings.l("EXECUTIONER  ·  2.5D TEST  ·  ECHOES %d / 5", "ПАЛАЧ  ·  ТЕСТ 2.5D  ·  ЭХО %d / 5") % GameState.active_echo_count
	else:
		var area_name := Settings.l("CITADEL", "ЦИТАДЕЛЬ") if game.room_index >= 9 else (Settings.l("ABYSS", "БЕЗДНА") if game.room_index >= 6 else (Settings.l("TEMPLE", "ХРАМ") if game.room_index >= 3 else Settings.l("CATACOMBS", "КАТАКОМБЫ")))
		header.text = Settings.l("%s  ·  ROOM %d  ·  ECHOES %d / 5", "%s  ·  ЗАЛ %d  ·  ЭХО %d / 5") % [area_name,game.room_index+1,GameState.active_echo_count]
	combat_hud.use_gamepad_prompts = last_input_is_pad
	stats_line.text = Settings.l("HP  %d / %d\nSTAMINA  %d / %d", "ОЗ  %d / %d\nВЫНОСЛ.  %d / %d") % [game.player.hp,game.player.max_hp,game.player.stamina,game.player.max_stamina]
	if game.player.uses_mana(): stats_line.text += Settings.l("\nMANA  %d / %d", "\nМАНА  %d / %d") % [game.player.mana,game.player.max_mana]
	var nearest = game.nearest_loot() if game.mode == "game" and not game.player.dead else null
	instructions.add_theme_color_override("font_color",Color("e6d6bc"))
	if game.mode in ["altar", "inventory"] or (game.mode == "game" and (game.player.dead or not game.pending_rewards.is_empty())):
		instructions.text = ""
	elif is_instance_valid(nearest):
		var loot = preload("res://scripts/loot/loot_data.gd")
		var suffix := Settings.l("  ·  BAG FULL", "  ·  СУМКА ПОЛНА") if GameState.loot_bag.size() >= loot.CAPACITY else ""
		instructions.text = loot.rarity_name(nearest.item,Settings.language == "ru") + "  ·  " + loot.item_name(nearest.item,Settings.language == "ru") + suffix
		instructions.add_theme_color_override("font_color",loot.color(nearest.item))
		if suffix.is_empty(): instructions.text += "  ·  [" + _action_hint("interact") + "]"
	elif game.mode == "game" and game.loot_is_emerging_nearby():
		instructions.text = Settings.l("TREASURE EMERGING", "ДОБЫЧА ПОЯВЛЯЕТСЯ")
	elif not finale_error.is_empty():
		instructions.text = Settings.l("SAVE UNCERTAIN  ·  RESTART THE GAME", "СОХРАНЕНИЕ НЕЯСНО  ·  ПЕРЕЗАПУСТИТЕ ИГРУ") if finale_uncertain else Settings.l("SAVE FAILED  ·  CHECK SPACE AND RETRY", "ОШИБКА СОХРАНЕНИЯ  ·  ОСВОБОДИТЕ МЕСТО И ПОВТОРИТЕ")
	elif game.mode == "game" and is_instance_valid(game.treasure_chest) and not game.chest_opened and game.player.global_position.distance_to(game.treasure_chest.global_position) <= 75.0:
		instructions.text = Settings.l("TREASURE CHEST", "СУНДУК") + "  ·  [" + _action_hint("interact") + "]" if game.chest_nearby() else Settings.l("CHEST SEALED  ·  CLEAR THE ROOM", "СУНДУК ЗАПЕЧАТАН  ·  ОЧИСТИТЕ ЗАЛ")
	elif persistent_run and game.mode == "game" and game.room_index == 11 and game.room_cleared:
		instructions.text = Settings.l("THE CROWN AWAITS", "КОРОНА ЖДЁТ") + "  ·  [" + _action_hint("interact") + "]"
	elif not boss_test and persistent_run and game.mode == "game" and game.room_index == LAST_MAIN_ROOM and game.room_index == 10 and game.room_cleared and game.pending_rewards.is_empty() and _near_boss_fog():
		instructions.text = Settings.l("BEYOND THE FOG  ·  IN DEVELOPMENT", "ЗА ЗАВЕСОЙ  ·  В РАЗРАБОТКЕ")
	elif not boss_test and game.mode == "game" and game.room_index in [1,4,7,10] and _near_boss_fog():
		instructions.text = Settings.l("CROSS THE FOG" if game.room_cleared and game.pending_rewards.is_empty() else "THE FOG IS SEALED  ·  CLEAR THE ROOM", "ВОЙТИ В ТУМАН" if game.room_cleared and game.pending_rewards.is_empty() else "ТУМАН ЗАПЕЧАТАН  ·  ОЧИСТИТЕ ЗАЛ")
		if game.room_cleared and game.pending_rewards.is_empty(): instructions.text += "  ·  [" + _action_hint("interact") + "]"
	elif game.mode == "game" and game.room_cleared and is_instance_valid(game.hearth) and game.player.global_position.distance_to(game.hearth.global_position) <= 90.0:
		instructions.text = Settings.l("HEARTH SPENT", "ОЧАГ УГАС") if game.hearth_used else Settings.l("ECHO HEARTH  ·  REST AVAILABLE", "ОЧАГ ОТГОЛОСКОВ  ·  ОТДЫХ ДОСТУПЕН")
		if not game.hearth_used: instructions.text += "  ·  [" + _action_hint("interact") + "]"
	elif game.mode == "game" and game.room_cleared and is_instance_valid(game.altar_sprite) and game.player.global_position.distance_to(game.altar_sprite.global_position) <= 100.0:
		instructions.text = Settings.l("CURSED ALTAR  ·  SPENT" if game.altar_used else "CURSED ALTAR  ·  AVAILABLE", "ПРОКЛЯТЫЙ АЛТАРЬ  ·  УГАС" if game.altar_used else "ПРОКЛЯТЫЙ АЛТАРЬ  ·  ДОСТУПЕН")
		if not game.altar_used: instructions.text += "  ·  [" + _action_hint("curse_altar") + "]"
	elif game.mode == "death":
		instructions.text = Settings.l("YOU DIED  ·  TRY AGAIN", "ВЫ ПОГИБЛИ  ·  НАЧАТЬ СНОВА") if persistent_run else Settings.l("TEST COMPLETE  ·  PROGRESS NOT SAVED", "ТЕСТ ЗАВЕРШЁН  ·  ПРОГРЕСС НЕ СОХРАНЯЕТСЯ")
		instructions.text += "  ·  [" + _action_hint("interact") + "]"
	elif game.room_cleared and persistent_run and game.room_index >= LAST_MAIN_ROOM:
		instructions.text = Settings.l("END OF THE CURRENT 2.5D ROUTE  ·  CHECKPOINT SAVED", "КОНЕЦ ДОСТУПНОГО ПУТИ 2.5D  ·  СОХРАНЕНО")
	elif game.room_cleared and (boss_test or (not persistent_run and game.room_index >= 2)):
		instructions.text = Settings.l("TEST COMPLETE  ·  PROGRESS NOT SAVED", "ТЕСТ ЗАВЕРШЁН  ·  ПРОГРЕСС НЕ СОХРАНЯЕТСЯ")
		instructions.text += "  ·  [" + _action_hint("interact") + "]"
	elif game.room_cleared and game.room_index in [1,4,7,10] and not boss_test:
		instructions.text = Settings.l("ROOM CLEAR  ·  SEEK THE FOG GATE", "ЗАЛ ОЧИЩЕН  ·  НАЙДИТЕ ТУМАННУЮ ЗАВЕСУ")
	elif game.room_cleared:
		instructions.text = Settings.l("ROOM CLEAR  ·  NEXT ROOM AVAILABLE", "ЗАЛ ОЧИЩЕН  ·  ДОСТУПЕН СЛЕДУЮЩИЙ")
		instructions.text += "  ·  [" + _action_hint("interact") + "]"
	else:
		instructions.text = Settings.l("2.5D ROUTE  ·  IN DEVELOPMENT", "ПУТЬ 2.5D  ·  В РАЗРАБОТКЕ") if persistent_run else Settings.l("EXPERIMENTAL ARENA  ·  PROGRESS NOT SAVED", "ЭКСПЕРИМЕНТАЛЬНАЯ АРЕНА  ·  ПРОГРЕСС НЕ СОХРАНЯЕТСЯ")

func _sync_interior_visibility() -> void:
	# Scenery has no collision and is suppressed around actors or active area
	# warnings, so it cannot conceal a hit telegraph or trap a silhouette.
	# These tests are visual only: no geometry, RNG, attacks or Echo are altered.
	var interior: Node3D = citadel_interior if visual_area == 3 else (abyss_interior if visual_area == 2 else (temple_interior if visual_area == 1 else catacomb_interior))
	if not is_instance_valid(interior) or not interior.visible or not is_instance_valid(game.world): return
	var actor_points: Array[Vector3] = []
	for actor in get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses") + get_tree().get_nodes_in_group("echoes") + get_tree().get_nodes_in_group("hostile_echoes"):
		if is_instance_valid(actor) and simulation.is_ancestor_of(actor) and not actor.is_queued_for_deletion():
			actor_points.append(to_3d(actor.global_position))
	var warnings: Array = []
	for zone in game.world.get_children():
		if zone.get_script() != preload("res://scripts/enemies/danger_zone.gd") or zone.is_queued_for_deletion() or zone.exploded: continue
		if zone.source != null and (not is_instance_valid(zone.source) or ("dead" in zone.source and zone.source.dead)): continue
		warnings.append([to_3d(zone.global_position),float(zone.radius)/UNIT])
	for group in interior.get_children():
		var pos: Vector3 = group.global_position
		var show_group := true
		for point in actor_points:
			if Vector2(pos.x-point.x,pos.z-point.z).length_squared() < 1.45*1.45:
				show_group = false
				break
		if show_group:
			for warning in warnings:
				var point: Vector3 = warning[0]
				var reach: float = float(warning[1])+1.45
				if Vector2(pos.x-point.x,pos.z-point.z).length_squared() < reach*reach:
					show_group = false
					break
		group.visible = show_group

func _action_hint(action: String) -> String:
	return Settings.pad_name(action) if last_input_is_pad else Settings.key_name(action)

func _sprite() -> Sprite3D:
	var s := Sprite3D.new()
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.pixel_size = 1.0 / UNIT
	s.shaded = false
	s.double_sided = true
	add_child(s)
	return s

func _mark_actor_visuals(root_node: Node, is_player := false) -> void:
	if root_node is MeshInstance3D and root_node.get_script() != preload("res://scripts/experimental/ground_shadow_25d.gd"):
		root_node.layers |= 2
		if is_player: root_node.layers |= 4
	for child in root_node.get_children(): _mark_actor_visuals(child,is_player)

func _sync_actors(dt := 0.0) -> void:
	var actors := get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses") + get_tree().get_nodes_in_group("echoes") + get_tree().get_nodes_in_group("hostile_echoes")
	var seen := {}
	for actor in actors:
		if not is_instance_valid(actor) or not simulation.is_ancestor_of(actor): continue
		var id: int = actor.get_instance_id()
		seen[id] = true
		if not proxies.has(id):
			if actor.is_in_group("player"):
				var model = preload("res://scripts/experimental/hero_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model,true)
				proxies[id] = {"model": model}
			elif actor.is_in_group("echoes") or actor.is_in_group("hostile_echoes"):
				var model = preload("res://scripts/experimental/echo_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"echo_model": model}
			elif actor.is_in_group("bosses") and "kind" in actor and actor.kind == "executioner":
				var model = preload("res://scripts/experimental/executioner_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("bosses") and "kind" in actor and actor.kind == "hollow_knight":
				var model = preload("res://scripts/experimental/hollow_knight_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("bosses") and "kind" in actor and actor.kind == "hollow_king":
				var model = preload("res://scripts/experimental/hollow_king_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("bosses") and "kind" in actor and actor.kind == "abyssal_beast":
				var model = preload("res://scripts/experimental/abyssal_beast_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("enemies") and "kind" in actor and actor.kind == "abomination":
				var model = preload("res://scripts/experimental/abomination_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("enemies") and "kind" in actor and actor.kind == "cultist":
				var model = preload("res://scripts/experimental/cultist_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("enemies") and "kind" in actor and actor.kind == "brute":
				var model = preload("res://scripts/experimental/brute_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("enemies") and "kind" in actor and actor.kind == "wraith":
				var model = preload("res://scripts/experimental/wraith_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("enemies") and "kind" in actor and actor.kind == "hunter":
				var model = preload("res://scripts/experimental/hunter_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			elif actor.is_in_group("enemies") and "kind" in actor and actor.kind == "lost":
				var model = preload("res://scripts/experimental/lost_25d.gd").new()
				add_child(model)
				_mark_actor_visuals(model)
				proxies[id] = {"enemy_model": model}
			else:
				proxies[id] = {"body":_sprite(), "weapon":_sprite()}
		var proxy: Dictionary = proxies[id]
		if proxy.has("model"):
			proxy.model.sync(actor,to_3d(actor.global_position),dt)
			continue
		if proxy.has("echo_model"):
			proxy.echo_model.sync_echo(actor,to_3d(actor.global_position),dt)
			continue
		if proxy.has("enemy_model"):
			proxy.enemy_model.sync(actor,to_3d(actor.global_position),dt,camera)
			continue
		var body: Sprite3D = proxy.body
		var weapon: Sprite3D = proxy.weapon
		var visual: AnimatedSprite2D = actor.anim if "anim" in actor else actor.sprite
		if not is_instance_valid(visual) or visual.sprite_frames == null or not visual.sprite_frames.has_animation(visual.animation): continue
		var count := visual.sprite_frames.get_frame_count(visual.animation)
		if count <= 0: continue
		body.texture = visual.sprite_frames.get_frame_texture(visual.animation, clampi(visual.frame,0,count-1))
		var scale_: float = 1.55 if actor.is_in_group("bosses") else (1.35 if actor.is_in_group("player") or actor.is_in_group("echoes") or actor.is_in_group("hostile_echoes") else 1.25)
		body.scale = Vector3.ONE * scale_
		body.flip_h = visual.flip_h
		body.modulate = visual.modulate * actor.modulate
		body.position = to_3d(actor.global_position,0.55 if actor.is_in_group("bosses") else 0.43)
		if "weapon_sprite" in actor and is_instance_valid(actor.weapon_sprite):
			var source: Sprite2D = actor.weapon_sprite
			weapon.texture = source.texture
			weapon.scale = Vector3.ONE * 1.2
			weapon.modulate = source.modulate * actor.modulate
			weapon.position = body.position + camera.global_basis.x * 0.23 + camera.global_basis.y * -0.05 + camera.global_basis.z * 0.03
			weapon.rotation.z = source.rotation
			weapon.visible = source.visible and not actor.dead
		else: weapon.visible = false
	for id in proxies.keys():
		if not seen.has(id):
			if proxies[id].has("model"):
				proxies[id].model.queue_free()
			elif proxies[id].has("echo_model"):
				proxies[id].echo_model.queue_free()
			elif proxies[id].has("enemy_model"):
				proxies[id].enemy_model.queue_free()
			else:
				proxies[id].body.queue_free()
				proxies[id].weapon.queue_free()
			proxies.erase(id)

func _sync_treasure_chest(dt := 0.0) -> void:
	if not is_instance_valid(game.treasure_chest):
		if is_instance_valid(treasure_chest_visual): treasure_chest_visual.queue_free()
		treasure_chest_visual = null
		treasure_chest_source_id = 0
		return
	var source_id: int = game.treasure_chest.get_instance_id()
	if is_instance_valid(treasure_chest_visual) and source_id != treasure_chest_source_id:
		treasure_chest_visual.queue_free()
		treasure_chest_visual = null
	if not is_instance_valid(treasure_chest_visual):
		treasure_chest_visual = preload("res://scripts/experimental/treasure_chest_25d.gd").new()
		treasure_chest_source_id = source_id
		add_child(treasure_chest_visual)
	treasure_chest_visual.sync(to_3d(game.treasure_chest.global_position),game.chest_opened,dt)
	# Avoid obscuring actual area warnings; the authoritative chest remains intact.
	treasure_chest_visual.visible = true
	for zone in game.world.get_children():
		if zone.get_script() != preload("res://scripts/enemies/danger_zone.gd") or zone.is_queued_for_deletion() or zone.exploded: continue
		if zone.source != null and (not is_instance_valid(zone.source) or ("dead" in zone.source and zone.source.dead)): continue
		if zone.global_position.distance_to(game.treasure_chest.global_position) < float(zone.radius)+55.0:
			treasure_chest_visual.visible = false
			break

func _sync_loot(dt: float) -> void:
	var seen := {}
	var drop_script = preload("res://scripts/loot/loot_drop.gd")
	for drop in game.world.get_children():
		if drop.is_queued_for_deletion() or drop.get_script() != drop_script: continue
		var id: int = drop.get_instance_id()
		seen[id] = true
		if not loot_proxies.has(id):
			var visual = preload("res://scripts/experimental/loot_pickup_25d.gd").new()
			add_child(visual)
			visual.setup(drop)
			loot_proxies[id] = visual
		loot_proxies[id].sync(to_3d(drop.global_position),dt)
	for id in loot_proxies.keys():
		if not seen.has(id):
			loot_proxies[id].queue_free()
			loot_proxies.erase(id)
	# Nearby ground drops can otherwise print rarity names on top of each other.
	# Keep the colour/shape visible in flight, then stagger only visible labels.
	var placed: Array = []
	for id in loot_proxies:
		var visual = loot_proxies[id]
		if not visual.rarity_label.visible: continue
		var projected: Vector2 = camera.unproject_position(visual.icon.global_position)
		var used := []
		for previous in placed:
			if absf(previous.pos.x-projected.x) < 100.0 and absf(previous.pos.y-projected.y) < 38.0:
				used.append(previous.lane)
		var lane := 0
		while lane in used and lane < 3: lane += 1
		visual.label_lane = lane
		visual.rarity_label.position = visual.icon.position + Vector3(0,0.31+0.20*float(lane),0)
		placed.append({"pos":projected,"lane":lane})

func _sync_projectiles() -> void:
	var seen := {}
	var bolt_script = preload("res://scripts/player/soul_bolt.gd")
	var blade_script = preload("res://scripts/player/phantom_blade.gd")
	for node in game.world.get_children():
		if node.is_queued_for_deletion() or node.get_script() not in [bolt_script, blade_script]: continue
		var id: int = node.get_instance_id()
		seen[id] = true
		if not effect_proxies.has(id):
			if node.get_script() == bolt_script:
				var model = preload("res://scripts/experimental/soul_bolt_25d.gd").new()
				add_child(model)
				effect_proxies[id] = model
			else:
				effect_proxies[id] = _sprite()
		var effect = effect_proxies[id]
		if node.get_script() == bolt_script:
			effect.sync(node,to_3d(node.global_position,0.35))
		else:
			var sprite: Sprite3D = effect
			sprite.texture = load("res://assets/vfx/slash.png")
			sprite.position = to_3d(node.global_position, 0.35)
			sprite.scale = Vector3.ONE * 1.5
			sprite.modulate = Color(0.7,0.85,1.0,1.0) if node.from_echo else Color.WHITE
			sprite.rotation.z = -node.dir.angle()
	for id in effect_proxies.keys():
		if not seen.has(id):
			effect_proxies[id].queue_free()
			effect_proxies.erase(id)

func _draw_telegraphs() -> void:
	parry_warning_count = 0
	marker_mesh.clear_surfaces()
	marker_mesh.surface_begin(Mesh.PRIMITIVE_LINES,marker_material)
	for enemy in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("bosses"):
		if not simulation.is_ancestor_of(enemy) or enemy.state != "windup": continue
		marker_mesh.surface_set_color(Color(1.0,0.35,0.18,0.95))
		var center: Vector2 = enemy.global_position
		var direction: Vector2 = (enemy.attack_point - center).normalized()
		if direction.length_squared() < 0.001: direction = Vector2.RIGHT
		if enemy.chosen_pattern == "charge":
			var endpoint: Vector2 = center + direction * enemy.dash_warning_distance()
			var side: Vector2 = direction.orthogonal() * 38.0
			_line(center-side,endpoint-side)
			_line(center+side,endpoint+side)
			_arc(center,38.0,direction.angle()+PI/2.0,direction.angle()+3.0*PI/2.0)
			_arc(endpoint,38.0,direction.angle()-PI/2.0,direction.angle()+PI/2.0)
		elif enemy.chosen_pattern in ["shot", "volley"]:
			for angle in enemy.projectile_angles():
				var ray := Vector2.from_angle(angle)
				var side := ray.orthogonal() * 18.0
				marker_mesh.surface_set_color(Color(1.0,0.35,0.18,0.35))
				_line(center-side,center+ray*1018.0-side)
				_line(center+side,center+ray*1018.0+side)
				marker_mesh.surface_set_color(Color(1.0,0.35,0.18,0.9))
				_line(center,center+ray*1018.0)
		elif enemy.chosen_pattern in ["melee", "counter"]:
			var arc: float = enemy.melee_warning_arc()
			var radius: float = enemy.reach + 12.0
			_arc(center,radius,direction.angle()-arc,direction.angle()+arc)
			_line(center,center+Vector2.from_angle(direction.angle()-arc)*radius)
			_line(center,center+Vector2.from_angle(direction.angle()+arc)*radius)
			if enemy.melee_is_parryable():
				var tip: Vector2 = center + direction * (radius + 12.0)
				var side := direction.orthogonal()
				var points := [tip-direction*7.0,tip+side*6.0,tip+direction*7.0,tip-side*6.0]
				marker_mesh.surface_set_color(Color(0.72,0.92,1.0,0.98))
				for i in 4: _line(points[i],points[(i+1)%4])
				_line(tip-direction*3.0,tip+direction*3.0)
				parry_warning_count += 1
	for node in game.world.get_children():
		if node.get_script() == load("res://scripts/enemies/danger_zone.gd") and not node.exploded:
			marker_mesh.surface_set_color(node.warning_color)
			_arc(node.global_position,node.radius,0,TAU)
			var fraction: float = clampf(node.elapsed / maxf(node.delay,0.1),0.0,1.0)
			_arc(node.global_position,node.radius*0.82,-PI/2.0,-PI/2.0+TAU*fraction)
		elif node.get_script() == preload("res://scripts/player/ashen_nova.gd") and not node.is_queued_for_deletion():
			var c: Color = node.tint()
			var fade: float = 1.0-clampf(node.age/node.DURATION,0.0,1.0)
			marker_mesh.surface_set_color(Color(c.r,c.g,c.b,fade))
			_arc(node.global_position,node.RADIUS,0,TAU)
			_arc(node.global_position,node.RADIUS*(0.7+0.3*fade),0,TAU)
		elif node.get_script() == load("res://scripts/vfx/impact_feedback.gd") and not node.is_queued_for_deletion():
			var fade: float = 1.0-clampf(node.age/node.DURATION,0.0,1.0)
			marker_mesh.surface_set_color(Color(node.tint.r,node.tint.g,node.tint.b,fade))
			_arc(node.global_position,6.0 + 13.0*(1.0-fade),0,TAU)
		elif node.get_script() == load("res://scripts/vfx/weapon_trail.gd") and not node.is_queued_for_deletion():
			var c: Color = node.color()
			var t: float = node.progress()
			marker_mesh.surface_set_color(Color(c.r,c.g,c.b,c.a*(1.0-t)))
			if node.weapon_id == "abyssal_staff":
				_arc(node.global_position + Vector2.from_angle(node.aim)*25.0,5.0+11.0*t,0,TAU)
			else:
				var half: float = node.half_arc()
				var end: float = lerpf(node.aim-half,node.aim+half,0.35+0.65*t)
				var start: float = maxf(node.aim-half,end-half*(0.65+0.35*(1.0-t)))
				_arc(node.global_position,node.visual_radius(),start,end)
				if node.weapon_id == "twin_daggers":
					_arc(node.global_position,node.visual_radius()*0.78,2.0*node.aim-end,2.0*node.aim-start)
	# A degenerate transparent line keeps the surface valid on quiet frames.
	marker_mesh.surface_set_color(Color(0,0,0,0))
	marker_mesh.surface_add_vertex(Vector3.ZERO)
	marker_mesh.surface_add_vertex(Vector3.ZERO)
	marker_mesh.surface_end()

func _line(a: Vector2, b: Vector2) -> void:
	marker_mesh.surface_add_vertex(to_3d(a,0.05))
	marker_mesh.surface_add_vertex(to_3d(b,0.05))

func _arc(center: Vector2, radius: float, a: float, b: float) -> void:
	for i in 48:
		var p := center + Vector2.from_angle(lerpf(a,b,float(i)/48.0))*radius
		var q := center + Vector2.from_angle(lerpf(a,b,float(i+1)/48.0))*radius
		_line(p,q)
