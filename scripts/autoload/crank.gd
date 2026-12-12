extends Node

signal changed(value: float)
signal overdrive_started()
signal overdrive_ended()

const MIN_VALUE := 1.0
const MAX_VALUE := 11.0
const CONFIG_PATH := "res://resources/config/crank_config.tres"

var config : CrankConfig
var value := MIN_VALUE
var overdrive := false
var permanent := false   # wave 11: overdrive never ends

# filled by upgrades, cleared on reset
var bonus_combo_window := 0.0
var bonus_overdrive_time := 0.0
var gain_multiplier := 1.0

var _timer := 0.0
var _od_left := 0.0


func _ready() -> void:
	config = load(CONFIG_PATH) if ResourceLoader.exists(CONFIG_PATH) else CrankConfig.new()


func _process(delta: float) -> void:
	if overdrive:
		if permanent:
			return
		_od_left -= delta
		if _od_left <= 0.0:
			overdrive = false
			_set_value(config.overdrive_resume)
			_timer = _window()
			overdrive_ended.emit()
		return
	if value > MIN_VALUE:
		_timer -= delta
		if _timer <= 0.0:
			_set_value(value - 1.0)
			_timer = config.decay_interval


func add(amount: float) -> void:
	if overdrive:
		return
	_timer = _window()
	_set_value(value + amount * gain_multiplier)
	if value >= MAX_VALUE:
		start_overdrive()


func start_overdrive() -> void:
	overdrive = true
	_od_left = config.overdrive_time + bonus_overdrive_time
	overdrive_started.emit()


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
	bonus_combo_window = 0.0
	bonus_overdrive_time = 0.0
	gain_multiplier = 1.0
	if was:
		overdrive_ended.emit()
	_set_value(MIN_VALUE)


func normalized() -> float:
	return (value - MIN_VALUE) / (MAX_VALUE - MIN_VALUE)


func score_multiplier() -> float:
	return value


func _window() -> float:
	return config.combo_window + bonus_combo_window


func _set_value(new_value: float) -> void:
	var old := value
	var clamped := clampf(new_value, MIN_VALUE, MAX_VALUE)
	value = clamped
	if value != old:
		changed.emit(value)


func overdrive_ratio() -> float:
	if not overdrive:
		return 0.0
	if permanent:
		return 1.0
	return clampf(_od_left / (config.overdrive_time + bonus_overdrive_time), 0.0, 1.0)
