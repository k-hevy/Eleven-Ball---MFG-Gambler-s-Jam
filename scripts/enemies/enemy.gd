class_name Enemy
extends RigidBody2D

const LAUNCHED_SPEED := 250.0   # above this, the enemy can't steer
const CRANK_SPEED := 300.0      # min speed for a collision to add crank
const FLASH_SHADER := preload("res://shaders/flash.gdshader")
const FLASH_TIME := 0.18

@export var data: EnemyData
@export var sink_time := 0.35


@onready var shape : CollisionShape2D = $CollisionShape2D
@onready var sprite : Sprite2D = $Body
@onready var eyes : Eyes = $Body/Eyes

var _flash_mat : ShaderMaterial
var _flash := 0.0
var _last_hit_ms := 0
var _falling := false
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
	eyes.target = player
	behavior = data.behavior.duplicate() if data.behavior else EnemyBehavior.new()
	_apply_data()
	_flash_mat = ShaderMaterial.new()      # one per enemy, so only the hit one flashes
	_flash_mat.shader = FLASH_SHADER
	sprite.material = _flash_mat
		  # the dizzy stars from section 3



func setup(d: EnemyData) -> void:
	data = d
	$Body.texture = d.body_texture
	$Body/Eyes.setup(d.eye_set())   # $ path, because the spawner calls this before add_child


func _apply_data() -> void:
	mass = data.mass
	linear_damp = data.linear_damp
	
	var circle := CircleShape2D.new()
	circle.radius = data.radius
	shape.shape = circle
	sprite.scale = Vector2.ONE * (data.radius * 2.0 / 117.0)


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - delta / FLASH_TIME)
		_flash_mat.set_shader_parameter("flash", _flash)


func _physics_process(delta: float) -> void:

	if is_stunned():
		eyes.set_state(&"hurt")
	elif player and global_position.distance_to(player.global_position) < 450.0:
		eyes.set_state(&"angry")
	else:
		eyes.set_state(&"idle")
	
	if is_launched():
		stun_timer = data.stun_time
	else:
		stun_timer = max(0.0, stun_timer - delta)

	sprite.self_modulate = data.color.lightened(0.5) if is_stunned() else data.color

	if player != null:
		behavior.tick(self, delta)
	
	_last_speed = linear_velocity.length()
	
	linear_velocity = linear_velocity.limit_length(2200.0)
	if not Rect2(-20, -20, 1340, 740).has_point(global_position):
		global_position = global_position.clamp(Vector2(60, 60), Vector2(1240, 640))
		linear_velocity *= 0.3


func chase() -> void:
	var direction :=  (player.global_position - global_position).normalized()
	if linear_velocity.length() < data.max_walk_speed:
		apply_central_force(direction * data.walk_force)


func morph(new_data : EnemyData) -> void:
	data = new_data
	behavior = data.behavior.duplicate() if data.behavior else EnemyBehavior.new()
	_apply_data()
	

func _on_body_entered(body: Node) -> void:
	
	if body.is_in_group("wall"):
		var s := clampf(linear_velocity.length() / 1800.0, 0.0, 1.0)
		if s > 0.12:
			Events.wall_hit.emit(global_position, s)
		return

	if body.is_in_group("player"):
		if body is Player and (body as Player).is_dashing():
			flash()
		return
	if body.is_in_group("enemy") and body.get_instance_id() < get_instance_id():
		Audio.play("clack", randf_range(0.9, 1.2), -4.0, global_position)
		return
	var  impact_speed := _last_speed
	if body is Enemy:
		impact_speed = maxf(impact_speed, (body as Enemy)._last_speed)
	if linear_velocity.length() >= CRANK_SPEED:
		Crank.add(data.crank_per_hit)
	
	behavior.on_hit(self, body, impact_speed)
	
	if body.is_in_group("enemy") and impact_speed >= SHAKE_MIN_SPEED and Time.get_ticks_msec() - _last_hit_ms > 150:
		_last_hit_ms = Time.get_ticks_msec()
		flash()
		(body as Enemy).flash()
		var strength := clampf((impact_speed - SHAKE_MIN_SPEED) / (SHAKE_MAX_SPEED - SHAKE_MIN_SPEED), 0.0, 1.0)
		var hit_pos := (global_position + (body as Node2D).global_position) * 0.5
		Events.enemy_hit.emit(hit_pos, strength)


func is_launched() -> bool:
	return linear_velocity.length() > LAUNCHED_SPEED


func is_stunned() -> bool:
	return is_launched() or stun_timer > 0.0


func can_hurt() -> bool:
	return dangerous or not is_stunned()


func fall(hole := Vector2.INF) -> void:
	if _falling:
		return
	_falling = true
	eyes.set_state(&"dead")
	behavior.on_fall(self)
	Crank.add(1)
	RunState.add_score(data.points)
	Events.enemy_fell.emit(global_position)
	FallAnim.sink_and_free(self, hole, sink_time)


func flash() -> void:
	_flash = 1.0
	_flash_mat.set_shader_parameter("flash", 1.0)
