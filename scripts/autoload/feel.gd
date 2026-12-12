extends Node

var _stopping := false
var _last_end := 0


func _ready() -> void:
	Events.enemy_hit.connect(func(_p, s): hit_stop((0.04 + 0.06 * s) * _scale()))
	Events.player_hurt.connect(func(_p, s): hit_stop((0.08 + 0.3 * s) * _scale()))
	Events.explosion.connect(func(_p, _r): hit_stop(0.1 * _scale()))

func _scale() -> float:
	return lerpf(1.0, 0.25, inverse_lerp(1.0, 11.0, float(RunState.wave)))

func hit_stop(duration: float) -> void:
	if _stopping or Time.get_ticks_msec() - _last_end < 120:
		return   # no back-to-back freezes
	_stopping = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
	_stopping = false
	_last_end = Time.get_ticks_msec()
