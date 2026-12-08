class_name Enemy
extends RigidBody2D

const LAUNCHED_SPEED := 250.0   # above this, the enemy can't steer
const CRANK_SPEED := 300.0      # min speed for a collision to add crank

@export var data: EnemyData
@onready var shape : CollisionShape2D = $CollisionShape2D
@onready var sprite : Sprite2D = $Sprite2D

var behavior : EnemyBehavior
var stun_timer := 0.0
var player : Node2D
var _last_speed := 0.0   # speed before the current collision resolved
var dangerous := false
var generation := 0

const SHAKE_MAX_SPEED := 700.0   # speed that maps to strength = 1.0
const SHAKE_MIN_SPEED := 150.0   # ignore tiny nudges below this speed


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	behavior = data.behavior.duplicate() if data.behavior else EnemyBehavior.new()
	_apply_data()


func _apply_data() -> void:
	mass = data.mass
	linear_damp = data.linear_damp
	sprite.modulate = data.color
	
	var circle := CircleShape2D.new()
	circle.radius = data.radius
	shape.shape = circle
	sprite.scale = Vector2.ONE * (data.radius * 2.0 / 128.0)


func _physics_process(delta: float) -> void:

	if is_launched():
		stun_timer = data.stun_time
	else:
		stun_timer = max(0.0, stun_timer - delta)

	sprite.modulate = data.color.lightened(0.5) if is_stunned() else data.color

	if player != null:
		behavior.tick(self, delta)
	
	_last_speed = linear_velocity.length()


func chase() -> void:
	var direction :=  (player.global_position - global_position).normalized()
	if linear_velocity.length() < data.max_walk_speed:
		apply_central_force(direction * data.walk_force)


func morph(new_data : EnemyData) -> void:
	data = new_data
	behavior = data.behavior.duplicate() if data.behavior else EnemyBehavior.new()
	_apply_data()
	

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		return
	if body.is_in_group("enemy") and body.get_instance_id() < get_instance_id():
		return
	var  impact_speed := _last_speed
	if body is Enemy:
		impact_speed = maxf(impact_speed, (body as Enemy)._last_speed)
	if linear_velocity.length() >= CRANK_SPEED:
		Crank.add(data.crank_per_hit)
	
	if body.is_in_group("enemy") and impact_speed >= SHAKE_MIN_SPEED:
		var strength := clampf((impact_speed - SHAKE_MIN_SPEED) / (SHAKE_MAX_SPEED - SHAKE_MIN_SPEED), 0.0, 1.0)
		var hit_pos := (global_position + (body as Node2D).global_position) * 0.5
		Eventbus.enemy_hit.emit(hit_pos, strength)


func is_launched() -> bool:
	return linear_velocity.length() > LAUNCHED_SPEED


func is_stunned() -> bool:
	return is_launched() or stun_timer > 0.0


func can_hurt() -> bool:
	return dangerous or not is_stunned()


func fall() -> void:
	behavior.on_fall(self)
	Crank.add(1)
	Score.add(data.points)
	Eventbus.enemy_fell.emit(global_position)
	queue_free()
