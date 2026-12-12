class_name HealthComponent
extends Node2D

signal changed(hearts: int, max_hearts: int)
signal damaged
signal died

@export var max_hearts := 5
@export var invuln_time := 1.5

var hearts := 0
var _invuln := 0.0


func _ready() -> void:
	hearts = max_hearts


func _physics_process(delta: float) -> void:
	_invuln = maxf(0.0, _invuln - delta)


func is_invulnerable() -> bool:
	return _invuln > 0.0


func damage(amount := 1) -> void:
	hearts = maxi(hearts - amount, 0)
	_invuln = invuln_time
	changed.emit(hearts, max_hearts)
	damaged.emit()
	if hearts <= 0:
		died.emit()


func heal_full() -> void:
	hearts = max_hearts
	changed.emit(hearts, max_hearts)


func add_max(amount: int) -> void:
	max_hearts += amount
	hearts += amount
	changed.emit(hearts, max_hearts)
