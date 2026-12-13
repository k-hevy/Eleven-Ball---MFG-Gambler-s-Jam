class_name RunMenu
extends CanvasLayer



@export var win_scene: PackedScene
@export var lose_scene: PackedScene
@export var banner_start_scale := 1.6
@export var banner_pop_time := 0.15
@export var banner_fade_time := 0.35
@onready var banner := $Banner

var _banner_tween : Tween

func show_banner(text: String, duration: float, color: Color, font : Font = null) -> void:
	banner.text = text
	var settings := banner.label_settings as LabelSettings
	if settings != null:
		settings.font_color = color
		if font != null:
			settings.font = font
	else:
		banner.add_theme_color_override("font_color", color)
		if font != null:
			banner.add_theme_font_override("font", font)

	banner.modulate.a = 1.0
	banner.scale = Vector2.ONE * banner_start_scale
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(banner, "scale", Vector2.ONE, banner_pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_interval(maxf(duration - banner_fade_time - banner_pop_time, 0.1))
	_banner_tween.tween_property(banner, "modulate:a", 0.0, banner_fade_time)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	banner.modulate.a = 0.0
	banner.resized.connect(func(): banner.pivot_offset = banner.size / 2.0)
	RunState.banner_requested.connect(show_banner)
	RunState.run_ended.connect(func(victory: bool):
		add_child((win_scene if victory else lose_scene).instantiate())
	)
