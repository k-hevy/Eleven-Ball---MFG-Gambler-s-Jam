class_name PopupSpawner
extends Node
# Floating "+score" and "COMBO xN!" text. Add as a child of the arena scene.

@export_group("Score popups")
@export var show_score := true
@export var score_size := 30

@export var color_ramp : Gradient     # left = dial 1, right = dial 11
@export var score_color := Color("ffd34d")

@export_group("Combo popups")
@export var milestones : PackedInt32Array = [3, 5, 8, 12, 16, 20, 30, 50, 70, 90, 100, 111]
@export var combo_text := "COMBO x%d!"
@export var combo_size := 54
@export var combo_every_hit := true     # also show "x4", "x5"... on every hit
@export var every_hit_size := 26

@export_group("Look")
@export var color_low := Color("ecf0ffff")
@export var color_high := Color("ffffffff")
@export var outline_color := Color.WHITE
@export var outline := 8
@export var custom_font : Font 

@export_group("Motion")
@export var rise := 80.0
@export var duration := 0.8
@export var pop_scale := 1.5

var _pending_score := 0
var _last_chain := 0
var _next_milestone := 0


func _ready() -> void:
	Events.bumper_scored.connect(_on_bumper_scored)
	RunState.score_gained.connect(func(a): _pending_score = a)
	Events.enemy_hit.connect(func(pos, _s): _on_event(pos, false))
	Events.enemy_fell.connect(func(pos): _on_event(pos, true))


func _on_event(pos: Vector2, fell: bool) -> void:
	var tint := _tint()
	if fell and show_score and _pending_score > 0:
		_spawn(pos, "+%d" % _pending_score, score_size, score_color)
		_pending_score = 0

	var c := RunState.chain
	if c < _last_chain:
		_next_milestone = 0
	_last_chain = c

	var fire := false
	while _next_milestone < milestones.size() and c >= milestones[_next_milestone]:
		_next_milestone += 1
		fire = true
	if fire:
		_spawn(pos + Vector2(0, -50), combo_text % c, combo_size, tint)
	elif combo_every_hit and not fell and c > 1:
		_spawn(pos + Vector2(0, -50), "x%d" % c, every_hit_size, tint)


func _spawn(pos: Vector2, text: String, size: int, color: Color) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var l := Label.new()
	l.text = text
	
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", outline_color)
	l.add_theme_constant_override("outline_size", outline)
	l.process_mode = Node.PROCESS_MODE_ALWAYS
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.z_index = 50
	scene.add_child(l)
	l.reset_size()
	l.pivot_offset = l.size / 2.0
	l.global_position = pos + Vector2(randf_range(-24.0, 24.0), randf_range(-12.0, 12.0)) - l.size / 2.0
	l.rotation = deg_to_rad(randf_range(-8.0, 8.0))
	l.scale = Vector2.ONE * 0.4

	var s := l.create_tween()
	s.tween_property(l, "scale", Vector2.ONE * pop_scale, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	s.tween_property(l, "scale", Vector2.ONE, 0.12)
	var m := l.create_tween().set_parallel(true)
	m.tween_property(l, "global_position:y", l.global_position.y - rise, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	m.tween_property(l, "modulate:a", 0.0, duration * 0.4).set_delay(duration * 0.6)
	m.chain().tween_callback(l.queue_free)



func _tint() -> Color:
	if color_ramp == null:
		return color_low.lerp(color_high, Crank.normalized())
	return color_ramp.sample(Crank.normalized())


func _on_bumper_scored(pos: Vector2, amount: int) -> void:
	if show_score:
		_spawn(pos + Vector2(0, -30), "+%d" % amount, score_size - 6, score_color)
