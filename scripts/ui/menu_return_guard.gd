extends Node
## Prevent the attack/dodge/interact input that closed a gameplay view from
## activating a freshly focused main-menu button on the same transition.
## The guard ends after a short quiet period and all relevant controls release.
var host: Node
var quiet := .30
const HELD := ["attack", "heavy_attack", "dodge", "parry", "interact", "ui_accept"]

func _ready() -> void:
 process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
 if not is_instance_valid(host) or host.mode != "menu":
  queue_free()
  return
 if event is InputEventMouseMotion: return
 if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton or event is InputEventJoypadMotion:
  if event.is_pressed() and not event.is_echo(): quiet = .30
  get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
 if not is_instance_valid(host) or host.mode != "menu":
  queue_free()
  return
 quiet = maxf(quiet-maxf(delta,0.0),0.0)
 if quiet > 0.0: return
 for action in HELD:
  if InputMap.has_action(action) and Input.is_action_pressed(action): return
 queue_free()
