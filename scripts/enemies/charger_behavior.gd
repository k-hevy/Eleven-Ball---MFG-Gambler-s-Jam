class_name ChargerBehavior
extends EnemyBehavior

enum State { CHASE, WINDUP, LUNGE }

@export var trigger_range := 350.0
@export var windup_time := 0.9      # total telegraph
@export var lock_time := 0.25       # aim freezes this long before the lunge
@export var lunge_speed := 800.0
@export var cooldown := 1.5
@export var line_length := 450.0
const HEAD_LEN := 24.0
const HEAD_HALF_W := 16.0
var _head: Polygon2D

var _state := State.CHASE
var _t := 0.0
var _cd := 1.0                      # short grace period after spawning
var _dir := Vector2.ZERO
var _line: Line2D

func tick(e : Enemy, delta : float) -> void:

	_cd = maxf(0.0, _cd - delta)
	match _state:
		State.CHASE:
			_tick_chase(e)
		State.WINDUP:
			_tick_windup(e, delta)
		State.LUNGE:
			_tick_lunge(e)


func _tick_chase(e : Enemy) -> void:
	if e.is_stunned():
		return
	e.chase()
	var dist := e.global_position.distance_to(e.player.global_position)
	if _cd <= 0.0 and dist <= trigger_range:
		_state = State.WINDUP
		_t = windup_time
		_ensure_line(e)
		Audio.play("windup", 1.0, 0.0, e.global_position)


func _tick_windup(e : Enemy, delta : float) -> void:
	e.eyes.set_state(&"alert")
	if e.is_stunned():
		_cancel(e)
		return
	_t -= delta
	var locked := _t <= lock_time
	if not locked:
		_dir = (e.player.global_position - e.global_position).normalized()
	e.linear_velocity = e.linear_velocity.lerp(Vector2.ZERO, 10.0 * delta)   # brake
	
	# telegraph: pulsing red body, line turns white when the aim is locked
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
	e.sprite.modulate = e.data.color.lerp(Color.RED, pulse)
	var tip := e.global_position + _dir * line_length
	var base := tip - _dir * HEAD_LEN
	_line.set_point_position(0, e.global_position)
	_line.set_point_position(1, base)
	_head.position = base
	_head.rotation = _dir.angle()
	var col := Color(1, 1, 1, 0.9) if locked else Color(1, 0.2, 0.2, 0.5)
	_line.default_color = col
	_head.color = col

	if _t <= 0.0:
		e.linear_velocity = _dir * lunge_speed
		e.dangerous = true
		_state = State.LUNGE
		_hide_line()


func _tick_lunge(e : Enemy) -> void:
	
	e.sprite.modulate = Color.WHITE
	if e.linear_velocity.length() < Enemy.LAUNCHED_SPEED:
		e.dangerous = false
		_state = State.CHASE
		_cd = cooldown
		Audio.play("lunge", 1.0, 0.0, e.global_position)



func _cancel(e : Enemy) -> void:
	_hide_line()
	e.dangerous = false
	_state = State.CHASE
	_cd = cooldown
	
	
func _ensure_line(e : Enemy) -> void:
	if _line != null and is_instance_valid(_line):
		_line.show()
		return
	_line = Line2D.new()
	_line.top_level = true
	_line.width = 8.0
	_line.z_index = -5
	_line.add_point(Vector2.ZERO)
	_line.add_point(Vector2.ZERO)
	_head = Polygon2D.new()
	_head.polygon = PackedVector2Array([
		Vector2(HEAD_LEN, 0), Vector2(0, -HEAD_HALF_W), Vector2(0, HEAD_HALF_W)])
	_line.add_child(_head)
	e.add_child(_line)


func _hide_line() -> void:
	if _line != null and is_instance_valid(_line):
		_line.hide()


func on_fall(_e: Enemy) -> void:
	_hide_line()
