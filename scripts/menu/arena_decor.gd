class_name ArenaDecor
extends Node2D

const SEGMENTS := 11            # one per crank level, 1..11
const MAX_SCUFFS := 80
const SCUFF_LIFE := 14.0        # seconds a chalk mark takes to fade out


# A tiny node that forwards _draw() to a Callable, so all the painting code lives in this file.
class DrawLayer extends Node2D:
	var painter: Callable

	func _draw() -> void:
		if painter.is_valid():
			painter.call(self)


@export_group("Table")
## The playable area = the inside edges of the four wall shapes in arena.tscn.
@export var table_rect := Rect2(20, 22, 1264, 643)

@export_group("Look")
@export var rail_color := Color("c79a5b")
@export var rail_width := 4.0
@export var edge_shadow_width := 26.0
@export_range(0.0, 1.0) var edge_shadow_alpha := 0.35
@export var marking_color := Color(1, 1, 1, 0.07)
@export var lamp_color := Color(1.0, 0.86, 0.55, 0.20)
@export_range(0.0, 1.0) var vignette_strength := 0.45
## Leave empty to use res://fonts/m5x7.ttf (the project font).
@export var font: Font

@export_group("Dial")
@export var show_dial := true
@export var dial_radius := 215.0
@export var dial_color_low := Color("4fb3c8")
@export var dial_color_high := Color("ff4a3d")

@export_group("Extras")
@export var show_pocket_frames := true
@export var chalk_enabled := true
@export var dust_enabled := true

var _time := 0.0
var _level := 1.0                       # smoothed Crank.value, drives the dial
var _glow: Sprite2D
var _dial_layer: DrawLayer
var _scuff_layer: DrawLayer
var _pocket_positions := PackedVector2Array()
var _scuffs: Array[Dictionary] = []


func _ready() -> void:
	if font == null:
		var path := "res://fonts/m5x7.ttf"
		font = (load(path) as Font) if ResourceLoader.exists(path) else ThemeDB.fallback_font

	_level = Crank.value
	for pocket in get_tree().get_nodes_in_group("pockets"):
		_pocket_positions.append(to_local((pocket as Node2D).global_position))

	_build_glow()
	_build_vignette()
	_make_layer(-8, _paint_table)
	if show_dial:
		_dial_layer = _make_layer(-8, _paint_dial)
	if show_pocket_frames:
		_make_layer(-6, _paint_pocket_frames)
	if dust_enabled:
		_build_dust()
	if chalk_enabled:
		_scuff_layer = _make_layer(-6, _paint_scuffs)
		Events.wall_hit.connect(_on_wall_hit)


func _process(delta: float) -> void:
	_time += delta

	if _glow != null:
		_glow.modulate.a = lamp_color.a * (1.0 + 0.05 * sin(_time * 1.3))

	if _dial_layer != null:
		_level = lerpf(_level, Crank.value, 1.0 - exp(-8.0 * delta))
		_dial_layer.queue_redraw()

	if not _scuffs.is_empty():
		for s in _scuffs:
			s["age"] += delta
		while not _scuffs.is_empty() and _scuffs[0]["age"] > SCUFF_LIFE:
			_scuffs.pop_front()
		if _scuff_layer != null:
			_scuff_layer.queue_redraw()


# ---------------------------------------------------------------- building

func _make_layer(z: int, painter: Callable) -> DrawLayer:
	var layer := DrawLayer.new()
	layer.z_index = z
	layer.painter = painter
	add_child(layer)
	return layer


func _radial_texture(inner: Color, outer: Color, inner_offset: float) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([inner_offset, 1.0])
	g.colors = PackedColorArray([inner, outer])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)     # radius = half the texture, so it reaches the middle of every edge
	tex.width = 256
	tex.height = 256
	return tex


func _build_glow() -> void:
	_glow = Sprite2D.new()
	_glow.texture = _radial_texture(Color.WHITE, Color(1, 1, 1, 0), 0.0)
	_glow.position = table_rect.get_center()
	_glow.scale = table_rect.size / 256.0 * 0.9
	_glow.modulate = lamp_color
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = mat
	_glow.z_index = -9
	add_child(_glow)


func _build_vignette() -> void:
	var v := Sprite2D.new()
	v.texture = _radial_texture(Color(0, 0, 0, 0), Color(0, 0, 0, vignette_strength), 0.55)
	v.position = table_rect.get_center()
	v.scale = table_rect.size / 256.0
	v.z_index = -7
	add_child(v)


func _build_dust() -> void:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])

	var p := CPUParticles2D.new()
	p.position = table_rect.get_center()
	p.z_index = -6
	p.amount = 36
	p.lifetime = 9.0
	p.preprocess = 9.0                  # already floating when the scene starts
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = table_rect.size * 0.5
	p.direction = Vector2(1, -0.3)
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 10.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = Color(1, 1, 1, 0.14)
	p.color_ramp = ramp
	add_child(p)


# ---------------------------------------------------------------- painting

func _paint_table(c: CanvasItem) -> void:
	var r := table_rect
	var mid := r.get_center()

	_paint_edge_shadows(c, r)

	# markings: head string, the "D" and the foot spot
	var head_x := r.position.x + r.size.x * 0.25
	var foot_x := r.position.x + r.size.x * 0.75
	c.draw_line(Vector2(head_x, r.position.y), Vector2(head_x, r.end.y), marking_color, 2.0)
	c.draw_arc(Vector2(head_x, mid.y), 90.0, PI * 0.5, PI * 1.5, 32, marking_color, 2.0, true)
	c.draw_circle(Vector2(head_x, mid.y), 4.0, marking_color)
	c.draw_circle(Vector2(foot_x, mid.y), 5.0, marking_color)

	# cushion edge line, drawn fully inside the table
	c.draw_rect(r.grow(-rail_width * 0.5), rail_color, false, rail_width)

	# rail diamonds: 7 along the long sides, 3 along the short sides
	var diamond := Color(0.95, 0.9, 0.75, 0.55)
	var inset := rail_width + 8.0
	for i in range(1, 8):
		var x := r.position.x + r.size.x * float(i) / 8.0
		_draw_diamond(c, Vector2(x, r.position.y + inset), 4.5, diamond)
		_draw_diamond(c, Vector2(x, r.end.y - inset), 4.5, diamond)
	for j in range(1, 4):
		var y := r.position.y + r.size.y * float(j) / 4.0
		_draw_diamond(c, Vector2(r.position.x + inset, y), 4.5, diamond)
		_draw_diamond(c, Vector2(r.end.x - inset, y), 4.5, diamond)


func _paint_edge_shadows(c: CanvasItem, r: Rect2) -> void:
	var w := edge_shadow_width
	var dark := Color(0, 0, 0, edge_shadow_alpha)
	var clear := Color(0, 0, 0, 0)
	var cols := PackedColorArray([dark, dark, clear, clear])
	var top_l := r.position
	var top_r := Vector2(r.end.x, r.position.y)
	var bot_r := r.end
	var bot_l := Vector2(r.position.x, r.end.y)
	c.draw_polygon(PackedVector2Array([top_l, top_r, top_r + Vector2(0, w), top_l + Vector2(0, w)]), cols)
	c.draw_polygon(PackedVector2Array([bot_l, bot_r, bot_r + Vector2(0, -w), bot_l + Vector2(0, -w)]), cols)
	c.draw_polygon(PackedVector2Array([top_l, bot_l, bot_l + Vector2(w, 0), top_l + Vector2(w, 0)]), cols)
	c.draw_polygon(PackedVector2Array([top_r, bot_r, bot_r + Vector2(-w, 0), top_r + Vector2(-w, 0)]), cols)


func _draw_diamond(c: CanvasItem, p: Vector2, s: float, color: Color) -> void:
	c.draw_colored_polygon(PackedVector2Array([
		p + Vector2(0, -s), p + Vector2(s, 0), p + Vector2(0, s), p + Vector2(-s, 0),
	]), color)


func _paint_pocket_frames(c: CanvasItem) -> void:
	var dark := rail_color.darkened(0.45)
	for p in _pocket_positions:
		c.draw_arc(p, 44.0, 0.0, TAU, 48, dark, 9.0, true)
		c.draw_arc(p, 48.0, 0.0, TAU, 48, rail_color, 2.0, true)


func _paint_dial(c: CanvasItem) -> void:
	var ctr := table_rect.get_center()
	var overdrive := Crank.overdrive
	var pulse := 0.5 + 0.5 * sin(_time * 9.0)
	var start := deg_to_rad(135.0)
	var seg := deg_to_rad(270.0) / float(SEGMENTS)
	var gap := deg_to_rad(2.5)
	var num_size := 32

	for i in SEGMENTS:
		var t := float(i) / float(SEGMENTS - 1)
		var lit := 1.0 if overdrive else clampf(_level - float(i), 0.0, 1.0)
		var col := dial_color_low.lerp(dial_color_high, t)
		var peak := 0.55 + (0.25 * pulse if overdrive else 0.0)
		col.a = lerpf(0.10, peak, lit)

		var a0 := start + seg * float(i) + gap * 0.5
		var a1 := start + seg * float(i + 1) - gap * 0.5
		c.draw_arc(ctr, dial_radius, a0, a1, 12, col, 14.0, true)

		# the numeral for this level, just inside the ring
		var text := str(i + 1)
		var tcol := col
		tcol.a = lerpf(0.14, 0.7, lit)
		var pos := ctr + Vector2.from_angle((a0 + a1) * 0.5) * (dial_radius - 34.0)
		_draw_centered_text(c, text, pos, num_size, tcol)

	# the big faded "11" in the middle, brighter the higher the crank is
	var norm := clampf((_level - 1.0) / float(SEGMENTS - 1), 0.0, 1.0)
	var big := dial_color_low.lerp(dial_color_high, norm)
	big.a = 0.05 + 0.10 * norm + (0.10 * pulse if overdrive else 0.0)
	_draw_centered_text(c, "11", ctr, 160, big)


func _draw_centered_text(c: CanvasItem, text: String, center: Vector2, size: int, color: Color) -> void:
	if font == null:
		return
	var extent := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size)
	var pos := center + Vector2(-extent.x * 0.5, font.get_ascent(size) - extent.y * 0.5)
	c.draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)


func _paint_scuffs(c: CanvasItem) -> void:
	var chalk := Color(0.62, 0.8, 1.0)
	for s in _scuffs:
		var fade := 1.0 - float(s["age"]) / SCUFF_LIFE
		var col := chalk
		col.a = 0.35 * fade
		var p: Vector2 = s["pos"]
		var t: Vector2 = s["tangent"]
		var n: Vector2 = s["normal"]
		var half := float(s["len"]) * 0.5
		c.draw_line(p - t * half, p + t * half, col, 2.0)
		col.a = 0.22 * fade
		c.draw_circle(p + t * half * 0.4 + n * 5.0, 1.6, col)
		c.draw_circle(p - t * half * 0.2 + n * 9.0, 1.2, col)


# ---------------------------------------------------------------- events

func _on_wall_hit(pos: Vector2, strength: float) -> void:
	var r := table_rect
	var local := to_local(pos)
	var d_left := absf(local.x - r.position.x)
	var d_right := absf(r.end.x - local.x)
	var d_top := absf(local.y - r.position.y)
	var d_bottom := absf(r.end.y - local.y)
	var nearest := minf(minf(d_left, d_right), minf(d_top, d_bottom))
	var inset := rail_width + 2.0

	var p := local
	var normal := Vector2.DOWN
	if nearest == d_left:
		p = Vector2(r.position.x + inset, clampf(local.y, r.position.y, r.end.y))
		normal = Vector2.RIGHT
	elif nearest == d_right:
		p = Vector2(r.end.x - inset, clampf(local.y, r.position.y, r.end.y))
		normal = Vector2.LEFT
	elif nearest == d_top:
		p = Vector2(clampf(local.x, r.position.x, r.end.x), r.position.y + inset)
		normal = Vector2.DOWN
	else:
		p = Vector2(clampf(local.x, r.position.x, r.end.x), r.end.y - inset)
		normal = Vector2.UP

	_scuffs.append({
		"pos": p,
		"normal": normal,
		"tangent": normal.orthogonal(),
		"len": lerpf(8.0, 26.0, clampf(strength, 0.0, 1.0)),
		"age": 0.0,
	})
	if _scuffs.size() > MAX_SCUFFS:
		_scuffs.pop_front()
