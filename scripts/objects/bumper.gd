class_name Bumper

extends StaticBody2D

@export var kick := 1100.0
@export var crack_gain := 0.5
@export var points := 25
@export var sprite : Sprite2D

@export var bumper_png : Texture2D:
	set(value):
		bumper_png = value
		if is_node_ready() and sprite != null:
			sprite.texture = bumper_png


@onready var kick_area : Area2D = $Kick


var _punch_tween : Tween
var _base_scale : Vector2

func _ready() -> void:
	if bumper_png != null:
		sprite.texture = bumper_png
	_base_scale = sprite.scale
	kick_area.body_entered.connect(_on_kick_body_entered)


func _on_kick_body_entered(body: Node2D) -> void:
	if not body is RigidBody2D:
		return
	var away := (body.global_position - global_position).normalized()
	var incoming := body.linear_velocity.length() as float
	body.linear_velocity = away * maxf(kick, incoming * 1.1)
	if body.is_in_group("enemy"):
		Crank.add(crack_gain)
		var gained := RunState.add_score(points)
		Events.bumper_scored.emit(global_position, gained)
	Events.bumper_hit.emit(global_position)
	_punch()


func _punch() -> void:
	if _punch_tween and _punch_tween.is_valid():
		_punch_tween.kill()
		
	sprite.scale = _base_scale * 1.5
	_punch_tween = create_tween()
	_punch_tween.tween_property(sprite, "scale", _base_scale, 0.25)
