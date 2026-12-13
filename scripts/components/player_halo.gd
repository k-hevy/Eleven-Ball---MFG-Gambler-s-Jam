class_name PlayerHalo
extends Node2D
# Bright ring around the player so it stays readable in a crowd.

@export var radius := 20.0                 # just outside the ball
@export var width := 0.5
@export var color := Color("000000ff")
@export_range(0.0, 0.5) var pulse := 0.15  # 0 = steady, higher = stronger breathing

var _player : Player
var _t := 0.0


func _ready() -> void:
	_player = get_parent() as Player
	process_mode = Node.PROCESS_MODE_ALWAYS    # so it can hide during the pocket-fall pause


func _process(delta: float) -> void:
	_t += delta
	visible = _player == null or not _player.is_falling()
	queue_redraw()


func _draw() -> void:
	var a := 0.5 - pulse * (0.5 + 0.5 * sin(_t * 4.0))
	# dark edge first, so the ring also reads on light backgrounds
	draw_arc(Vector2.ZERO, radius + 1.5, 0.0, TAU, 48, Color(0, 0, 0, 0.55), width + 3.0, true)
	var c := color
	c.a = a
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, c, width, true)
