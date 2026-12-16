extends Node2D
var dead := false
var dispersed := false
var hp := 100.0
var last_dispersal := 0.0
func _ready(): add_to_group("echoes")
func take_damage(amount: float, _source, _info := {}): hp -= amount
func disperse(duration: float):
	dispersed = true
	last_dispersal = duration
