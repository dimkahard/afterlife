extends Node
## AudioMgr: music & sfx playback with buses, crossfade, and procedural SFX fallback.

var music_players: Array[AudioStreamPlayer] = []
var sfx_pool: Array[AudioStreamPlayer] = []
var current_music_id: String = ""
var _music_idx: int = 0
var _streams: Dictionary = {}   # id -> AudioStream
var _sfx_streams: Dictionary = {} # name -> AudioStream
var _music_tweens: Dictionary = {} # player instance -> only its current fade
var _last_loot_cue_usec := -1000000
var _last_loot_cue_rank := -1

const SFX_NAMES := [
	"swing", "swing_heavy", "hit", "crit", "hit_taken", "dodge", "roll",
	"death", "enemy_die", "boss_roar", "pickup", "ui_move", "ui_accept",
	"ui_back", "ability", "dash", "echo_spawn", "echo_hit", "door",
	"level_up", "heal", "stagger", "shield", "boss_hit", "soul_gain",
	"telegraph", "projectile", "wall", "chest", "altar", "warning", "parry",
	"chest_open", "loot_common", "loot_magic", "loot_rare", "loot_legendary",
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		add_child(p)
		music_players.append(p)
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_pool.append(p)
	_settings_changed()

func _settings_changed() -> void:
	Settings.apply_audio()

# ---------- music ----------
func play_music(id: String, fade := 1.0) -> void:
	if id == current_music_id:
		return
	var stream := _get_music(id)
	if stream == null:
		return # Keep the current track and allow retry if an asset is missing.
	current_music_id = id
	# fade out old
	for p in music_players:
		if p.playing:
			_fade_out(p, fade)
	_music_idx = (_music_idx + 1) % music_players.size()
	var target := music_players[_music_idx]
	target.stream = stream
	target.volume_db = -40.0
	target.play()
	_fade_in(target, fade, -40.0)

func stop_music(fade := 1.5) -> void:
	current_music_id = ""
	for p in music_players:
		if p.playing:
			_fade_out(p, fade)

func _get_music(id: String) -> AudioStream:
	if _streams.has(id):
		return _streams[id]
	var path := "res://assets/audio/music/%s.ogg" % id
	if ResourceLoader.exists(path):
		var s = load(path)
		if s is AudioStreamOggVorbis: s.loop = true
		_streams[id] = s
		return s
	return null

func _cancel_music_fade(p: AudioStreamPlayer) -> void:
	var old = _music_tweens.get(p.get_instance_id())
	if old is Tween and old.is_valid(): old.kill()
	_music_tweens.erase(p.get_instance_id())

func _fade_in(p: AudioStreamPlayer, dur: float, from_db: float) -> void:
	_cancel_music_fade(p)
	var tw := create_tween()
	_music_tweens[p.get_instance_id()] = tw
	tw.tween_property(p, "volume_db", 0.0, maxf(0.0, dur)).from(from_db)

func _fade_out(p: AudioStreamPlayer, dur: float) -> void:
	_cancel_music_fade(p)
	var tw := create_tween()
	_music_tweens[p.get_instance_id()] = tw
	tw.tween_property(p, "volume_db", -40.0, maxf(0.0, dur))
	tw.tween_callback(p.stop)

# ---------- sfx ----------
func sfx(name: String, pitch_var := 0.08, vol_db := 0.0) -> void:
	var stream := _get_sfx(name)
	if stream == null:
		return
	for p in sfx_pool:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = 1.0 + (randf_range(-pitch_var, pitch_var) if pitch_var > 0.0 else 0.0)
			p.volume_db = vol_db
			p.play()
			return
	# steal first
	var p := sfx_pool[0]
	p.stream = stream
	p.pitch_scale = 1.0 + (randf_range(-pitch_var, pitch_var) if pitch_var > 0.0 else 0.0)
	p.volume_db = vol_db
	p.play()

# One cue per drop group. A brief limiter prevents many kills from stacking the
# same chime; a higher rarity can still interrupt the suppression immediately.
# Time and pitch affect audio only, never reward selection or gameplay RNG.
func loot_drop_cue(items: Array) -> void:
	var ranks := {"common":0,"magic":1,"rare":2,"legendary":3}
	var best := -1
	var tier := ""
	for item in items:
		if not item is Dictionary: continue
		var rarity := str(item.get("rarity",""))
		var rank: int = ranks.get(rarity,-1)
		if rank > best:
			best = rank
			tier = rarity
	if best < 0: return
	var now := Time.get_ticks_usec()
	if now-_last_loot_cue_usec < 150000 and best <= _last_loot_cue_rank: return
	_last_loot_cue_usec = now
	_last_loot_cue_rank = best
	sfx("loot_"+tier,0.0,-9.0 if best < 2 else -7.0)

func _get_sfx(name: String) -> AudioStream:
	if _sfx_streams.has(name):
		return _sfx_streams[name]
	var path := "res://assets/audio/sfx/%s.ogg" % name
	if ResourceLoader.exists(path):
		var s = load(path)
		_sfx_streams[name] = s
		return s
	return null

func has_sfx(name: String) -> bool:
	return ResourceLoader.exists("res://assets/audio/sfx/%s.ogg" % name)
