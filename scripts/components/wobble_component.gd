class_name Wobble
extends Node

@export var angle_deg := 1.0
@export var scale_amount := 0.02
@export var speed := 1.5
@export var phase := 0.0
@export_group("Alert")
@export var alert_angle_deg := 6.0
@export var alert_scale := 0.12
@export var alert_speed := 3.0

var alert := 0.0          # 0..1, set from outside
var _t := 0.0
var _last := 0.0

@onready var target := get_parent() as Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last = Time.get_ticks_msec() / 1000.0
	target.pivot_offset = target.size / 2.0
	target.resized.connect(func(): target.pivot_offset = target.size / 2.0)

func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0     # unscaled, so hit-stop doesn't freeze it
	_t += (now - _last) * (speed + alert_speed * alert)
	_last = now
	var ang := angle_deg + alert_angle_deg * alert
	var sc := scale_amount + alert_scale * alert
	target.rotation = sin(_t + phase) * deg_to_rad(ang)
	target.scale = Vector2.ONE * (1.0 + sin(_t * 1.7 + phase) * sc)
