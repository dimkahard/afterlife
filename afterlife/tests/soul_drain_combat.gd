extends SceneTree
## Real casts with frozen physics: resource, recording, target vulnerability and Echo.
func _initialize(): call_deferred("run")
func run():
 var save = root.get_node("SaveSys")
 save.data = save._default_data()
 save.writes_suspended = true
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.start_game()
 var p = main.player
 p.set_physics_process(false)
 for e in get_nodes_in_group("enemies") + get_nodes_in_group("bosses"):
  e.queue_free()
 await process_frame
 var gs = root.get_node("GameState")
 gs.abilities.e = "soul_drain"
 p.hp = 40.0
 var initial_stamina: float = p.stamina
 var events: int = main.recorder.events.size()
 p._try_ability("e")
 assert(p.stamina == initial_stamina and p.hp == 40.0 and not p.cooldowns.has("soul_drain"))
 assert(main.recorder.events.size() == events and p.state != p.S.CAST)
 var wraith = load("res://scripts/enemies/fighter.gd").new()
 wraith.kind = "wraith"
 main.world.add_child(wraith)
 wraith.set_physics_process(false)
 wraith.global_position = p.global_position+Vector2(30,0)
 wraith.state = "chase"
 wraith.age = .2
 assert(wraith._is_ethereal())
 p._try_ability("e")
 assert(p.stamina == initial_stamina and p.hp == 40.0 and not p.cooldowns.has("soul_drain"))
 assert(main.recorder.events.size() == events)
 var lost = load("res://scripts/enemies/fighter.gd").new()
 lost.kind = "lost"
 main.world.add_child(lost)
 lost.set_physics_process(false)
 lost.global_position = p.global_position+Vector2(70,0)
 var wraith_hp: float = wraith.hp
 var lost_hp: float = lost.hp
 p._try_ability("e")
 assert(wraith.hp == wraith_hp and lost.hp < lost_hp and p.hp > 40.0)
 assert(is_equal_approx(p.stamina,initial_stamina-20.0) and p.cooldowns.soul_drain == 10.0)
 assert(main.recorder.events.size() == events+1 and main.recorder.events.back()[2].id == "soul_drain")
 # Staff consumes mana only on success; no valid target cannot start a cast.
 p.state = p.S.IDLE
 p.cooldowns.soul_drain = 0.0
 p.weapon_id = "abyssal_staff"
 lost.global_position = p.global_position+Vector2(200,0)
 var mana: float = p.mana
 var stam: float = p.stamina
 p._try_ability("e")
 assert(p.mana == mana and p.stamina == stam and p.cooldowns.soul_drain == 0.0)
 lost.global_position = p.global_position+Vector2(70,0)
 lost.hp = lost.max_hp
 p.hp = 40.0
 p._try_ability("e")
 assert(is_equal_approx(p.mana,mana-20.0) and p.stamina == stam and lost.hp < lost.max_hp and p.hp > 40.0)
 # Real Echo uses identical target rules; an ethereal Wraith cannot heal it.
 var ghost = load("res://scripts/echo/echo_ghost.gd").new()
 main.world.add_child(ghost)
 ghost.set_physics_process(false)
 ghost.global_position = p.global_position
 ghost.hp = 20.0
 lost.global_position = p.global_position+Vector2(200,0)
 ghost._fire_event(0,main.recorder.events[events])
 assert(ghost.hp == 20.0 and wraith.hp == wraith_hp)
 lost.global_position = p.global_position+Vector2(70,0)
 lost.hp = lost.max_hp
 ghost._fire_event(0,main.recorder.events[events])
 assert(ghost.hp > 20.0 and lost.hp < lost.max_hp and wraith.hp == wraith_hp)
 # Direct rejection must never cause healing even if targeting changes in future.
 var rules = load("res://scripts/player/soul_drain_rules.gd")
 assert(not rules.deal_damage(wraith,p,100.0))
 main.queue_free()
 await process_frame
 print("PASS Soul Drain: no-target and ethereal rejection, stamina/mana, recording, vulnerable target and Echo healing")
 quit()
