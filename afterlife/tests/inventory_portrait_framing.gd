extends SceneTree
## Staged inventory, checks all equipped weapons and both armors in portrait.
func _initialize(): call_deferred("run")
func check_meshes(node: Node, camera: Camera3D, vp: SubViewport) -> int:
 var count := 0
 if node is MeshInstance3D and node.is_visible_in_tree() and node.mesh != null:
  var a: AABB = node.get_aabb()
  for i in 8:
   var p: Vector3 = node.global_transform * (a.position + Vector3(a.size.x if i&1 else 0.0,a.size.y if i&2 else 0.0,a.size.z if i&4 else 0.0))
   var pixel: Vector2 = camera.unproject_position(p)
   if pixel.x < 2 or pixel.x > vp.size.x-2 or pixel.y < 2 or pixel.y > vp.size.y-2:
    print("OUT OF FRAME ",node.name," ",pixel," viewport ",vp.size)
    return -10000
  count += 1
 for c in node.get_children(): count += check_meshes(c,camera,vp)
 return count
func run():
 var state = root.get_node("GameState")
 var main = load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 main.open_experimental_25d()
 await process_frame
 var game = main.experiment_25d.game
 game.show_inventory()
 var screen = game.inventory_layer.get_child(0)
 for weapon in ["broken_blade","reaper","twin_daggers","abyssal_staff","grave_sabre","hunter_fang"]:
  for armor in ["","brute_plate","hunter_mantle"]:
   state.weapon_id = weapon
   state.loot_bag = [] if armor == "" else [{"v":3,"base":"armor","rarity":"rare","armor":armor}]
   state.equipped_armor_index = -1 if armor == "" else 0
   screen.rebuild()
   var vp = screen.get_node("EquipmentPortrait")
   var h = vp.find_child("PortraitHero",true,false)
   var camera = vp.get_camera_3d()
   assert(h.displayed_armor == armor)
   assert(check_meshes(h,camera,vp) > 10)
 main.close_experimental_25d()
 main.queue_free()
 await process_frame
 print("PASS portrait framing for six weapons and three armor states")
 quit()
