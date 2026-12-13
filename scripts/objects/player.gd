class_name Player
extends RigidBody2D

enum State { IDLE, CHARGING, DASHING }

@onready var health : HealthComponent = $Health
@onready var stats : StatModifiers = $Stats


@export_group("Eyes")
@export var eyes_idle: Texture2D   # drag idle.png / angry.png in the Inspector
@export var eyes_angry: Texture2D
@export var eyes_hurt: Texture2D
@onready var eyes : Eyes = $Body/Eyes


@export_group("Movement")
@export var move_force := 1200.0
@export var charge_move_multiplier := 0.4
@export var max_walk_speed := 400.0   # walking never pushes you past this; dashes and bumpers still can

@export_group("Dash")
@export var min_power := 600.0
@export var max_power := 1800.0
@export var charge_time := 0.6        # seconds to reach full charge
@export var dash_duration := 0.25
@export var dash_cooldown := 2

@export_group("Falling")
@export var fall_sink_time := 0.55
@export var fall_pop_time := 0.35

var _unpause_timer := 0.0
var respawn_point := Vector2.ZERO
var power_multiplier := 1.0

var _state := State.IDLE
var _last_speed := 1.0
var _charge := 0.0
var _cooldown := 0.0
var _dash_timer := 0.0
var _hit_this_dash := false
var _falling := false


func _ready() -> void:
	respawn_point = global_position
	health.damaged.connect(func(): Crank.drop())
	health.died.connect(func(): RunState.end_run(false))
	Events.wave_started.connect(_on_wave_started)
	var listener := AudioListener2D.new()
	add_child(listener)
	listener.make_current()
	eyes.follow_mouse = true
	eyes.setup({&"idle": eyes_idle, &"angry": eyes_angry, &"hurt": eyes_hurt})
	for u in RunState.picked_upgrades: stats.apply(u)


func _physics_process(delta: float) -> void:
	
	_unpause_timer = maxf(0.0, _unpause_timer - delta)
	var speed_now := linear_velocity.length()

	for body in get_colliding_bodies():
		if body.is_in_group("enemy") and body.can_hurt() and not is_invulnerable():
			var strength := clampf((body.linear_velocity - linear_velocity).length() / 900.0, 0.25, 1.0)
			health.damage()
			_knockback_from(body, strength)
			Events.player_hurt.emit(global_position, strength)
			break

	var was_cooling := _cooldown > 0.0
	_cooldown = maxf(0.0, _cooldown - delta)
	if was_cooling and _cooldown <= 0.0:
		Audio.play("dash_charged", 1.0, -6.0)

	match _state:
		State.IDLE:
			_process_moving()
		State.CHARGING:
			_process_charging(delta)
		State.DASHING:
			_process_dashing(delta)

	if _state != State.IDLE:
		eyes.set_state(&"angry")
	elif health.is_invulnerable():
		eyes.set_state(&"hurt")
	else:
		eyes.set_state(&"idle")
	
	_last_speed = speed_now
	Audio.set_loop("roll", speed_now > 80.0 and not _falling, remap(clampf(speed_now, 0.0, 1200.0), 0.0, 1200.0, 0.8, 1.5), -18.0)
	
	linear_velocity = linear_velocity.limit_length(3200.0)
	if not Rect2(-20, -20, 1340, 740).has_point(global_position):
		global_position = global_position.clamp(Vector2(60, 60), Vector2(1240, 640))
		linear_velocity *= 0.3	


func is_invulnerable() -> bool:
	return _state == State.DASHING or health.is_invulnerable()


func _move_input() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_top", "move_down")


func _process_moving() -> void:
	_walk(1.0)
	if _unpause_timer <= 0.0 and Input.is_action_just_pressed("dash") and _cooldown <= 0.0:
		_enter_charging()


func _process_charging(delta: float) -> void:
	_walk(charge_move_multiplier)
	_charge = minf(_charge + delta / charge_time, 1.0)
	Audio.set_loop("charge", true, lerpf(0.8, 1.6, _charge), -8.0)
	if Input.is_action_just_released("dash"):
		_enter_dashing()


func _process_dashing(delta: float) -> void:
	_dash_timer -= delta
	if _dash_timer <= 0.0:
		_exit_dashing()


func _enter_charging() -> void:
	_state = State.CHARGING
	_charge = 0.0
	Audio.set_loop("charge", true, 0.8, -8.0)


func _enter_dashing() -> void:
	Audio.set_loop("charge", false)
	_state = State.DASHING
	_dash_timer = dash_duration
	_cooldown = 0.0 if Crank.overdrive else dash_cooldown
	_hit_this_dash = false
	var direction := (get_global_mouse_position() - global_position).normalized()
	var power := lerpf(min_power, max_power, _charge)
	power *= lerpf(1.0, 1.5, Crank.normalized())   # stronger dash at high crank
	power *= power_multiplier
	if Crank.overdrive:
		power *= 1.4
	linear_velocity = direction * power
	Audio.play("dash", lerpf(0.85, 1.3, _charge), 0.0, global_position)
	


func _exit_dashing() -> void:
	_state = State.IDLE
	if not _hit_this_dash:
		Crank.drop()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("wall"):
		var s := clampf(linear_velocity.length() / 1800.0, 0.0, 1.0)
		if s > 0.12:
			Events.wall_hit.emit(global_position, s)
	if _state == State.DASHING and body.is_in_group("enemy") and body.can_hurt():
		_hit_this_dash = true
		Crank.add(1)
		Events.enemy_hit.emit(body.global_position, clampf(_last_speed / max_power, 0.0, 1.0))


func _knockback_from(source: Node2D, strength := 0.5) -> void:
	var away := (global_position - source.global_position).normalized()
	linear_velocity = away * (350.0 + 750.0 * strength)


func fall(hole := Vector2.INF) -> void:
	if _falling or RunState.ended:
		return
	_falling = true
	Audio.set_loop("charge", false)
	Audio.set_loop("roll", false)
	Events.player_fell.emit(global_position)
	get_tree().paused = true
	await FallAnim.sink_paused(self, hole, fall_sink_time)
	health.damage()
	if RunState.ended:
		return
	_respawn()
	await FallAnim.pop_in_paused(self, fall_pop_time)
	Audio.play("thump", randf_range(0.95, 1.05), 0.0, global_position)
	Fx.smoke(hole if hole != Vector2.INF else global_position)
	_falling = false
	get_tree().paused = false


func _respawn() -> void:
	Audio.set_loop("charge", false)
	_state = State.IDLE
	linear_velocity = Vector2.ZERO
	set_deferred("global_position", respawn_point)
	Audio.play("respawn", 1.0, 0.0, respawn_point)


func _on_wave_started(_number: int) -> void:
	Audio.set_loop("charge", false)
	health.heal_full()


func charge_ratio() -> float:
	return _charge if _state == State.CHARGING else 0.0


func is_charging() -> bool:
	return _state == State.CHARGING


func is_dashing() -> bool:
	return _state == State.DASHING


func reset_after_menu() -> void:
	_state = State.IDLE
	_charge = 0.0
	_unpause_timer = 0.12
	Audio.set_loop("charge", false)


func _walk(mult: float) -> void:
	var input := _move_input()
	if input == Vector2.ZERO:
		return
	# only add speed while we're below the cap in the direction we're steering,
	# so after a dash you can still steer sideways and brake
	if linear_velocity.dot(input.normalized()) < max_walk_speed:
		apply_central_force(move_force * input * mult)


func dash_ready_ratio() -> float:        # 0 = just used, 1 = ready
	if _cooldown <= 0.0 or dash_cooldown <= 0.0:
		return 1.0
	return clampf(1.0 - _cooldown / dash_cooldown, 0.0, 1.0)


func is_falling() -> bool:
	return _falling
