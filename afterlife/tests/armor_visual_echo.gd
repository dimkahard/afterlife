extends SceneTree
func _initialize(): call_deferred("run")
func run():
 var art = load("res://scripts/player/player_art.gd")
 var plain: SpriteFrames = art.frames("")
 var armored: SpriteFrames = art.frames("brute_plate")
 assert(plain != armored and art.frames("brute_plate") == armored)
 for animation in ["idle","run","attack","dodge","hurt","death","cast"]:
  assert(plain.has_animation(animation) and armored.has_animation(animation))
  assert(plain.get_frame_count(animation) == armored.get_frame_count(animation))
  for i in plain.get_frame_count(animation):
   var a: Texture2D = plain.get_frame_texture(animation,i)
   var b: Texture2D = armored.get_frame_texture(animation,i)
   assert(a != null and b != null and a.get_size() == b.get_size())
 var save = root.get_node("SaveSys")
 var state = root.get_node("GameState")
 save.reset_all()
 var game = load("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 await process_frame
 game.start_game()
 await process_frame
 var p = game.player
 p.set_physics_process(false)
 p.anim.play("run")
 p.anim.set_frame_and_progress(2,0.45)
 p.anim.flip_h = true
 var item = {"v":3,"base":"armor","rarity":"rare","armor":"brute_plate"}
 state.loot_bag.append(item)
 game.show_inventory()
 game.equip_loot(0)
 assert(p.visual_armor_id == "brute_plate" and p.anim.sprite_frames == armored)
 assert(p.anim.animation == "run" and p.anim.frame == 2 and is_equal_approx(p.anim.frame_progress,0.45) and p.anim.flip_h and p.anim.is_playing())
 assert(game.recorder.events.back()[1] == "armor" and game.recorder.events.back()[2].id == "brute_plate")
 var before: int = game.recorder.events.size()
 game.equip_loot(0)
 assert(p.visual_armor_id == "" and p.anim.sprite_frames == plain and game.recorder.events.back()[2].id == "")
 assert(game.recorder.events.size() == before+1)
 game.equip_loot(0)
 game.close_inventory()
 # A new room starts with an explicit armor event, so older Echoes do not depend on current equipment.
 game.make_room()
 await process_frame
 assert(game.player.visual_armor_id == "brute_plate")
 assert(game.recorder.events.size() == 1 and game.recorder.events[0][1] == "armor")
 var rec = load("res://scripts/echo/echo_recorder.gd").from_dict({"room":"fixed_room_00","geometry":"arena_1280x720_v1","t":5.0,"s":[[0,250,360,0,"idle"],[5,250,360,0,"idle"]],"e":[]})
 for path in ["res://scripts/echo/echo_ghost.gd","res://scripts/bosses/mirror_echo.gd"]:
  var ghost = load(path).new()
  ghost.setup(rec,0,Vector2.ZERO,state.stats)
  game.world.add_child(ghost)
  ghost.set_physics_process(false)
  var color: Color = ghost.anim.modulate
  ghost._fire_event(0,[0,"armor",{"id":"brute_plate"}])
  assert(ghost.visual_armor_id == "brute_plate" and ghost.anim.sprite_frames == armored and ghost.anim.modulate == color)
  ghost._fire_event(1,[0,"armor",{"id":"not_a_real_item"}])
  assert(ghost.visual_armor_id == "brute_plate")
  ghost._fire_event(2,[0,"armor",{"id":""}])
  assert(ghost.visual_armor_id == "" and ghost.anim.sprite_frames == plain)
  ghost.queue_free()
 print("PASS armor frame parity, animation continuity, room recording, Echo and hostile reflection visuals")
 game.queue_free()
 await process_frame
 quit(0)
