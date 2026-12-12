class_name RunMenu
extends CanvasLayer

@export var win_scene: PackedScene
@export var lose_scene: PackedScene
@export var banner_start_scale := 1.6
@export var banner_pop_time := 0.15
@export var banner_fade_time := 0.35

@onready var banner : Label = $Banner


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	banner.modulate.a = 0.0
	banner.resized.connect(func(): banner.pivot_offset = banner.size / 2.0)
	RunState.banner_requested.connect(show_banner)
	RunState.run_ended.connect(func(victory: bool):
		add_child((win_scene if victory else lose_scene).instantiate())
	)


func show_banner(text: String, duration: float, color: Color, font : Font) -> void:
	banner.text = text
	banner.add_theme_font_override("font", font)
	banner.add_theme_color_override("font_color", color)
	banner.modulate.a = 1.0
	banner.scale = Vector2.ONE * banner_start_scale
	var t := create_tween()
	t.tween_property(banner, "scale", Vector2.ONE, banner_pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(maxf(duration - banner_fade_time - banner_pop_time, 0.1))
	t.tween_property(banner, "modulate:a", 0.0, banner_fade_time)
