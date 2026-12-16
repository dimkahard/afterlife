extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	game.start_game()
	await process_frame
	var p = game.player
	var e = get_nodes_in_group("enemies")[0]
	e.set_physics_process(false)
	e.global_position = p.global_position + Vector2(35,0)
	p.aim_angle = 0
	var stamina: float = p.stamina
	var health: float = e.hp
	p._try_light()
	assert(p.stamina < stamina)
	p._do_hit()
	assert(e.hp < health)
	print("PASS light attack costs stamina and deals damage")
	p._end_attack()
	p.stamina = p.max_stamina
	stamina = p.stamina
	p._try_heavy()
	assert(p.attacking and p.stamina < stamina)
	print("PASS heavy attack starts and spends stamina")
	p._end_attack()
	p.stamina = p.max_stamina
	p._try_dodge()
	assert(p.dodging and p.invuln > 0 and p.stamina < p.max_stamina)
	print("PASS dodge starts invulnerability and spends stamina")
	p.dodging = false
	p.invuln = 0
	var hp: float = p.hp
	p.take_damage(5, e, {})
	assert(p.hp < hp)
	print("PASS player damage")
	game.queue_free()
	await process_frame
	quit(0)
