extends Node
# Drop a file in res://audio/sfx/ and call Audio.play("filename", pitch, db, position).
# hit.wav, hit_2.wav, hit_3.wav share the key "hit" and play at random.
# Pass a position to get distance falloff + panning. Omit it for full volume.

const SFX_DIR := "res://audio/sfx/"
const POOL_SIZE := 24
const MIN_GAP := 0.04   # seconds between plays of the same key
const GAPS := {"hit_big": 0.3, "hit": 0.1}   # seconds between plays of the same key

var _last_dial := 1.0
var low_pitch := 0.8
var high_pitch := 1.8
var master_db := 0.0
var max_distance := 1600.0   # silent at this distance from the player
var attenuation := 1.3       # higher = quieter sooner
var panning := 0.6           # 0 = no left/right panning

var _streams := {}      # key -> Array[AudioStream]
var _players : Array[AudioStreamPlayer2D] = []
var _next := 0
var _last := {}         # key -> last play time (ms)
var _loops := {}        # key -> AudioStreamPlayer2D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_folder()
	for i in POOL_SIZE:
		_players.append(_make_player())

	Events.wall_hit.connect(func(pos, s): play("wall", randf_range(0.9, 1.1), -14.0 + 12.0 * s, pos))
	Events.enemy_hit.connect(func(pos, s): play("hit_big" if s > 0.8 else "hit", _crank_pitch(), -8.0 + 8.0 * s, pos))
	Events.bumper_hit.connect(func(pos): play("bumper", randf_range(0.9, 1.1), 0.0, pos))
	Events.enemy_fell.connect(func(pos): play("fall", randf_range(0.95, 1.1), 0.0, pos))
	Events.player_fell.connect(func(pos): play("fall", 0.8, 0.0, pos))
	Events.player_hurt.connect(func(pos, _s): play("hurt", 1.0, 0.0, pos))
	Events.explosion.connect(func(pos, _r): play("explosion", randf_range(0.9, 1.1), 0.0, pos))
	Crank.overdrive_started.connect(func(): play("overdrive"))
	Events.wave_started.connect(func(_n): play("wave_start"))
	Events.wave_cleared.connect(func(_n): play("wave_clear"))
	Crank.changed.connect(_on_dial)
	Crank.overdrive_started.connect(func(): set_loop("overdrive_hum", true, 1.0, -14.0))
	Crank.overdrive_ended.connect(func():
		set_loop("overdrive_hum", false)
		play("overdrive_end")
	)
	RunState.run_ended.connect(func(victory): play("win" if victory else "game_over"))


func play(key: String, pitch := 1.0, db := 0.0, pos := Vector2.INF) -> void:

	if  not _streams.has(key):
		push_warning("Audio: no sound named '%s'. Loaded: %s" % [key, _streams.keys()])
		return
	var now := Time.get_ticks_msec()
	if now - _last.get(key, -1000) < GAPS.get(key, MIN_GAP) * 1000.0:
		return
	_last[key] = now
	var p := _free_player()
	p.stream = _streams[key].pick_random()
	p.pitch_scale = pitch
	p.volume_db = db + master_db
	p.global_position = _listener_pos() if pos == Vector2.INF else pos
	p.play()


# Looping sounds (charging, rolling). Call every frame or on state change.
func set_loop(key: String, active: bool, pitch := 1.0, db := 0.0, pos := Vector2.INF) -> void:
	if not _streams.has(key):
		return
	var p : AudioStreamPlayer2D = _loops.get(key)
	if p == null:
		p = _make_player()
		p.stream = _streams[key][0]
		p.finished.connect(func(): if _loops.get(key) == p and p.has_meta("on"): p.play())
		_loops[key] = p
	p.pitch_scale = pitch
	p.volume_db = db + master_db
	p.global_position = _listener_pos() if pos == Vector2.INF else pos
	if active and not p.playing:
		p.set_meta("on", true)
		p.play()
	elif not active and p.has_meta("on"):
		p.remove_meta("on")
		p.stop()


func _listener_pos() -> Vector2:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return player.global_position if player else Vector2.ZERO


func _crank_pitch() -> float:
	return remap(Crank.value, Crank.MIN_VALUE, Crank.MAX_VALUE, low_pitch, high_pitch)


func _make_player() -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new()
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.max_distance = max_distance
	p.attenuation = attenuation
	p.panning_strength = panning
	if AudioServer.get_bus_index("SFX") != -1:
		p.bus = "SFX"
	add_child(p)
	return p


func _load_folder() -> void:
	for file in DirAccess.get_files_at(SFX_DIR):
		# exported builds list "name.wav.import"; strip it
		var f := file.trim_suffix(".import").trim_suffix(".remap")
		var ext := f.get_extension().to_lower()
		if ext not in ["wav", "ogg", "mp3"]:
			continue
		var key := f.get_basename()
		var rx := RegEx.create_from_string("_\\d+$")
		key = rx.sub(key, "")
		if not _streams.has(key):
			_streams[key] = []
		var stream := load(SFX_DIR + f) as AudioStream
		if stream and stream not in _streams[key]:
			_streams[key].append(stream)


func _on_dial(v: float) -> void:
	if v > _last_dial:
		if v < Crank.MAX_VALUE:
			play("dial_up", remap(v, Crank.MIN_VALUE, Crank.MAX_VALUE, 0.8, 1.8), -10.0)
	else:
		play("dial_down", 1.0, -10.0)
	_last_dial = v


func _free_player() -> AudioStreamPlayer2D:
	for p in _players:
		if not p.playing:
			return p
	var p := _players[_next]
	_next = (_next + 1) % POOL_SIZE
	return p


func _process(_delta: float) -> void:
	var paused := get_tree().paused
	for p in _loops.values():
		p.stream_paused = paused          # freezes the loop and resumes it where it was
		if p.has_meta("on"):
			p.global_position = _listener_pos()
