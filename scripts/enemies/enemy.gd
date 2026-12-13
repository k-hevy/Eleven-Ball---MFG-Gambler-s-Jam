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

const AVOID_RADIUS := 120.0

var _aggro := false
var _wander_dir := Vector2.ZERO
var _wander_t := 0.0

var drop_in := false          # the spawner sets this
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
var _weave_phase := randf() * TAU
var _weave_t := 0.0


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
	if drop_in:
		_spawn_drop()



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
	elif player and global_position.distance_to(player.global_position) < (data.detection_range if data.detection_range > 0.0 else 450.0):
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
	var to_player := player.global_position - global_position
	var dist := to_player.length()

	if data.detection_range > 0.0:
		if dist < data.detection_range:
			_aggro = true
		elif dist > data.detection_range * 1.3:   # loses interest further out
			_aggro = false
		if not _aggro:
			_wander()
			return

	var dir := to_player / maxf(dist, 0.001)
	if data.weave_angle > 0.0:
		_weave_t += get_physics_process_delta_time()
		var fade := clampf(dist / 300.0, 0.0, 1.0)
		dir = dir.rotated(deg_to_rad(data.weave_angle) * sin(_weave_t * data.weave_speed + _weave_phase) * fade)
	dir = (dir + _bumper_push(dir)).normalized()

	if linear_velocity.length() < data.max_walk_speed:
		apply_central_force(dir * data.walk_force)


func _wander() -> void:
	_wander_t -= get_physics_process_delta_time()
	if _wander_t <= 0.0:
		_wander_t = randf_range(1.0, 2.5)
		_wander_dir = Vector2.from_angle(randf() * TAU) if randf() > 0.3 else Vector2.ZERO
	if linear_velocity.length() < data.max_walk_speed * 0.4:
		apply_central_force((_wander_dir + _bumper_push(_wander_dir)) * data.walk_force * 0.5)


func _bumper_push(dir: Vector2) -> Vector2:
	if data.bumper_avoid <= 0.0:
		return Vector2.ZERO
	var push := Vector2.ZERO
	for b in get_tree().get_nodes_in_group("bumpers"):
		var away := global_position - (b as Node2D).global_position
		var d := away.length()
		if d < AVOID_RADIUS and d > 0.01:
			var side := away.orthogonal()
			if side.dot(dir) < 0.0:
				side = -side                       # slide around it, don't just stall
			push += (away / d + side.normalized() * 0.7) * (1.0 - d / AVOID_RADIUS)
	return push * data.bumper_avoid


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
			_aggro = true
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


func _spawn_drop() -> void:
	var sq := get_node_or_null("SquashStretch") as SquashStretch
	sprite.position.y = -300.0
	sprite.modulate.a = 0.0
	var t := create_tween()
	t.set_parallel()
	t.tween_property(sprite, "modulate:a", 1.0, 0.1)
	t.tween_property(sprite, "position:y", 0.0, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	if sq: t.tween_property(sq, "spawn_stretch", 0.5, 0.3)      # stretches while falling
	t.chain().tween_callback(_on_landed.bind(sq))


func _on_landed(sq: SquashStretch) -> void:
	Audio.play("thump", randf_range(1.1, 1.4), -14.0, global_position)
	Fx.burst(global_position, Color(1, 1, 1, 0.5), 0.6)
	if sq:
		sq.spawn_stretch = -0.4                                  # flat squash on impact
		create_tween().tween_property(sq, "spawn_stretch", 0.0, 0.35)\
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
