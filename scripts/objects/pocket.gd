extends Area2D


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy") or body.is_in_group("player"):
		body.fall(global_position)
