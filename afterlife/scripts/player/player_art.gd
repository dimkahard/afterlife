extends RefCounted
## Shared immutable SpriteFrames for the original hero and supported armor.
## The armor ID is a whitelist; no path from a save is ever loaded directly.
static var _cache := {}
const SPECS := [["idle",4,6.0],["run",4,10.0],["attack",12,16.0],["dodge",4,16.0],["hurt",2,10.0],["death",5,7.0],["cast",4,12.0]]

static func supported(id: String) -> bool:
	return id in ["", "brute_plate", "hunter_mantle"]

static func frames(id: String) -> SpriteFrames:
	if not supported(id): id = ""
	if _cache.has(id): return _cache[id]
	var directory := "res://assets/sprites/player" if id == "" else "res://assets/sprites/player_armor/" + id
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for spec in SPECS:
		var name_: String = spec[0]
		var count: int = spec[1]
		var texture: Texture2D = load("%s/%s.png" % [directory,name_])
		if texture == null:
			push_error("Missing hero art: %s/%s.png" % [directory,name_])
			continue
		sf.add_animation(name_)
		sf.set_animation_speed(name_,float(spec[2]))
		sf.set_animation_loop(name_,name_ in ["idle","run"])
		for i in count:
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(float(i)*texture.get_width()/count,0,float(texture.get_width())/count,texture.get_height())
			sf.add_frame(name_,atlas)
	_cache[id] = sf
	return sf

static func apply(sprite: AnimatedSprite2D, id: String) -> bool:
	if not is_instance_valid(sprite) or not supported(id): return false
	var next := frames(id)
	if sprite.sprite_frames == next: return true
	var name_: StringName = sprite.animation
	var frame_: int = sprite.frame
	var progress_: float = sprite.frame_progress
	var playing := sprite.is_playing()
	sprite.sprite_frames = next
	if not next.has_animation(name_): name_ = &"idle"
	if playing: sprite.play(name_)
	else:
		sprite.animation = name_
		sprite.pause()
	sprite.set_frame_and_progress(clampi(frame_,0,next.get_frame_count(name_)-1),progress_)
	return true
