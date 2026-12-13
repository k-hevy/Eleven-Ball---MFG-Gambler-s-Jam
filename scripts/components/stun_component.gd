class_name StunFx
extends Node2D
# Little stars orbiting an enemy's head while it is stunned but no longer flying.

@export var star_count := 3
@export var speed := 5.0
@export var star_color := Color("ffe066")

var _enemy : Enemy
var _t := 0.0
var _orbit := Vector2(14.0, 5.0)
var _k := 1.0


func _ready() -> void:
	_enemy = get_parent() as Enemy
	top_level = true          # stay upright, don't squash or rotate with the body
	z_index = 20
	visible = false


func _process(delta: float) -> void:
	var on := _enemy != null and _enemy.is_physics_processing() \
			and _enemy.stun_timer > 0.0 and not _enemy.is_launched()
	if on != visible:
		visible = on
	if not on:
		return
	_t += delta
	var r := _enemy.data.radius
	_orbit = Vector2(r * 0.9, r * 0.28)
	_k = r / 16.0
	global_position = _enemy.global_position + Vector2(0.0, -(r + 6.0))
	queue_redraw()


func _draw() -> void:
	for i in star_count:
		var a := _t * speed + TAU * float(i) / float(star_count)
		var behind := sin(a) < 0.0
		var col := star_color
		col.a = 0.55 if behind else 1.0
		_star(Vector2(cos(a) * _orbit.x, sin(a) * _orbit.y), (3.0 if behind else 4.5) * _k, col)


func _star(center: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 10:
		var rad := r if k % 2 == 0 else r * 0.45
		pts.append(center + Vector2.from_angle(-PI * 0.5 + TAU * float(k) / 10.0) * rad)
	draw_colored_polygon(pts, col)
