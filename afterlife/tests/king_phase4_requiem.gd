extends SceneTree
func _initialize(): call_deferred("run")
func zones(world):
 return world.get_children().filter(func(n): return n.get_script() == load("res://scripts/enemies/danger_zone.gd") and not n.is_queued_for_deletion())
func run():
 var save = root.get_node("SaveSys")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 current_scene = game
 await process_frame
 game.start_game()
 game.room_index = 11
 game.make_room()
 await process_frame
 var king = get_nodes_in_group("bosses")[0]
 var player = game.player
 king.set_physics_process(false)
 player.set_physics_process(false)
 assert(king.kind == "hollow_king" and king.phase == 1)
 var patterns = load("res://scripts/bosses/patterns.gd")
 for phase in [1,2,3]:
  for turn in range(1,17): assert(patterns.select("hollow_king",phase,turn,150,0,false) != "requiem")
 king.take_damage(king.max_hp*0.31,player,{})
 assert(king.phase == 2)
 king.take_damage(king.max_hp*0.28,player,{})
 assert(king.phase == 3)
 king.take_damage(king.max_hp*0.24,player,{})
 assert(king.phase == 4)
 for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
 king.global_position = Vector2(750,360)
 player.global_position = Vector2(600,360)
 king.target = player
 king.state = "chase"
 king.attack_count = 3 # next ordinary AI turn selects the phase-four move
 assert(king._choose_pattern(150) == "requiem" and patterns.initiation_range("requiem",85) == 380.0)
 king._physics_process(0.001)
 assert(king.state == "windup" and king.chosen_pattern == "requiem")
 var found = zones(game.world)
 assert(found.size() == 5)
 for z in found: z.set_physics_process(false)
 var midpoint: Vector2 = player.global_position
 var expected_offsets := [Vector2.ZERO,Vector2(-105,0),Vector2(105,0),Vector2(0,-105),Vector2(0,105)]
 for i in 5:
  assert(found[i].source == king and found[i].radius == 50.0 and found[i].global_position == midpoint+expected_offsets[i])
  var beat := 0 if i == 0 else (1 if i <= 2 else 2)
  assert(is_equal_approx(found[i].delay,king.windup_total+float(beat)*0.34))
  assert(is_equal_approx(found[i].damage,king.damage*0.72))
 var d0: float = found[0].delay
 var d1: float = found[1].delay
 var d2: float = found[3].delay
 # Wave timers freeze alongside a staggered attacker.
 king.stagger = 1.0
 for z in found:
  z._physics_process(0.3)
  assert(z.elapsed == 0.0)
 king.stagger = 0.0
 player.hit_invuln = 0
 var hp: float = player.hp
 for z in found: z._physics_process(d0-0.01)
 assert(player.hp == hp and not found[0].exploded)
 for z in found: z._physics_process(0.02)
 assert(found[0].exploded and player.hp < hp and not found[1].exploded)
 # Escape from the cross before the later beats; no phantom damage.
 player.global_position = midpoint + Vector2(175,175)
 player.hit_invuln = 0
 hp = player.hp
 for z in found.slice(1): z._physics_process(d2-d0+0.02)
 assert(found[1].exploded and found[3].exploded and player.hp == hp)
 assert(d1 > d0 and d2 > d1)
 # A live Echo inside a delayed zone receives real damage and disperses.
 for z in found:
  if not z.is_queued_for_deletion(): z.queue_free()
 await process_frame
 king.target = player
 king._start_windup("requiem")
 found = zones(game.world)
 var echo = load("res://tests/support/fake_echo.gd").new()
 echo.position = found[1].global_position
 game.world.add_child(echo)
 found[1].set_physics_process(false)
 found[1]._physics_process(found[1].delay+0.001)
 assert(echo.hp < 100.0 and echo.dispersed and echo.last_dispersal == 3.0)
 # Remaining beats cancel immediately if their source dies.
 king.dead = true
 for z in found:
  if not z.exploded:
   z._physics_process(0.001)
   assert(z.is_queued_for_deletion())
 print("PASS King phase four AI, timed zones, real damage, escape, Echo, stagger and death cancellation")
 game.queue_free()
 await process_frame
 quit()
