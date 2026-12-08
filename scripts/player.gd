class_name Player
extends RigidBody2D

signal health_changed(hearts : int)
signal died

# state
enum State { IDLE, CHARGING, DASHING } 
var _state = State.IDLE
var _last_speed := 1.0


# variables
@export_group("Movement")
@export var _move_force := 1200.0 # move speed
@export var _charge_move_multiplier := 0.4 # movement while charging
@export var max_hearts := 10
@export var respawn_invuln := 1.5

@export_group("Dash")
@export var _min_power := 600.0
@export var _max_power := 1800.0
@export var _charge_time := 0.6 # seconds to reach full charge
@export var _dash_duration := 0.25  # dash length lasts
@export var _dash_cooldown := 1.2  # Actual cooldown for dash


# Runtime Values
var hearts := 10
var invul_timer := 0.0
var respawn_point = Vector2.ZERO
var _charge := 0.0  # 0.0 to 1.0
var _cooldown := 0.0 # actual cooldown variable for dashing
var _dash_timer := 0.0 # counts down while dashing
var _hit_this_dash := false # did this dash hit an enemy?
var _power_mulitplier := 1.0

func _ready() -> void:
	Eventbus.wave_started.connect(wave_start)
	hearts = max_hearts
	respawn_point = global_position
	


func _physics_process(delta: float) -> void:
	var speed_now := linear_velocity.length()
	invul_timer = max(0.0, invul_timer - delta)
	
	for body in get_colliding_bodies():
		if body.is_in_group("enemy") and body.can_hurt() and not is_invulnerable(): 
			var strength := clampf((body.linear_velocity - linear_velocity).length() / 900.0, 0.25, 1.0) 
			_lose_heart()
			_knockback_from(body, strength)
			Eventbus.player_hurt.emit(global_position, strength)
			break
	
	_cooldown = max(0.0, _cooldown - delta) # cooldown for dash
	match _state:
		State.IDLE:
			_process_moving(delta)
		State.CHARGING:
			_process_charging(delta)
		State.DASHING:
			_process_dashing(delta)
			
	_last_speed = speed_now


func _process_moving(_delta: float)-> void:
	var input := Input.get_vector("move_left","move_right","move_top", "move_down") # reg speed
	apply_central_force(_move_force * input  * 1.00)
	if Input.is_action_just_pressed("dash") and _cooldown <= 0.0:
		_enter_charging()


func _process_charging(delta: float) -> void:
	var input := Input.get_vector("move_left","move_right","move_top", "move_down") # reg speed
	apply_central_force(_move_force * input  * _charge_move_multiplier)
	_charge = min(_charge + delta / _charge_time, 1.0)
	if Input.is_action_just_released("dash"):
		_enter_dashing()


func _process_dashing(delta: float) -> void:
	_dash_timer -= delta
	if _dash_timer <= 0.0:
		_exit_dashing()


# State transitions
func _enter_charging() -> void:
	_state = State.CHARGING
	_charge = 0.0


func _enter_dashing() -> void:
	_state = State.DASHING
	_dash_timer = _dash_duration
	_cooldown = 0.0 if Crank.overdrive else _dash_cooldown
	_hit_this_dash = false
	var direction := (get_global_mouse_position() - global_position).normalized()
	var power := lerpf(_min_power, _max_power, _charge)
	power *= lerpf(1.0, 1.5, Crank.normalized())  # stronger dash at high crank
	power *= _power_mulitplier
	if Crank.overdrive: power *= 1.4
	linear_velocity = direction * power


func _exit_dashing() -> void:
	_state = State.IDLE
	if not _hit_this_dash:
		Crank.drop()


func _on_body_entered(body: Node) -> void:
	if _state == State.DASHING and body.is_in_group("enemy") and body.can_hurt():
		_hit_this_dash = true
		Crank.add(1)
		Eventbus.enemy_hit.emit(body.global_position, clampf(_last_speed / _max_power, 0.0, 1.0))



func is_invulnerable() -> bool:
	return _state == State.DASHING or  invul_timer > 0.0


func _knockback_from(source: Node2D, strength : float = 0.5) -> void:
	var away := (global_position - source.global_position).normalized()
	linear_velocity = away * (350.0 + 750.0 * strength)


func fall() -> void:
	Eventbus.player_fell.emit(global_position)
	_lose_heart() 
	respawn()


func _lose_heart() -> void:
	print(hearts)
	hearts -= 1
	Crank.drop()
	health_changed.emit(hearts)
	invul_timer = respawn_invuln
	if hearts <= 0:
		died.emit()
		Run._end_run(false)


func respawn() -> void:
	_state = State.IDLE
	linear_velocity = Vector2.ZERO
	set_deferred("global_position", respawn_point)
	health_changed.emit(hearts)


func wave_start() -> void:
	_state = State.IDLE
	linear_velocity = Vector2.ZERO
	set_deferred("global_position", respawn_point)
	hearts = max_hearts
	health_changed.emit(hearts)


# UPGRADES
func apply_upgrade(u: UpgradeData) -> void:
	match u.stat:
		UpgradeData.Stat.MAX_HEARTS:
			max_hearts += int(u.amount)
			hearts += int(u.amount)
			health_changed.emit(hearts)
		UpgradeData.Stat.MOVE_FORCE:
			_move_force *= u.amount
		UpgradeData.Stat.DASH_COOLDOWN:
			_dash_cooldown *= 1.0 - u.amount
		UpgradeData.Stat.KNOCKBACK:
			_power_mulitplier *= 1.0 + u.amount
