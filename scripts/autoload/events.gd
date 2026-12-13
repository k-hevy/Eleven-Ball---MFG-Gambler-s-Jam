extends Node

@warning_ignore_start("unused_signal")
signal wall_hit(position: Vector2, strength: float)
signal enemy_hit(position: Vector2, strength: float)
signal enemy_fell(position: Vector2)
signal player_fell(position: Vector2)
signal bumper_hit(position: Vector2)
signal bumper_scored(position: Vector2, amount: int)
signal player_hurt(position: Vector2, strength: float)
signal explosion(position: Vector2, radius: float)
signal wave_started(number: int)
signal wave_cleared(number: int)
@warning_ignore_restore("unused_signal")
