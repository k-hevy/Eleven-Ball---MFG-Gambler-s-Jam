class_name FallAnim
extends RefCounted
# Static helpers for sinking into pockets.


static func find_visual(body: Node) -> Node2D:
	for c in body.get_children():
		if c is Sprite2D or c is AnimatedSprite2D or c is Polygon2D:
			return c
	return null


# Enemies: spiral into the hole while the game keeps running, then free.
static func sink_and_free(body: RigidBody2D, hole: Vector2, time: float) -> void:
	body.set_physics_process(false)
	body.set_deferred("freeze", true)
	body.set_deferred("collision_layer", 0)
	body.set_deferred("collision_mask", 0)
	for c in body.get_children():
		if c is SquashStretch:
			c.set_process(false)
	var visual := find_visual(body)
	if visual == null:
		body.queue_free()
		return
	var tw := body.create_tween().set_parallel(true)
	_sink_tweens(tw, visual, hole, time)
	var pos := hole if hole != Vector2.INF else body.global_position
	tw.chain().tween_callback(func():
		Audio.play("thump", randf_range(0.9, 1.1), -6.0, pos)
		Fx.burst(pos, Color("4b4b4bff"), 0.6)   # small dust puff, delete if you don't want it
		body.queue_free()
	)
	


# Player: runs while the whole tree is paused. Await it.
static func sink_paused(body: Node2D, hole: Vector2, time: float) -> void:
	var visual := find_visual(body)
	if visual == null:
		await body.get_tree().create_timer(time, true, false, true).timeout
		return
	visual.set_meta("fall_base", visual.transform)
	var tw := body.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	_sink_tweens(tw, visual, hole, time)
	await tw.finished


# Player: pop back in after the respawn, still paused. Await it.
static func pop_in_paused(body: Node2D, time: float) -> void:
	var visual := find_visual(body)
	if visual == null or not visual.has_meta("fall_base"):
		return
	var base : Transform2D = visual.get_meta("fall_base")
	visual.position = base.origin
	visual.rotation = base.get_rotation()
	visual.skew = base.get_skew()
	visual.scale = Vector2.ZERO
	var tw := body.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(visual, "scale", base.get_scale(), time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished
	visual.transform = base
	visual.remove_meta("fall_base")


static func _sink_tweens(tw: Tween, visual: Node2D, hole: Vector2, time: float) -> void:
	tw.tween_property(visual, "scale", Vector2.ZERO, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_property(visual, "rotation", visual.rotation + TAU, time)
	if hole != Vector2.INF:
		tw.tween_property(visual, "global_position", hole, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
