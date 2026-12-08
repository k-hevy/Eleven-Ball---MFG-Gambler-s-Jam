class_name EnemyBehavior
extends Resource

func tick(e : Enemy, _delta : float) -> void:
	if not e.is_stunned():
		e.chase()

func on_hit(_e: Enemy, _other: Node, _speed: float) -> void: pass
func on_fall(_e: Enemy) -> void: pass
