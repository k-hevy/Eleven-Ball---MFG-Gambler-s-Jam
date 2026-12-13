class_name EnemySmoke
extends CPUParticles2D
# Faint smoke behind an enemy while it moves fast. Much lighter than the player's WalkSmoke.

const SMOKE := preload("res://art/ui/smoke.png")

@export var min_speed := 100.0     # walking is about 120, so chasing leaves no trail
@export var max_alpha := 0.5

var _enemy : Enemy


func _ready() -> void:
	_enemy = get_parent() as Enemy
	texture = SMOKE
	show_behind_parent = true
	emitting = false
	amount = 8
	lifetime = 0.4
	direction = Vector2.UP
	spread = 200.0
	gravity = Vector2(0.0, -130.0)
	initial_velocity_min = 3.0
	initial_velocity_max = 10.0
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, max_alpha), Color(1, 1, 1, 0)])
	color_ramp = ramp


func _process(_delta: float) -> void:
	if _enemy == null:
		return
	emitting = _enemy.is_physics_processing() and _enemy.linear_velocity.length() > min_speed
	var k := _enemy.data.radius / 16.0      # bigger enemies, bigger puffs
	scale_amount_min = 0.35 * k
	scale_amount_max = 0.7 * k
