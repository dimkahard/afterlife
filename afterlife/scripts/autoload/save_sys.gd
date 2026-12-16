extends Node
## Save System: JSON save with atomic write + backup + corruption recovery.

const SAVE_PATH := "user://save.json"
const TMP_PATH := "user://save.json.tmp"
const BAK_PATH := "user://save.json.bak"
const BAK_TMP_PATH := "user://save.json.bak.tmp"

var data: Dictionary = {}
# Experimental views can run with a deep in-memory copy and no file writes.
var writes_suspended := false

func _ready() -> void:
	data = _default_data()
	load_game()

func _default_data() -> Dictionary:
	return {
		"version": 1,
		"meta": {
			"shards": 0,
			"total_shards_earned": 0,
			"upgrades": {},        # id -> level
			"skills": {},          # permanent researched nodes
			"legacy_skill_abilities": [], # older saves keep their original loadout
			"achievements": {},    # id -> true
			"stats": {
				"deaths": 0, "wins": 0, "kills": 0,
				"bosses_killed": 0, "max_echoes": 0,
				"play_time": 0.0, "runs": 0,
				"damage_dealt": 0, "damage_taken": 0,
				"echo_hits": 0, "perfect_dodges": 0,
			},
			"weapons_unlocked": ["broken_blade"],
			"abilities_unlocked": ["shadow_dash"],
			"artifacts_found": [],
			"endings": [],
			"secret_boss_unlocked": false,
			"story_flags": {},
			"first_run_done": false,
		},
		"run": null,   # active run snapshot or null
		"echoes": {},  # room_id -> [recording, ...] (max 6 each)
		"settings_hint": {},
	}

func load_game() -> void:
	# 1) try main, 2) backup, 3) reset
	for path in [SAVE_PATH, TMP_PATH, BAK_PATH]:
		var parsed = _read_json(path)
		if _is_valid_save(parsed):
			# Existing players already had all five active abilities: preserve them.
			var legacy: bool = not parsed["meta"].has("skills")
			data = _merge(_default_data(), parsed)
			if legacy:
				data["meta"]["legacy_skill_abilities"] = ["blood_pact", "abyssal_wave", "soul_drain"]
			return
	# corrupted or missing -> keep defaults (do not overwrite existing files until next save)

func _is_valid_save(value) -> bool:
	if not value is Dictionary: return false
	if not value.get("meta", null) is Dictionary: return false
	var meta: Dictionary = value["meta"]
	if not meta.get("stats", null) is Dictionary: return false
	if not meta.get("upgrades", null) is Dictionary: return false
	if not meta.get("achievements", null) is Dictionary: return false
	if value.has("echoes") and not value["echoes"] is Dictionary: return false
	return true

func _read_json(path: String):
	if not FileAccess.file_exists(path):
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	var text := f.get_as_text()
	f.close()
	if text.strip_edges().is_empty():
		return null
	var json := JSON.new()
	if json.parse(text) != OK: return null
	return json.data

func _merge(base: Dictionary, over: Dictionary) -> Dictionary:
	var out := base.duplicate(true)
	for k in over:
		if out.has(k) and out[k] is Dictionary and over[k] is Dictionary:
			out[k] = _merge(out[k], over[k])
		else:
			out[k] = over[k]
	return out

func save_game() -> bool:
	if writes_suspended: return false
	# Write and verify the new save before touching any known-good copy.
	var tmp := FileAccess.open(TMP_PATH, FileAccess.WRITE)
	if tmp == null:
		push_error("SaveSys: cannot open temporary save")
		return false
	tmp.store_string(JSON.stringify(data))
	tmp.flush()
	tmp.close()
	if not _is_valid_save(_read_json(TMP_PATH)):
		push_error("SaveSys: temporary save failed verification")
		return false
	# Only replace the backup with a verified main file. A corrupted main must
	# never destroy the last good backup after recovery.
	if _is_valid_save(_read_json(SAVE_PATH)):
		var current := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var backup_tmp := FileAccess.open(BAK_TMP_PATH, FileAccess.WRITE)
		if current == null or backup_tmp == null:
			push_error("SaveSys: cannot create backup; main save left intact")
			return false
		backup_tmp.store_string(current.get_as_text())
		backup_tmp.flush()
		backup_tmp.close()
		current.close()
		if not _is_valid_save(_read_json(BAK_TMP_PATH)):
			push_error("SaveSys: backup verification failed")
			return false
		var old_backup := ProjectSettings.globalize_path(BAK_PATH)
		if FileAccess.file_exists(BAK_PATH): DirAccess.remove_absolute(old_backup)
		var backup_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(BAK_TMP_PATH), old_backup)
		if backup_error != OK:
			push_error("SaveSys: backup rename failed %s" % backup_error)
			return false
	# On platforms where replacement is not supported, remove the old main only
	# after a verified backup exists. TMP_PATH is also a recovery candidate.
	if FileAccess.file_exists(SAVE_PATH):
		var remove_err := DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		if remove_err != OK:
			push_error("SaveSys: could not replace main save %s" % remove_err)
			return false
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(TMP_PATH), ProjectSettings.globalize_path(SAVE_PATH))
	if err != OK:
		push_error("SaveSys: commit failed; temporary and backup copies retained: %s" % err)
		return false
	return true

func reset_all() -> void:
	data = _default_data()
	save_game()

# ---- convenience ----
func meta() -> Dictionary:
	return data["meta"]

func stats() -> Dictionary:
	return data["meta"]["stats"]

func add_achievement(id: String) -> bool:
	var ach: Dictionary = data["meta"]["achievements"]
	if ach.has(id):
		return false
	ach[id] = true
	save_game()
	return true

func add_shards(n: int) -> void:
	data["meta"]["shards"] = int(data["meta"]["shards"]) + n
	data["meta"]["total_shards_earned"] = int(data["meta"]["total_shards_earned"]) + n

# ---- echoes ----
const MAX_ECHOES_PER_ROOM := 5

func add_echo(room_id: String, recording: Dictionary, persist: bool = true) -> void:
	if not data.has("echoes"):
		data["echoes"] = {}
	var arr: Array = data["echoes"].get(room_id, [])
	arr.append(recording)
	while arr.size() > MAX_ECHOES_PER_ROOM:
		arr.pop_front()
	data["echoes"][room_id] = arr
	if persist: save_game()

func get_echoes(room_id: String) -> Array:
	return data.get("echoes", {}).get(room_id, [])

func echo_count() -> int:
	var n := 0
	for k in data.get("echoes", {}):
		n += data["echoes"][k].size()
	return n
