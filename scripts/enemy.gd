class_name Enemy
extends RigidBody2D

const LAUNCHED_SPEED := 250.0   # above this, the enemy can't steer
const CRANK_SPEED := 300.0      # min speed for a collision to add crank



@export var data: EnemyData
@onready var shape : CollisionShape2D = $CollisionShape2D
@onready var sprite : Sprite2D = $Sprite2D

var stun_timer := 0.0
var player : Node2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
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

	if is_stunned() or player == null:
		return
		
	var direction := (player.global_position - global_position).normalized()
	if linear_velocity.length() < data.max_walk_speed:
		apply_central_force(direction * data.walk_force)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		return
	if body.is_in_group("enemy") and body.get_instance_id() < get_instance_id():
		return
	if linear_velocity.length() >= CRANK_SPEED:
		Crank.add(data.crank_per_hit)


func is_launched() -> bool:
	return linear_velocity.length() > LAUNCHED_SPEED


func is_stunned() -> bool:
	return is_launched() or stun_timer > 0.0


func can_hurt() -> bool:
	return not is_stunned()


func fall() -> void:
	Crank.add(1)
	queue_free()
