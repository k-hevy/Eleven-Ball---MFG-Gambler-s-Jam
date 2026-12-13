class_name SquashStretch
extends Node
# Procedural body animation on the parent's visual:
#  - stretch along velocity + a pop on impact
#  - idle breathing (slow sine pulse)
#  - walking sway + bounce when moving slowly
# Add as a child of any RigidBody2D that has a Sprite2D / Polygon2D / AnimatedSprite2D.

@export var target_name := ""          # leave empty to auto-find the visual

@export_group("Stretch")
@export var max_stretch := 0.45
@export var reference_speed := 1500.0
@export var min_speed := 60.0
@export var smoothing := 14.0
@export var punch_strength := 0.35
@export var punch_decay := 10.0

@export_group("Breathing")
@export var breath_amount := 0.04      # 0.04 = +/-4% size
@export var breath_speed := 2.4        # radians per second

@export_group("Walking")
@export var walk_sway_deg := 7.0       # side to side rock
@export var walk_bounce := 0.05        # size pulse per step
@export var walk_freq := 8.0           # base step rate (radians per second)
@export var walk_speed_gain := 0.012   # faster steps when moving faster
@export var walk_min_speed := 30.0
@export var walk_full_speed := 220.0   # full walk animation at this speed
@export var walk_fade_speed := 650.0   # above this, stretch takes over

var spawn_stretch := 0.0   # >0 = tall and thin, <0 = squashed flat
var _body : RigidBody2D
var _target : Node2D
var _effect := Transform2D.IDENTITY   # what this component applied last frame
var _amount := 0.0
var _punch := 0.0
var _dir := Vector2.RIGHT
var _time := 0.0
var _phase := 0.0
var _walk := 0.0
var _walk_phase := 0.0
var scale_mult := 1.0


func _ready() -> void:
	_body = get_parent() as RigidBody2D
	if _body == null:
		set_process(false)
		return
	_target = _find_target()
	if _target == null:
		push_warning("SquashStretch: no visual found on " + str(_body.name) + ", set Target Name")
		set_process(false)
		return
	_phase = randf() * TAU            # so enemies don't all breathe in sync
	_walk_phase = randf() * TAU
	_body.body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	var v := _body.linear_velocity
	var speed := v.length()

	# stretch along velocity
	var want := 0.0
	if speed > min_speed:
		want = clampf(speed / reference_speed, 0.0, 1.0) * max_stretch
		_dir = v.rotated(-_body.global_rotation) / speed
	_amount = lerpf(_amount, want, 1.0 - exp(-smoothing * delta))
	_punch = lerpf(_punch, 0.0, 1.0 - exp(-punch_decay * delta))

	# walking: full between walk_min/full speed, fades out as speed climbs
	var walk := 0.0
	if speed > walk_min_speed:
		walk = clampf(inverse_lerp(walk_min_speed, walk_full_speed, speed), 0.0, 1.0)
		walk *= 1.0 - clampf(inverse_lerp(walk_full_speed, walk_fade_speed, speed), 0.0, 1.0)
	_walk = lerpf(_walk, walk, 1.0 - exp(-smoothing * delta))
	_walk_phase += delta * (walk_freq + speed * walk_speed_gain)
	var step := sin(_walk_phase)
	var sway := deg_to_rad(walk_sway_deg) * step * _walk

	# breathing fades out while walking, the step bounce fades in
	var pulse := 1.0 + breath_amount * sin(_time * breath_speed + _phase) * (1.0 - _walk) \
			+ walk_bounce * absf(step) * _walk
	var pop := (1.0 + _punch) * pulse * scale_mult

	var stretch := 1.0 + _amount
	var squash := 1.0 / stretch
	var u := _dir
	var w := Vector2(-u.y, u.x)
	var stretch_t := Transform2D(
		(stretch * u.x * u + squash * w.x * w) * pop,
		(stretch * u.y * u + squash * w.y * w) * pop,
		Vector2.ZERO)
	var spawn_t := Transform2D(Vector2(1.0 / (1.0 + spawn_stretch), 0.0), Vector2(0.0, 1.0 + spawn_stretch), Vector2.ZERO)
	var new_effect := Transform2D(sway, Vector2.ZERO) * stretch_t * spawn_t

	# strip last frame's effect to recover the current base size, then re-apply
	var t := _target.transform
	var cur := Transform2D(t.x, t.y, Vector2.ZERO)
	var base := _effect.affine_inverse() * cur
	var result := new_effect * base
	_target.transform = Transform2D(result.x, result.y, t.origin)
	_effect = new_effect


func punch(strength := 1.0) -> void:
	_punch = punch_strength * strength


func _on_body_entered(_other: Node) -> void:
	punch(clampf(_body.linear_velocity.length() / reference_speed, 0.3, 1.0))


func _find_target() -> Node2D:
	if target_name != "":
		return _body.get_node_or_null(target_name) as Node2D
	for c in _body.get_children():
		if c is Sprite2D or c is AnimatedSprite2D or c is Polygon2D:
			return c
	return null
