extends Node

signal changed(value: float)
signal overdrive_started()
signal overdrive_ended()

const MIN_VALUE := 1.0
const MAX_VALUE := 11.0

var combo_window := 5.0 # time before the combo decreases
var overdrive_time := 7.0     # time for overdrive
var overdrive_resume := 7.0   # dial value after Overdrive ends
var value := MIN_VALUE
var overdrive := false
var permanent := false

var _timer := 0.0 # actual window between combos
var _od_left := 0.0


func _process(delta: float) -> void:
	if overdrive:
		if permanent:
			return
		_od_left -= delta
		if _od_left <= 0.0:
			overdrive = false
			_set_value(overdrive_resume)
			_timer = combo_window
			overdrive_ended.emit()
		return
	if value > MIN_VALUE:
		_timer -= delta
		if _timer <= 0.0:
			_set_value(value - 1.0)
			_timer = 1.5   # then lose one step per second


func add(amount: float) -> void:
	if overdrive:
		return
	_timer = combo_window
	_set_value(value + amount)
	if value >= MAX_VALUE:
		start_overdrive()


func start_overdrive() -> void:
	overdrive = true
	_od_left = overdrive_time
	overdrive_started.emit()
	print("Overdrive")


func drop(amount: float = 2.0) -> void:
	if not overdrive:
		_set_value(value - amount)


func lock_overdrive() -> void:
	permanent = true
	_set_value(MAX_VALUE)
	if not overdrive:
		overdrive = true
		overdrive_started.emit()
	_od_left = 1e9


func reset() -> void:
	var was := overdrive
	permanent = false
	overdrive = false
	if was:
		overdrive_ended.emit()
	_set_value(MIN_VALUE)


func normalized() -> float:
	return (value - MIN_VALUE) / (MAX_VALUE - MIN_VALUE)


func score_multiplier() -> float:
	return value


func _set_value(new_value: float) -> void:
	var old := value
	value = clampf(new_value, MIN_VALUE, MAX_VALUE)
	if value != old:
		changed.emit(value)
