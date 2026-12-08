extends Camera2D

@export var max_offset := 22.0     # px at full trauma
@export var max_roll := 0.025      # radians
@export var decay := 2.5

var trauma := 0.0

func _ready() -> void:

	Eventbus.player_hurt.connect(func(_p, s): _add_trauma(0.45 + 0.5 * s))

	Eventbus.enemy_hit.connect(_on_enemy_hit)
	Eventbus.enemy_fell.connect(func(_p): _add_trauma(0.3))
	Eventbus.player_fell.connect(func(_p): _add_trauma(0.5))
	Eventbus.bumper_hit.connect(func(_p): _add_trauma(0.55))
	Eventbus.explosion.connect(func(_p, _r): _add_trauma(0.8))
	
	


func _on_enemy_hit(_pos: Vector2, strength: float) -> void:
	# slow tap = small shake, full-speed hit = big shake, crank adds a little
	var kick := 0.1 + 0.55 * strength + 0.15 * Crank.normalized() as float
	trauma = minf(1.0, maxf(trauma, kick) + 0.1)

func _process(delta: float) -> void:
	trauma = maxf(0.0, trauma - decay * delta)
	var s := pow(trauma, 1.5)       # gentle hits stay small, hard hits grow quickly
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * max_offset * s
	rotation = randf_range(-1.0, 1.0) * max_roll * s

func _add_trauma(amount: float) -> void:
	trauma = minf(1.0, maxf(trauma, amount))
