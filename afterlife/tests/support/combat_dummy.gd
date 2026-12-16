extends Node2D
var dead := false
var received := 0.0
func take_damage(amount: float, _source, _info := {}) -> void:
 received += amount
func disperse(_time: float) -> void: pass
