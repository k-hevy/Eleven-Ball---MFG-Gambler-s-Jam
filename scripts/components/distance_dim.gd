class_name DistanceDim
extends Node
# Dims an enemy the further it is from the player, so the crowd around you stands out
# and enemies out in the corners fade into the background.
# Stunned, flying and lunging enemies are always full brightness, so a threat is never hidden.

@export var near_distance := 180.0          # full brightness inside this
@export var far_distance := 450.0           # darkest at this distance and beyond
@export_range(0.2, 1.0) var min_brightness := 0.6
@export var smoothing := 8.0                # higher = snappier fades

var _enemy : Enemy
var _b := 1.0


func _ready() -> void:
	_enemy = get_parent() as Enemy
	if _enemy == null:
		set_process(false)


func _process(delta: float) -> void:
	var target := 1.0
	var player := _enemy.player
	if player != null and not _enemy.dangerous and not _enemy.is_stunned():
		var d := _enemy.global_position.distance_to(player.global_position)
		target = lerpf(1.0, min_brightness, clampf(inverse_lerp(near_distance, far_distance, d), 0.0, 1.0))
	_b = lerpf(_b, target, 1.0 - exp(-smoothing * delta))
	_enemy.modulate = Color(_b, _b, _b, 1.0)
	
