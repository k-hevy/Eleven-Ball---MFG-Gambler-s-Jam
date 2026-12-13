class_name ShadowComponent
extends Node2D


@export var target_name := ""                      # leave empty to auto-find the Sprite2D

@export_group("Look")
@export_range(0.0, 1.0) var opacity := 0.5
@export var size_scale := 1.3                      # shadow diameter relative to the ball
@export_range(0.3, 1.0) var squash_y := 0.85       # < 1 = flatter, "sitting on the table" look
## Shadow offset as a fraction of the ball's diameter (x = right, y = down).
@export var offset_ratio := Vector2(0.12, 0.2)
## Absolute z_index. Between the arena decoration (-9..-6) and the bodies (0).
@export var shadow_z := -2

static var _texture: GradientTexture2D            # one texture shared by every shadow

var _visual: Sprite2D
var _blob: Sprite2D


static func _get_texture() -> GradientTexture2D:
	if _texture == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.55, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0, 1), Color(0, 0, 0, 0)])
		_texture = GradientTexture2D.new()
		_texture.gradient = g
		_texture.fill = GradientTexture2D.FILL_RADIAL
		_texture.fill_from = Vector2(0.5, 0.5)
		_texture.fill_to = Vector2(1.0, 0.5)       # radius = half the texture
		_texture.width = 128
		_texture.height = 128
	return _texture


func _ready() -> void:
	# keep following the sprite while the tree is paused (the player's pocket fall runs paused)
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_as_relative = false
	z_index = shadow_z

	_visual = _find_visual()
	if _visual == null:
		push_warning("ShadowComponent: no Sprite2D found on " + str(get_parent().name) + ", set Target Name")
		set_process(false)
		return

	_blob = Sprite2D.new()
	_blob.texture = _get_texture()
	_blob.modulate.a = opacity
	add_child(_blob)
	_sync()


func _process(_delta: float) -> void:
	_sync()


func _sync() -> void:
	if _visual == null or not is_instance_valid(_visual) or _visual.texture == null:
		_blob.visible = false
		return

	# ball diameter in world pixels, read from the live sprite so breathing, growing,
	# swelling and the pocket sink all carry over to the shadow
	var s := _visual.global_scale
	var diameter := _visual.texture.get_size().x * (absf(s.x) + absf(s.y)) * 0.5
	if diameter < 1.0:
		_blob.visible = false
		return

	_blob.visible = _visual.is_visible_in_tree()
	global_position = _visual.global_position + offset_ratio * diameter
	global_rotation = 0.0                          # the shadow never rotates with the ball

	var k := diameter * size_scale / float(_blob.texture.get_width())
	_blob.scale = Vector2(k, k * squash_y)


func _find_visual() -> Sprite2D:
	var parent := get_parent()
	if parent == null:
		return null
	if target_name != "":
		return parent.get_node_or_null(target_name) as Sprite2D
	for c in parent.get_children():
		if c is Sprite2D and c != _blob:
			return c
	return null
