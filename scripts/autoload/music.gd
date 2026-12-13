extends Node

@onready var menu: AudioStreamPlayer = $MenuPlayer
@onready var game: AudioStreamPlayer = $GamePlayer

const SILENT := -60.0
const FADE := 0.6          # menu <-> game crossfade
const TRACK_FADE := 1.5    # song to song crossfade
# sync stream index : first wave that song plays (highest reached wins)
const TRACK_FROM_WAVE := {0: 1, 1: 4, 2: 7, 3: 10}
# loudness trim per song in dB (the files were mastered at different levels)
const TRACK_DB := {0: 2.0, 1: -1.0, 2: 6.0, 3: 0.0}

var _mode := &""
var _tweens := {}
var _current := -1


func _ready() -> void:
	menu.volume_db = SILENT
	game.volume_db = SILENT
	for i in TRACK_FROM_WAVE:
		game.stream.set_sync_stream_volume(i, SILENT)
	Events.wave_started.connect(_on_wave_started)


func play_menu() -> void:
	if _mode == &"menu": return
	_mode = &"menu"
	if not menu.playing: menu.play()
	_fade(menu, 0.0)
	_fade(game, SILENT, true)


func play_game() -> void:
	if _mode == &"game": return
	_mode = &"game"
	if not game.playing: game.play()
	# a retry resumes at the lost wave, so start on that wave's song
	_switch_to(_track_for(RunState.resume_wave + 1), true)
	_fade(game, 0.0)
	_fade(menu, SILENT, true)


func _on_wave_started(number: int) -> void:
	var want := _track_for(number)
	if _mode == &"game" and want != _current:
		_switch_to(want, false)


func _track_for(wave: int) -> int:
	var best := 0
	for i in TRACK_FROM_WAVE:
		if wave >= TRACK_FROM_WAVE[i]:
			best = maxi(best, i)
	return best


func _switch_to(i: int, instant: bool) -> void:
	_current = i
	for k in TRACK_FROM_WAVE:
		_set_track(k, TRACK_DB[k] if k == i else SILENT, instant)


func _set_track(k: int, db: float, instant: bool) -> void:
	_kill(k)
	if instant:
		game.stream.set_sync_stream_volume(k, db)
		return
	var t := create_tween()
	_tweens[k] = t
	t.tween_method(func(v: float): game.stream.set_sync_stream_volume(k, v),
		game.stream.get_sync_stream_volume(k), db, TRACK_FADE)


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
