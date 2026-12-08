class_name Bumper

extends StaticBody2D

@export var kick := 1100.0
@export var crack_gain := 0.5
@export var points := 25

@onready var kick_area : Area2D = $Kick
@onready var sprite : Sprite2D = $Sprite2D

var _punch_tween : Tween
var _base_scale : Vector2

func _ready() -> void:
	_base_scale = sprite.scale
	kick_area.body_entered.connect(_on_kick_body_entered)


func _on_kick_body_entered(body: Node2D) -> void:
	print("LOL")
	if not body is RigidBody2D:
		return
	var away := (body.global_position - global_position).normalized()
	body.apply_central_impulse(away * kick * body.mass)
	
	if body.is_in_group("enemy"):
		Crank.add(crack_gain)
		Score.add(points)
	Eventbus.bumper_hit.emit(global_position)
	_punch()
	

func _punch() -> void:
	if _punch_tween and _punch_tween.is_valid():
		_punch_tween.kill()
		
	sprite.scale = _base_scale * 1.5
	_punch_tween = create_tween()
	_punch_tween.tween_property(sprite, "scale", _base_scale, 0.25)
