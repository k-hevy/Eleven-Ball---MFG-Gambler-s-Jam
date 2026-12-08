extends Node

var _stopping := false


func _ready() -> void:
	Eventbus.enemy_hit.connect(func(_p, strength): hit_stop(0.04 + 0.06 * strength))
	Eventbus.player_hurt.connect(func(_p, s): hit_stop(0.08 + 0.14 * s))
	Eventbus.explosion.connect(func(_p, _r): hit_stop(0.1))


func  hit_stop(duration : float) -> void:
	if _stopping: 
		return
	_stopping = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout  # ignores time scale
	Engine.time_scale = 1.0 # goes back to normal
	_stopping = false
