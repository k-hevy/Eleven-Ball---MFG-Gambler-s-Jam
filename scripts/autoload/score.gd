extends Node

signal changed(total : int)
var total := 0

func _ready() -> void:
	changed.emit(total)


func add(base : int) -> void:
	total += int(base * Crank.score_multiplier())
	changed.emit(total)

func reset() -> void:
	total = 0
	changed.emit(total)
