class_name ChargeZoom
extends Node

@export var zoom_in := 0.20          # extra zoom at full charge (0.15 = +15%)
@export var follow_speed := 8.0
@export var release_kick := 0.08     # brief pull-out when the dash is released

var _player : Player
var _cam : Camera2D
var _base := Vector2.ONE
var _mult := 1.0
var _was_charging := false


func _ready() -> void:
	_player = get_parent() as Player


func _process(delta: float) -> void:
	if _cam == null or not is_instance_valid(_cam):
		_cam = get_viewport().get_camera_2d()
		if _cam == null:
			return
		_base = _cam.zoom
	var charging := _player.is_charging()
	if _was_charging and not charging and _player.is_dashing():
		_mult = 1.0 - release_kick
	_was_charging = charging
	var target := 1.0 + zoom_in * _player.charge_ratio()
	_mult = lerpf(_mult, target, 1.0 - exp(-follow_speed * delta))
	_cam.zoom = _base * _mult


func _exit_tree() -> void:
	if _cam and is_instance_valid(_cam):
		_cam.zoom = _base
