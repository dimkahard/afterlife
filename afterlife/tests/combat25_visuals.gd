extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 var before = save.data.duplicate(true)
 main.open_experimental_25d()
 await process_frame
 var exp = main.experiment_25d
 var enemy = get_nodes_in_group("enemies")[0]
 enemy.set_physics_process(false)
 enemy.attack_point = enemy.global_position + Vector2(100,0)
 enemy.windup_total = 1.0
 enemy.timer = 0.5
 for pattern in ["melee","charge","shot","volley"]:
  enemy.chosen_pattern = pattern
  enemy.state = "windup"
  exp._draw_telegraphs()
 root.get_node("Settings").blood_enabled = false
 enemy.take_damage(1,exp.game.player,{"echo":true})
 assert(get_nodes_in_group("impact_feedback").size() >= 1)
 exp._draw_telegraphs()
 for weapon in ["broken_blade", "reaper", "twin_daggers", "abyssal_staff"]:
  var trail = load("res://scripts/vfx/weapon_trail.gd").new()
  trail.weapon_id = weapon
  trail.allegiance = "echo"
  exp.game.world.add_child(trail)
  exp._draw_telegraphs()
  assert(exp.marker_mesh.get_surface_count() == 1)
  trail.queue_free()
 print("PASS 2.5D warning, hit-feedback and four weapon-trail projection paths")
 main.close_experimental_25d()
 await process_frame
 assert(save.data == before)
 main.queue_free()
 await process_frame
 quit(0)
