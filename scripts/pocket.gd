extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		body.fall()
	elif body.is_in_group("player"):
		body.fall()
