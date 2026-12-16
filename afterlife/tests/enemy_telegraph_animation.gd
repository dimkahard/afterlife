extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	game.start_game()
	await process_frame
	for e in get_nodes_in_group("enemies"): e.set_physics_process(false)
	var hero = game.player
	hero.set_physics_process(false)
	hero.global_position = Vector2(630,360)
	hero.invuln = 0.0
	var foe = get_nodes_in_group("enemies")[0]
	foe.global_position = Vector2(600,360)
	foe.target = hero
	foe._start_windup("melee")
	var initial: float = hero.hp
	var windup: float = foe.windup_total
	assert(foe.sprite.animation == "attack" and foe.sprite.frame == 0 and not foe.sprite.is_playing())
	foe._physics_process(windup * 0.55)
	assert(foe.state == "windup" and foe.sprite.frame == 1 and hero.hp == initial)
	foe._physics_process(windup * 0.46)
	assert(foe.state == "recover" and foe.sprite.frame == 2 and foe.sprite.is_playing())
	assert(hero.hp < initial)
	print("PASS visible windup frames precede actual damage and active strike animation")
	var hunter = load("res://scripts/enemies/fighter.gd").new()
	hunter.kind = "hunter"
	game.world.add_child(hunter)
	hunter.set_physics_process(false)
	hunter.target = hero
	hunter.global_position = Vector2(450,360)
	hunter._start_windup("charge")
	hunter._resolve_windup([hero])
	assert(hunter.dash_time == 0.22)
	var abom = load("res://scripts/enemies/fighter.gd").new()
	abom.kind = "abomination"
	game.world.add_child(abom)
	abom.set_physics_process(false)
	abom.target = hero
	abom.global_position = Vector2(450,360)
	abom._start_windup("charge")
	abom._resolve_windup([hero])
	assert(abom.dash_time == 0.38)
	print("PASS hunter and abomination use different charge durations")
	game.queue_free()
	await process_frame
	quit()
