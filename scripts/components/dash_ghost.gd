class_name DashGhost
extends Node

@export var target_name := ""            # leave empty to auto-find the visual
@export var interval := 0.02
@export var lifetime := 0.3
@export var start_alpha := 0.45
@export var color_low := Color(1.0, 1.0, 1.0, 1.0)
@export var color_high := Color(0.894, 0.733, 0.132, 1.0)
@export var additive := true
@export var trail_in_overdrive := true
@export var overdrive_speed := 350.0

var _player : Player
var _visual : Node2D
var _mat : CanvasItemMaterial
var _t := 0.0


func _ready() -> void:
	_player = get_parent() as Player
	_visual = _find_visual()
	if _visual == null:
		push_warning("DashGhost: no visual found, set Target Name")
		set_process(false)
		return
	if additive:
		_mat = CanvasItemMaterial.new()
		_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD


func _process(delta: float) -> void:
	var active := _player.is_dashing() or (trail_in_overdrive and Crank.overdrive and _player.linear_velocity.length() > overdrive_speed)
	if not active:
		_t = 0.0
		return
	_t -= delta
	if _t <= 0.0:
		_t = interval
		_spawn()


func _spawn() -> void:
	var ghost := _visual.duplicate(0) as Node2D
	var parent := _player.get_parent()
	parent.add_child(ghost)
	parent.move_child(ghost, _player.get_index())   # draw behind the player
	ghost.global_transform = _visual.global_transform
	ghost.z_index = _visual.z_index + _player.z_index
	var tint := color_low.lerp(color_high, Crank.normalized())
	tint.a = start_alpha
	ghost.modulate = tint
	ghost.self_modulate = Color.WHITE
	if _mat:
		ghost.material = _mat
	var tw := ghost.create_tween().set_parallel(true)
	tw.tween_property(ghost, "modulate:a", 0.0, lifetime)
	tw.tween_property(ghost, "scale", ghost.scale * 0.8, lifetime)
	tw.chain().tween_callback(ghost.queue_free)


func _find_visual() -> Node2D:
	if target_name != "":
		return _player.get_node_or_null(target_name) as Node2D
	for c in _player.get_children():
		if c is Sprite2D or c is AnimatedSprite2D or c is Polygon2D:
			return c
	return null
