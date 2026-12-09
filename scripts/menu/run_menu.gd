class_name RunMenu
extends CanvasLayer

signal restart_requested()

@export var win_title := "ELEVEN BALL CLEARED!"
@export var win_color := Color("ffd34d")
@export var lose_title := "KNOCKED OUT"
@export var lose_color := Color("ff3b3b")
@export_multiline var stats_format := "SCORE   %d\nMAX CHAIN   %d\nKNOCKOUTS   %d\nWAVE   %d"
@export var restart_delay := 0.6
@export var banner_start_scale := 1.6
@export var banner_pop_time := 0.15
@export var banner_fade_time := 0.35

@onready var banner : Label = $Banner
@onready var summary : Control = $Summary
@onready var title : Label = $Summary/VBoxContainer/Title
@onready var stats : Label = $Summary/VBoxContainer/Stats
@onready var hint : Label = $Summary/VBoxContainer/Hint

var _can_restart := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	banner.modulate.a = 0.0
	summary.visible = false
	banner.resized.connect(func(): banner.pivot_offset = banner.size / 2.0)
	RunState.banner_requested.connect(show_banner)
	RunState.run_ended.connect(_on_run_ended)
	restart_requested.connect(RunState.restart)


func show_banner(text: String, duration: float, color: Color) -> void:
	banner.text = text
	banner.add_theme_color_override("font_color", color)
	banner.modulate.a = 1.0
	banner.scale = Vector2.ONE * banner_start_scale
	var t := create_tween()
	t.tween_property(banner, "scale", Vector2.ONE, banner_pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(maxf(duration - banner_fade_time - banner_pop_time, 0.1))
	t.tween_property(banner, "modulate:a", 0.0, banner_fade_time)


func _on_run_ended(victory: bool) -> void:
	title.text = win_title if victory else lose_title
	title.add_theme_color_override("font_color", win_color if victory else lose_color)
	stats.text = stats_format % [RunState.score, RunState.max_chain, RunState.knockouts, RunState.wave]
	hint.visible = false
	summary.visible = true
	await get_tree().create_timer(restart_delay, true, false, true).timeout
	_can_restart = true
	hint.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if not (summary.visible and _can_restart):
		return
	var pressed := false
	if event is InputEventKey and event.pressed and not event.echo:
		pressed = event.keycode in [KEY_R, KEY_ENTER, KEY_SPACE]
	elif event is InputEventMouseButton and event.pressed:
		pressed = true
	if pressed:
		get_viewport().set_input_as_handled()
		restart_requested.emit()
