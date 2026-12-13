extends Area2D

@export var pull_radius := 110.0
@export var pull_strength := 350.0    # acceleration at the hole's edge; 0 at the rim of the pull zone
@export var pull_player := true      # true = it drags you in too

func _physics_process(_delta: float) -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		_pull(e)
	if pull_player:
		for p in get_tree().get_nodes_in_group("player"):
			_pull(p)

func _pull(body: Node) -> void:
	var rb := body as RigidBody2D
	if rb == null or rb.freeze:
		return
	var to := global_position - rb.global_position
	var d := to.length()
	if d > pull_radius or d < 1.0:
		return
	var t := 1.0 - d / pull_radius                       # 0 at the rim, 1 at the hole
	rb.apply_central_force(to / d * pull_strength * t * rb.mass)   # * mass = same pull for Grunts and Heavies

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy") or body.is_in_group("player"):
		body.fall(global_position)
