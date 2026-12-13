extends Camera2D

@export var max_offset := 22.0     # px at full trauma
@export var max_roll := 0.025      # radians
@export var decay := 2.5

@export var fall_hold_time := 0.8 # how long camera stays put after fall
@export var follow_speed := 8.0    # how fast it catches back up
var cinematic := false

var trauma := 0.0
var _hold_timer := 0.0
var _target: Node2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	top_level = true
	_target = get_tree().get_first_node_in_group("player") as Node2D
	if _target:
		global_position = _target.global_position

	Events.player_hurt.connect(func(_p, s): _add_trauma(0.45 + 0.5 * s))
	Events.enemy_hit.connect(_on_enemy_hit)
	Events.enemy_fell.connect(func(_p): _add_trauma(0.3))
	Events.player_fell.connect(_on_player_fell)
	Events.bumper_hit.connect(func(_p): _add_trauma(0.55))
	Events.explosion.connect(func(_p, _r): _add_trauma(0.8))


func _on_player_fell(_pos: Vector2) -> void:
	_add_trauma(0.5)
	_hold_timer = fall_hold_time


func _on_enemy_hit(_pos: Vector2, strength: float) -> void:
	# slow tap = small shake, full-speed hit = big shake, crank adds a little
	var kick := 0.1 + 0.55 * strength + 0.15 * Crank.normalized() as float
	trauma = minf(1.0, maxf(trauma, kick) + 0.1)


func _process(_delta: float) -> void:
	# Use unscaled delta so the hold timer still counts down while get_tree().paused = true
	var unscaled_dt := get_process_delta_time()

	if _hold_timer > 0.0:
		_hold_timer = maxf(0.0, _hold_timer - unscaled_dt)
	elif is_instance_valid(_target):
		global_position = global_position.lerp(_target.global_position, 1.0 - exp(-follow_speed * unscaled_dt))

	trauma = maxf(0.0, trauma - decay * unscaled_dt)
	var s := pow(trauma, 1.5)       # gentle hits stay small, hard hits grow quickly
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * max_offset * s
	rotation = randf_range(-1.0, 1.0) * max_roll * s


func _add_trauma(amount: float) -> void:
	trauma = minf(1.0, maxf(trauma, amount))
