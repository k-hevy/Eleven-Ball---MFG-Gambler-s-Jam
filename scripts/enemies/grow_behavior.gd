class_name GrowBehavior
extends EnemyBehavior

@export_file("*.tres") var adult_path := ""   # a path, not a direct reference (see note below)
@export var grow_time := 5.0
@export var warn_time := 2.0                  # last seconds: pulse + swell
@export var max_generation := 2          # minis of generation >= this never grow

var _age := 0.0

func tick(e: Enemy, delta: float) -> void:
	if not e.is_stunned():
		e.chase()
	if adult_path == "" or e.generation >= max_generation:
		return

	_age += delta
	var left := grow_time - _age
	if left <= warn_time:
		var p := 1.0 - left / warn_time
		var sq := e.get_node_or_null("SquashStretch") as SquashStretch
		if sq: sq.scale_mult = 1.0 + 0.35 * p
		var adult: EnemyData = load(adult_path)
		var pulse := sin(Time.get_ticks_msec() * (0.01 + 0.03 * p)) > 0.0
		e.sprite.self_modulate = adult.color if pulse else e.data.color
	if left <= 0.0:
		_grow(e)


func _grow(e: Enemy) -> void:
	var sq := e.get_node_or_null("SquashStretch") as SquashStretch
	if sq: sq.scale_mult = 1.0
	e.morph(load(adult_path))
	var target := e.sprite.scale
	e.setup(e.data)
	e.sprite.scale = target * 1.4                 # little pop
	e.create_tween().tween_property(e.sprite, "scale", target, 0.2)
	Audio.play("grow", 1.0, 0.0, e.global_position)
