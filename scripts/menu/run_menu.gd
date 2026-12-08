class_name RunMenu
extends CanvasLayer

signal restart_requested()

@onready var banner : Label = $Banner
@onready var summary : Control = $Summary
@onready var title : Label = $Summary/VBoxContainer/Title
@onready var stats : Label = $Summary/VBoxContainer/Stats
@onready var hint : Label = $Summary/VBoxContainer/Hint

@export var win_title := "ELEVEN BALL CLEARED!"
@export var win_color := Color("ffd34d")

@export var lose_color := Color("ff3b3b")
@export var lose_title := "KNOCKED OUT"

@export_multiline var stats_format := "SCORE   %d\nMAX CHAIN   %d\nKNOCKOUTS   %d\nWAVE   %d"
@export var restart_delay := 0.6
@export var banner_start_scale := 1.6
@export var banner_pop_time := 0.15
@export var banner_fade_time := 0.35

var _can_restart := false

func _ready() -> void:
	banner.modulate.a = 0
	summary.visible = false
	banner.resized.connect(func(): banner.pivot_offset = banner.size / 2.0)


func show_banner(text: String, duration: float, color: Color) -> void:
	banner.text = text
	banner.add_theme_color_override("font_color", color)
	banner.modulate.a = 1.0
	banner.scale = Vector2.ONE * banner_start_scale
	var t := create_tween()
	t.tween_property(banner, "scale", Vector2.ONE, banner_pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(maxf(duration - banner_fade_time - banner_pop_time, 0.1))
	t.tween_property(banner, "modulate:a", 0.0, banner_fade_time)


func show_summary(victory: bool, score: int, max_chain: int, knockouts: int, wave: int) -> void:
	title.text = win_title if victory else lose_title
	title.add_theme_color_override("font_color", win_color if victory else lose_color)
	stats.text = stats_format % [score, max_chain, knockouts, wave]
	hint.visible = false
	summary.visible = true
	await get_tree().create_timer(restart_delay, true, false, true).timeout
	_can_restart = true
	hint.visible = true

func hide_summary() -> void:
	_can_restart = false
	summary.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not (summary.visible and _can_restart):
		return
	var pressed := false
	if event is InputEventKey and event.pressed:
		pressed = event.keycode in [KEY_R, KEY_ENTER, KEY_SPACE]
	elif event is InputEventMouseButton and event.pressed:
		pressed = true
	if pressed:
		get_viewport().set_input_as_handled()
		restart_requested.emit()
