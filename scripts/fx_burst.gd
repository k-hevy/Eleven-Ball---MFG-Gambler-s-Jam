class_name FxBurst
extends CPUParticles2D
# Self-configuring spark burst. Tune the exports in the Inspector.

@export var base_amount := 9
@export var life := 0.4
@export var speed_min := 220.0
@export var speed_max := 620.0
@export var damp := 260.0
@export var streak_width := 3      # texture pixels
@export var streak_length := 14
@export var size_min := 0.7
@export var size_max := 1.6
@export var additive := true       # glow blend

static var _tex : ImageTexture


func _ready() -> void:
	z_index = 20
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lifetime = life
	explosiveness = 1.0
	one_shot = true
	local_coords = false
	direction = Vector2.UP
	spread = 180.0
	gravity = Vector2.ZERO
	initial_velocity_min = speed_min
	initial_velocity_max = speed_max
	damping_min = damp
	damping_max = damp
	particle_flag_align_y = true   # long axis points along travel
	scale_amount_min = size_min
	scale_amount_max = size_max
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.0))
	scale_amount_curve = shrink
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	color_ramp = fade
	texture = _get_tex()
	if additive:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat
	emitting = false


func play(at: Vector2, tint: Color, amount_scale := 1.0) -> void:
	global_position = at
	color = tint
	amount = maxi(int(base_amount * amount_scale), 1)
	restart()
	emitting = true
	finished.connect(queue_free)


func _get_tex() -> ImageTexture:
	if _tex == null:
		var img := Image.create(streak_width, streak_length, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_tex = ImageTexture.create_from_image(img)
	return _tex
