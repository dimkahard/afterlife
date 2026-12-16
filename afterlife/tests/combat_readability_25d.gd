extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var settings = root.get_node("Settings")
 settings.language = "ru"
 root.get_node("SaveSys").reset_all()
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.confirm_new_game()
 await process_frame
 var exp = main.experiment_25d
 var hud = exp.combat_hud
 assert(hud.ability_binding("q") == settings.key_name("ability_q"))
 assert(settings.rebind_key("ability_q",KEY_K) == "")
 assert(hud.ability_binding("q") == "K")
 var pad_event = InputEventJoypadButton.new()
 pad_event.pressed = true
 pad_event.button_index = 18
 assert(settings.rebind_pad("ability_q",pad_event) == "")
 hud.use_gamepad_prompts = true
 assert(hud.ability_binding("q") == "#18")
 hud.use_gamepad_prompts = false
 assert(hud.ability_binding("q") == "K")
 assert(exp.stats_line.get_theme_stylebox("normal") is StyleBoxFlat)
 assert(exp.stats_line.text.contains("\n") and exp.stats_line.text.contains("ВЫНОСЛ."))
 var fill = exp.get_node("HeroReadabilityFill")
 assert(fill.light_cull_mask == 4 and not fill.shadow_enabled)
 exp._sync_actors(0.0)
 var hero = exp.proxies[exp.game.player.get_instance_id()].model
 var mesh = hero.model.find_child("Right hand",true,false)
 assert(mesh is MeshInstance3D and mesh.layers & 4)
 var shadow = hero.find_children("*","MeshInstance3D",true,false).filter(func(n): return n.get_script() == load("res://scripts/experimental/ground_shadow_25d.gd"))
 assert(not shadow.is_empty() and not shadow[0].layers & 4)
 for e in get_nodes_in_group("enemies"):
  if exp.proxies.has(e.get_instance_id()):
   var en = exp.proxies[e.get_instance_id()].get("enemy_model")
   if en:
    for n in en.find_children("*","MeshInstance3D",true,false): assert(not n.layers & 4)
 settings.reset_bindings()
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS live keyboard and gamepad binding labels, resource backing and hero-only fill")
 quit()
