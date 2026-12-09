class_name ChargeFx
extends Node

@export var amount := 28
@export var life := 0.5
@export var radius_start := 90.0
@export var pull := 650.0
@export var color_low := Color("ffffffff")
@export var color_full := Color("ff5940ff")
@export var speed_scale_full := 2.2
@export var streak_width := 2
@export var streak_length := 10
@export var additive := true

var _player : Player
var _p : CPUParticles2D


func _ready() -> void:
	_player = get_parent() as Player
	_p = CPUParticles2D.new()
	_p.amount = amount
	_p.lifetime = life
	_p.emitting = false
	_p.local_coords = true
	_p.explosiveness = 0.0
	_p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE_SURFACE
	_p.emission_sphere_radius = radius_start
	_p.spread = 180.0
	_p.gravity = Vector2.ZERO
	_p.initial_velocity_min = 0.0
	_p.initial_velocity_max = 0.0
	_p.radial_accel_min = -pull
	_p.radial_accel_max = -pull * 1.3
	_p.particle_flag_align_y = true
	_p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_p.z_index = 15
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(1.0, 0.2))
	_p.scale_amount_curve = shrink
	var img := Image.create(streak_width, streak_length, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_p.texture = ImageTexture.create_from_image(img)
	if additive:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_p.material = mat
	_player.add_child.call_deferred(_p)


func _process(_delta: float) -> void:
	var on := _player.is_charging()
	_p.emitting = on
	if on:
		var c := _player.charge_ratio()
		_p.color = color_low.lerp(color_full, c)
		_p.speed_scale = lerpf(1.0, speed_scale_full, c)
