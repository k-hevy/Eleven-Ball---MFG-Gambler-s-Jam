# scripts/components/eyes.gd
class_name Eyes
extends Sprite2D

@export var look_px := 12.0      # in 128px texture units, so it scales with the body
@export var follow_speed := 18.0
@export var follow_mouse := false

var target: Node2D
var textures := {}
var _state := &""

func setup(tex: Dictionary) -> void:
	textures = tex
	_state = &""
	set_state(&"idle")

func set_state(s: StringName) -> void:
	if s == _state:
		return
	_state = s
	texture = textures.get(s) if textures.get(s) != null else textures.get(&"idle")

func _process(delta: float) -> void:
	var body := get_parent() as Node2D
	var aim: Vector2
	if follow_mouse:
		aim = get_global_mouse_position()
	elif is_instance_valid(target):
		aim = target.global_position
	else:
		return
	var dir := (aim - body.global_position).normalized().rotated(-body.global_rotation)
	position = position.lerp(dir * look_px, 1.0 - exp(-follow_speed * delta))
