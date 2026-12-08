extends Node

@warning_ignore("unused_signal")
signal enemy_hit(position: Vector2, strength: float)
@warning_ignore("unused_signal")
signal enemy_fell(position: Vector2)
@warning_ignore("unused_signal")
signal player_fell(position: Vector2)
@warning_ignore("unused_signal")
signal bumper_hit(position: Vector2)

@warning_ignore("unused_signal")
signal player_hurt(position : Vector2, strength : float)
@warning_ignore("unused_signal")
signal explosion(position: Vector2, radius: float)


@warning_ignore("unused_signal")
signal wave_started(number : int)
@warning_ignore("unused_signal")
signal wave_cleared(number : int)
