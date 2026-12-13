class_name SplitterBehavior
extends EnemyBehavior

enum State { CHASE, SWELL }

@export var miniSplitter: EnemyData
@export var split_speed := 450.0
@export var swell_time := 0.12
@export var pieces := 2
@export var spread := 0.5          # radians, angle between the pieces
@export var inherit := 0.9         # how much of the parent's velocity the minis keep
@export var crank_gain := 1.0
@export var points := 75

var _state := State.CHASE
var _t := 0.0


func tick(e : Enemy, delta : float) -> void:
	match _state:
		State.CHASE: _tick_chase(e)
		State.SWELL: _tick_swell(e, delta)


func _tick_chase(e : Enemy) -> void:
	if e.linear_velocity.length() >= split_speed:
		_state = State.SWELL
		_t = swell_time
		var sq := e.get_node_or_null("SquashStretch") as SquashStretch
		if sq: sq.scale_mult = 1.0 + 0.4 * (1.0 - _t / swell_time)
	elif not e.is_stunned():
		e.chase()


func _tick_swell(e : Enemy, delta : float) -> void:
	_t -= delta
	e.sprite.self_modulate = Color.WHITE
	var sq := e.get_node_or_null("SquashStretch") as SquashStretch
	if sq: sq.scale_mult = 1.0 + 0.4 * (1.0 - _t / swell_time)
	if _t <= 0.0:
		_split(e)


func _split(e: Enemy) -> void:
	if e.is_queued_for_deletion() or miniSplitter == null:
		return
	var scene: PackedScene = load(e.scene_file_path)
	var vel := e.linear_velocity
	var dir := vel.normalized() if vel.length() > 1.0 else Vector2.RIGHT
	var parent := e.get_parent()

	for i in pieces:
		var t := 0.0 if pieces == 1 else float(i) / (pieces - 1) - 0.5   # -0.5 .. 0.5
		var piece_dir := dir.rotated(t * 2.0 * spread)
		var m := scene.instantiate() as Enemy
		m.data = miniSplitter
		m.setup(m.data)
		m.generation = e.generation + 1
		m.position = e.position + piece_dir * e.data.radius
		var v := piece_dir * vel.length() * inherit
		(func():
			parent.add_child(m)
			m.linear_velocity = v).call_deferred()
	Crank.add(crank_gain)
	RunState.add_score(points)
	Audio.play("split", 1.0, 0.0, e.global_position)
	e.queue_free()
	
