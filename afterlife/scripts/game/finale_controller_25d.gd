extends CanvasLayer
## Production-oriented controller for restoring an already-persisted finale.
## No route invokes prepare yet: room 11 remains intentionally isolated.
signal closed
const Flow = preload("res://scripts/game/finale_flow.gd")
var screen
var uncertain := false

func _ready() -> void:
 layer = 100
 process_mode = Node.PROCESS_MODE_ALWAYS
 screen = preload("res://scripts/ui/ending_screen_25d.gd").new()
 screen.commit_choice = _commit_choice
 screen.commit_return = _commit_return
 add_child(screen)
 screen.return_to_title.connect(func(): closed.emit())
 var finale = SaveSys.data.get("finale",{})
 if finale.get("phase") == "epilogue": screen.restore_ending(str(finale.get("ending","")))

func _commit_choice(id: String) -> bool:
 return _commit("choose",id)

func _commit_return() -> bool:
 return _commit("dismiss","")

func _commit(action: String, id: String) -> bool:
 if uncertain:
  _show_error(true)
  return false
 var previous: Dictionary = SaveSys.data
 var candidate: Dictionary = previous.duplicate(true)
 var changed := Flow.choose(candidate,id) if action == "choose" else Flow.dismiss(candidate)
 if not changed:
  _show_error(false)
  return false
 var status: String = preload("res://scripts/game/finale_save_transaction.gd").persist(SaveSys,candidate)
 if status == "ok":
  GameState.in_run = false
  return true
 uncertain = status == "uncertain"
 _show_error(uncertain)
 return false

func _show_error(restart: bool) -> void:
 if restart: SaveSys.writes_suspended = true
 var en := "Save state uncertain. Close and restart the game to recover it." if restart else "Could not save. Check available space and try again."
 var ru := "Состояние сохранения неясно. Закройте и перезапустите игру." if restart else "Не удалось сохранить. Проверьте свободное место и повторите."
 screen.show_save_error(Settings.l(en,ru))
