extends Button
## Inventory-only drag source or equipment target. Ownership and item snapshot
## are verified again on drop; no bag reordering or discard-by-drag is implied.
const Loot = preload("res://scripts/loot/loot_data.gd")
var inventory_screen: Control
var bag_index := -1
var equipment_type := ""

func _get_drag_data(_at_position: Vector2) -> Variant:
 if not is_instance_valid(inventory_screen) or bag_index < 0 or bag_index >= GameState.loot_bag.size(): return null
 var item: Dictionary = GameState.loot_bag[bag_index]
 if not Loot.valid(item): return null
 var icon := TextureRect.new()
 icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 icon.texture = load(Loot.icon_path(item))
 icon.size = Vector2(44,44)
 icon.position = Vector2(-22,-22)
 icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 var preview := Control.new()
 preview.add_child(icon)
 set_drag_preview(preview)
 return {"inventory_owner":inventory_screen.get_instance_id(),"bag_index":bag_index,"item":item.duplicate(true)}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
 if not is_instance_valid(inventory_screen) or equipment_type.is_empty() or not data is Dictionary: return false
 if int(data.get("inventory_owner",0)) != inventory_screen.get_instance_id(): return false
 var index := int(data.get("bag_index",-1))
 if index < 0 or index >= GameState.loot_bag.size(): return false
 var item = data.get("item",null)
 if not Loot.valid(item) or GameState.loot_bag[index] != item: return false
 match equipment_type:
  "Weapon": return Loot.is_weapon(item) and GameState.equipped_weapon_index != index
  "Armor": return Loot.is_armor(item) and GameState.equipped_armor_index != index
  "Relic": return not Loot.is_weapon(item) and not Loot.is_armor(item) and GameState.equipped_loot_index != index
 return false

func _drop_data(at_position: Vector2, data: Variant) -> void:
 if not _can_drop_data(at_position,data): return
 # Deferring prevents freeing/rebuilding the target inside Godot's drop callback.
 inventory_screen.call_deferred("_equip_from_drag",int(data.bag_index),str(equipment_type),data.item.duplicate(true))
