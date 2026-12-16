extends RefCounted
## Persist a complete candidate snapshot and distinguish retryable failure from
## uncertain replacement. All snapshots stay in RAM until verified on disk.
## Uncertain outcomes must block any further writes until process restart.
static func persist(save, candidate: Dictionary) -> String:
 var previous: Dictionary = save.data
 var old_disk = save._read_json(save.SAVE_PATH)
 if not save._is_valid_save(old_disk): return "uncertain"
 var expected = JSON.parse_string(JSON.stringify(candidate))
 save.data = candidate
 var reported: bool = save.save_game()
 var actual = save._read_json(save.SAVE_PATH)
 if actual == expected: return "ok"
 save.data = previous
 if actual != old_disk or reported: return "uncertain"
 return "retry"
