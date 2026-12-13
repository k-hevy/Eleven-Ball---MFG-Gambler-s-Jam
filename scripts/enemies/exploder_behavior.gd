class_name ExploderBehavior
extends EnemyBehavior

enum State { CHASE, LIT, BURNOUT }

@export var fuse_time := 1.5
@export var blast_radius := 170.0
@export var blast_force := 1100.0
@export var player_push := 450.0
@export var panic_interval := 0.35
@export var panic_impulse := 450.0
@export var crank_spike := 2.0
@export var points := 150
@export var burnout_time := 3.0


var _state := State.CHASE
var _t := 0.0
var _panic_t := 0.0
var _contact_grace := 0.0



func tick(e: Enemy, delta: float) -> void:
	match _state:
		State.CHASE: _tick_chase(e)
		State.LIT:   _tick_lit(e, delta)
		State.BURNOUT: _tick_burnout(e, delta)


func on_hit(e: Enemy, other: Node, _speed: float) -> void:
	if _state == State.LIT and _contact_grace <= 0.0 and other.is_in_group("enemy"):
		_explode(e)


func _tick_chase(e : Enemy) -> void:
	if e.is_launched():
		_state = State.LIT
		_t = fuse_time
		_panic_t = 0.0
		_contact_grace = 0.0
		Audio.play("fuse", 1.0, 0.0, e.global_position)
	elif not e.is_stunned():
		e.chase()


func _tick_lit(e: Enemy, delta: float) -> void:
	e.eyes.set_state(&"alert")
	_t -= delta
	_contact_grace = maxf(0.0, _contact_grace - delta)
	
	var progress := 1.0 - _t / fuse_time
	var flash := sin(Time.get_ticks_msec() * (0.02 + 0.04 * progress)) > 0.0
	e.sprite.self_modulate = Color.WHITE if flash else Color.RED
	var sq := e.get_node_or_null("SquashStretch") as SquashStretch
	if sq: sq.scale_mult = 1.0 + 0.5 * progress

	_panic_t -= delta
	if _panic_t <= 0.0:
		_panic_t = panic_interval
		e.apply_central_impulse(_panic_dir(e) * panic_impulse * e.mass)

	if _t <= 0.0:
		_explode(e)


func _tick_burnout(e: Enemy, delta: float) -> void:
	_t -= delta
	# Keep scale back at normal and show a dim, scorched recovery tint
	e.sprite.self_modulate = e.data.color.darkened(0.55)

	# Prevent immediate re-lighting while still flying outward from the blast
	if _t <= 0.0 and not e.is_launched():
		_state = State.CHASE
		e.sprite.self_modulate = e.data.color


func _panic_dir(e: Enemy) -> Vector2:
	var best: Node2D = null
	var best_d := 400.0
	for n in e.get_tree().get_nodes_in_group("enemy"):
		if n != e and e.global_position.distance_to(n.global_position) < best_d:
			best = n
			best_d = e.global_position.distance_to(n.global_position)
	if best != null and randf() < 0.7:
		return (best.global_position - e.global_position).normalized()
	return Vector2.from_angle(randf() * TAU)


func _explode(e: Enemy) -> void:
	if e.is_queued_for_deletion():
		return
	var pos := e.global_position
	for n in e.get_tree().get_nodes_in_group("enemy"):
		if n == e:
			continue
		var d := pos.distance_to(n.global_position)
		if d < blast_radius:
			var falloff := 1.0 - d / blast_radius * 0.6
			n.apply_central_impulse((n.global_position - pos).normalized() * blast_force * falloff * n.mass)
	var p := e.player
	if p != null and pos.distance_to(p.global_position) < blast_radius:
		p.apply_central_impulse((p.global_position - pos).normalized() * player_push * p.mass)

	Crank.add(crank_spike)
	RunState.add_score(points)
	Events.explosion.emit(pos, blast_radius)
	_spawn_flash(e, pos)
	_reset(e)


func _spawn_flash(e: Enemy, pos: Vector2) -> void:
	var flash := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(Vector2.from_angle(TAU * i / 24.0) * blast_radius)
	flash.polygon = pts
	flash.color = Color(1.0, 0.8, 0.3, 0.8)
	flash.global_position = pos
	flash.scale = Vector2.ONE * 0.2
	e.get_parent().add_child(flash)
	var tw := flash.create_tween().set_parallel(true)
	tw.tween_property(flash, "scale", Vector2.ONE, 0.25)
	tw.tween_property(flash, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(flash.queue_free)


func _reset(e: Enemy) -> void:
	_state = State.BURNOUT
	_t = burnout_time
	var sq := e.get_node_or_null("SquashStretch") as SquashStretch
	if sq: sq.scale_mult = 1.0
	e.sprite.self_modulate = e.data.color.darkened(0.55)
