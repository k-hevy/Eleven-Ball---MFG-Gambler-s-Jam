# wobble.gd, replaces the old one
class_name Wobble
extends Node

@export var angle_deg := 1.0
@export var scale_amount := 0.02
@export var speed := 1.5
@export var phase := 0.0

@onready var target := get_parent() as Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	target.pivot_offset = target.size / 2.0
	target.resized.connect(func(): target.pivot_offset = target.size / 2.0)

func _process(_delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0 * speed + phase
	target.rotation = sin(t) * deg_to_rad(angle_deg)
	target.scale = Vector2.ONE * (1.0 + sin(t * 1.7) * scale_amount)
