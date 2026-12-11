class_name Tutorial
extends Node
# Run-wide state and lifecycle. No UI lives here.

signal score_changed(total: int)
signal banner_requested(text: String, duration: float, color: Color)
signal run_ended(victory: bool)
signal score_gained(amount: int)

var resume_wave := 0        # waves already cleared; 0 = fresh run
var wave_start_score := 0
var picked_upgrades: Array[UpgradeData] = []

var score := 0
var wave := 0
var chain := 0
var max_chain := 0
var knockouts := 0
var ended := false
var tutorial_seen := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Events.enemy_fell.connect(func(_p): _bump_chain(); knockouts += 1)
	Events.enemy_hit.connect(func(_p, _s): _bump_chain())
	Events.wave_started.connect(func(_n): wave_start_score = score)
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
	resume_wave = 0 if victory else maxi(wave - 1, 0)
	run_ended.emit(victory)


func _reset(keep := false) -> void:
	ended = false
	wave = 0
	chain = 0
	max_chain = 0
	knockouts = 0
	score = wave_start_score if keep else 0
	if not keep:
		resume_wave = 0
		picked_upgrades.clear()
		wave_start_score = 0
	score_changed.emit(score)
	Crank.reset()
	Audio.set_loop("charge", false)
	Audio.set_loop("roll", false)
	Engine.time_scale = 1.0
	get_tree().paused = false


func restart(keep_progress := false) -> void:
	_reset(keep_progress)
	Audio.play("restart")
	Transition.reload()



func go_to_title() -> void:
	_reset()
	Transition.change_scene("res://scenes/ui/title_menu.tscn")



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
