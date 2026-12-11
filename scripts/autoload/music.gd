extends Node

@onready var menu: AudioStreamPlayer = $MenuPlayer
@onready var game: AudioStreamPlayer = $GamePlayer
@export var music_db := -8.0
var _mode := &""
var _tweens := {}

func _ready() -> void:
	Crank.changed.connect(_on_dial)
	Crank.overdrive_started.connect(func(): _layer(3, 0.0))
	game.play()
	game.volume_db = -60.0
	for i in [1, 2, 3]:
		game.stream.set_sync_stream_volume(i, -60.0)
	menu.play()

func play_menu() -> void:
	if _mode == &"menu": return
	_mode = &"menu"
	_fade(menu, 0.0)
	_fade(game, -60.0)

func play_game() -> void:
	if _mode == &"game": return
	_mode = &"game"
	_fade(game, 0.0)
	_fade(menu, -60.0)

func _on_dial(v: float) -> void:
	_layer(1, 0.0 if v >= 5.0 else -60.0)
	_layer(2, 0.0 if v >= 8.0 else -60.0)
	_layer(3, 0.0 if v >= 11.0 else -60.0)

func _layer(i: int, db: float) -> void:
	game.stream.set_sync_stream_volume(i, db)


func _fade(p: AudioStreamPlayer, db: float) -> void:
	if _tweens.has(p) and _tweens[p].is_valid():
		_tweens[p].kill()
	_tweens[p] = create_tween()
	_tweens[p].tween_property(p, "volume_db", db, 0.6)
