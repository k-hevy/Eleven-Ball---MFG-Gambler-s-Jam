extends Node
# Run-wide state and lifecycle. No UI lives here.

signal score_changed(total: int)
signal banner_requested(text: String, duration: float, color: Color)
signal run_ended(victory: bool)
signal score_gained(amount: int)

var score := 0
var wave := 0
var chain := 0
var max_chain := 0
var knockouts := 0
var ended := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Events.enemy_fell.connect(func(_p): _bump_chain(); knockouts += 1)
	Events.enemy_hit.connect(func(_p, _s): _bump_chain())
	Crank.changed.connect(func(v): if v <= Crank.MIN_VALUE: chain = 0)


func add_score(base: int) -> void:
	var gained := int(base * Crank.score_multiplier())
	score += gained
	score_changed.emit(score)
	score_gained.emit(gained)


func banner(text: String, duration := 2.0, color := Color.WHITE) -> void:
	banner_requested.emit(text, duration, color)


func end_run(victory: bool) -> void:
	if ended:
		return
	ended = true
	Engine.time_scale = 1.0
	get_tree().paused = true
	run_ended.emit(victory)


func _reset() -> void:
	ended = false
	score = 0
	wave = 0
	chain = 0
	max_chain = 0
	knockouts = 0
	score_changed.emit(score)
	Crank.reset()
	Audio.set_loop("charge", false)
	Audio.set_loop("roll", false)
	Engine.time_scale = 1.0
	get_tree().paused = false


func restart() -> void:
	_reset()
	Audio.play("restart")
	get_tree().reload_current_scene()
	get_tree().paused = true


func go_to_title() -> void:
	_reset()
	get_tree().change_scene_to_file("res://scenes/title.tscn")


func _bump_chain() -> void:
	chain += 1
	max_chain = maxi(max_chain, chain)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_K:
			kill_all_enemies()


func kill_all_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if is_instance_valid(enemy):
			enemy.queue_free()
