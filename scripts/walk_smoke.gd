extends CPUParticles2D

@export var min_speed := 80.0
@onready var player := get_parent() as Player

func _process(_delta: float) -> void:
	emitting = player.linear_velocity.length() > min_speed and not player.is_dashing()
