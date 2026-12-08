extends CanvasLayer

const UI_SCENE := preload("res://scenes/run_menu.tscn")
var knockouts := 0
var max_chain := 0
var chain := 0
var wave := 0
var ended := false

var ui : RunMenu

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ui = UI_SCENE.instantiate()
	add_child(ui)
	ui.restart_requested.connect(restart)
	Eventbus.enemy_fell.connect(func(_p): _bump_chain(); knockouts += 1)
	Eventbus.enemy_hit.connect(func(_p, _s): _bump_chain())
	Crank.changed.connect(func(v): if v <= Crank.MIN_VALUE: chain = 0)


func _bump_chain():
	chain += 1
	max_chain = maxi(max_chain, chain)

func banner(text: String, duration := 2.0, color := Color.WHITE) -> void:
	ui.show_banner(text, duration, color)

func _end_run(victory : bool) -> void: 
	if ended:
		return
	ended = true
	Engine.time_scale = 1.0
	get_tree().paused = true
	ui.show_summary(victory, Score.total, max_chain, knockouts, wave)

func restart() -> void:
	ended = false
	ui.hide_summary()
	knockouts = 0
	max_chain = 0
	chain = 0
	wave = 0
	Score.reset()
	Crank.reset()
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().reload_current_scene()
