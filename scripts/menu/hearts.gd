class_name HealthBar
extends HBoxContainer

@export var full_tex: Texture2D
@export var empty_tex: Texture2D
@export var heart_size := Vector2(48, 48)

func set_health(current: int, maximum: int) -> void:
	# add or remove hearts if max health changed
	while get_child_count() < maximum:
		var t := TextureRect.new()
		t.custom_minimum_size = heart_size
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		add_child(t)
	while get_child_count() > maximum:
		get_child(get_child_count() - 1).queue_free()

	for i in get_child_count():
		(get_child(i) as TextureRect).texture = full_tex if i < current else empty_tex
