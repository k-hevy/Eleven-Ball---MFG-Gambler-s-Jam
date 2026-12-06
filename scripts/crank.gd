extends Node

signal changed(value: float)
signal hit_eleven

const MIN_VALUE := 1.0
const MAX_VALUE := 11.0

var value := MIN_VALUE

func add(amount: float) -> void:
	_set_value(value + amount)


func drop(amount: float = 2.0) -> void:
	_set_value(value - amount)


func reset() -> void:
	_set_value(MIN_VALUE)


func normalized() -> float:
	return (value - MIN_VALUE) / (MAX_VALUE - MIN_VALUE)


func _set_value(new_value: float) -> void:
	var old := value
	value = clamp(new_value, MIN_VALUE, MAX_VALUE)
	print("Crank: ", value)
	if value != old:
		changed.emit(value)
		if value >= MAX_VALUE:
			hit_eleven.emit()
