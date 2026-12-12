extends Node

@onready var menu: AudioStreamPlayer = $MenuPlayer
@onready var game: AudioStreamPlayer = $GamePlayer

const SILENT := -60.0
const FADE := 0.6                              # menu <-> game crossfade
const LAYER_FADE := 1.5                        # layers easing in/out with the dial
const LAYER_AT := {1: 5.0, 2: 99.0, 3: 99.0} # sync stream index : dial value that turns it on

var _mode := &""
var _tweens := {}
var _layer_on := {}
var _loop_len := INF
var _game_start_ms := 0


func _ready() -> void:
	menu.volume_db = SILENT
	game.volume_db = SILENT
	for i in LAYER_AT:
		_layer_on[i] = false
		game.stream.set_sync_stream_volume(i, SILENT)
	for i in game.stream.stream_count:
		_loop_len = minf(_loop_len, game.stream.get_sync_stream(i).get_length())
	Crank.changed.connect(_on_dial)


func _process(_delta: float) -> void:
	# layers have different lengths, so restart them all together at the shortest one
	if game.playing and (Time.get_ticks_msec() - _game_start_ms) / 1000.0 >= _loop_len - 0.05:
		_start_game()


func play_menu() -> void:
	if _mode == &"menu": return
	_mode = &"menu"
	if not menu.playing: menu.play()
	_fade(menu, 0.0)
	_fade(game, SILENT, true)


func play_game() -> void:
	if _mode == &"game": return
	_mode = &"game"
	if not game.playing: _start_game()
	_apply_layers(Crank.value, true)
	_fade(game, 0.0)
	_fade(menu, SILENT, true)


func _start_game() -> void:
	_game_start_ms = Time.get_ticks_msec()
	game.play()


func _on_dial(v: float) -> void:
	_apply_layers(v, false)


func _apply_layers(v: float, instant: bool) -> void:
	for i in LAYER_AT:
		var on : bool = v >= LAYER_AT[i]
		if instant:
			_kill(i)
			game.stream.set_sync_stream_volume(i, 0.0 if on else SILENT)
		elif on != _layer_on[i]:
			_kill(i)
			var t := create_tween()
			_tweens[i] = t
			t.tween_method(func(db: float): game.stream.set_sync_stream_volume(i, db),
				game.stream.get_sync_stream_volume(i), 0.0 if on else SILENT, LAYER_FADE)
		_layer_on[i] = on


func _fade(p: AudioStreamPlayer, db: float, stop_after := false) -> void:
	_kill(p)
	var t := create_tween()
	_tweens[p] = t
	t.tween_property(p, "volume_db", db, FADE)
	if stop_after:
		t.tween_callback(p.stop)


func _kill(key) -> void:
	if _tweens.has(key) and _tweens[key].is_valid():
		_tweens[key].kill()
