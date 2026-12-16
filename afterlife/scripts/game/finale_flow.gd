extends RefCounted
## Pure state transitions for a future persistent 2.5D finale controller.
## Callers must persist each successful transition and handle I/O failures.
## Not yet connected to the main route. Never operates on GameState directly.
const CHOICES := ["throne", "release"]

static func _valid_data(data: Dictionary) -> bool:
 if not data.get("meta") is Dictionary: return false
 var meta: Dictionary = data.meta
 return meta.get("stats") is Dictionary and meta.get("endings") is Array

static func _eligible_checkpoint(data: Dictionary) -> bool:
 var run = data.get("run")
 if not run is Dictionary: return false
 if int(run.get("version",0)) != 1 or int(run.get("room_index",-1)) != 11: return false
 if run.get("cleared",false) != true: return false
 var pending = run.get("pending_rewards",null)
 return pending is Array and pending.is_empty()

static func prepare(data: Dictionary) -> bool:
 if not _valid_data(data) or not _eligible_checkpoint(data): return false
 if data.has("finale"):
  var old = data.finale
  return old is Dictionary and old.get("version") == 1 and old.get("phase") == "choice"
 data["finale"] = {"version":1, "phase":"choice"}
 return true

static func choose(data: Dictionary, id: String) -> bool:
 if not _valid_data(data) or id not in CHOICES: return false
 var finale = data.get("finale")
 if not finale is Dictionary or finale.get("version") != 1: return false
 if finale.get("phase") == "epilogue":
  return finale.get("ending") == id
 if finale.get("phase") != "choice" or not _eligible_checkpoint(data): return false
 var stats: Dictionary = data.meta.stats
 stats["wins"] = int(stats.get("wins",0))+1
 if not data.meta.endings.has(id): data.meta.endings.append(id)
 data["run"] = null
 data["finale"] = {"version":1, "phase":"epilogue", "ending":id}
 return true

static func dismiss(data: Dictionary) -> bool:
 var finale = data.get("finale")
 if not finale is Dictionary or finale.get("version") != 1: return false
 if finale.get("phase") != "epilogue" or finale.get("ending") not in CHOICES: return false
 data.erase("finale")
 return true
