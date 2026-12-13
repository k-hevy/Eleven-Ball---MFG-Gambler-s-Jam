class_name DashIndicator
extends Node2D
# Ring around the player: fills while the dash recharges, pops when it's ready.

@export var radius := 26.0
@export var width := 3.0
@export var fill_color := Color(1, 1, 1, 0.6)
@export var track_color := Color(1, 1, 1, 0.12)
@export var ready_color := Color("ffe066")
@export var pop_time := 0.25

var _player : Player
var _was_ready := true
var _pop := 0.0


func _ready() -> void:
	_player = get_parent() as Player
	top_level = true                          # don't squash or rotate with the player
	z_index = 4
	process_mode = Node.PROCESS_MODE_ALWAYS   # so it can hide during the pocket-fall pause


func _process(delta: float) -> void:
	visible = not _player.is_falling()
	global_position = _player.global_position
	var is_ready := _player.dash_ready_ratio() >= 1.0
	if is_ready and not _was_ready:
		_pop = 1.0
	_was_ready = is_ready
	_pop = maxf(0.0, _pop - delta / pop_time)
	queue_redraw()


func _draw() -> void:
	var ratio := _player.dash_ready_ratio()
	if ratio < 1.0:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, track_color, width, true)
		draw_arc(Vector2.ZERO, radius, -PI * 0.5, -PI * 0.5 + TAU * ratio, 48, fill_color, width, true)
	elif _pop > 0.0:
		var c := ready_color
		c.a = _pop
		draw_arc(Vector2.ZERO, radius + (1.0 - _pop) * 10.0, 0.0, TAU, 48, c, width + _pop * 2.0, true)
