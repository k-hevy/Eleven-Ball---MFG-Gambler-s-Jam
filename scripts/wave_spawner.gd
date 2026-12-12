extends Node2D

@export_group("Wave 11 Tease")
@export var tease_lines : PackedStringArray = ["VICTORY!", "...WAIT...", "Somethings wrong?", "...", "THE DIAL GOES TO ELEVEN"]
@export var tease_colors : Array[Color] = [Color("ffd34d"), Color("ff3b3b"), Color("ffd34d"), Color("ffd34d"), Color("ff3b3b")]
@export var tease_hold_times : PackedFloat32Array = [2.6, 1.8, 2.5, 1.0, 5.0]

@export var banner_font : Font
@export var pocket_clearance := 100.0
@export var min_spawning_distance := 300.0
@export var bumper_clearance := 48.0

@export var upgrade_menu : CanvasLayer
@export var arena_bounds: ReferenceRect
@export var enemies_root : Node2D
@export var enemy_scene : PackedScene
@export var entries : Array[WaveEntry]
@export var spawn_interval := 0.15
@export var between_waves := 1.5

@export var max_enemies := 40

@export var final_wave := 11
@export var final_max_enemies := 40

var wave := 0
var spawning := false
var waiting_for_pick := false


func _ready() -> void:
	Music.play_game()
	wave = RunState.resume_wave
	if wave >= final_wave - 1:
		Crank.lock_overdrive()   # wave 11 needs the permanent overdrive the tease normally sets
	upgrade_menu.picked.connect(_start_next_wave)
	await get_tree().create_timer(1.0).timeout
	await get_tree().create_timer(1.0, false).timeout
	_start_next_wave()


func _process(_delta: float) -> void:
	if wave > 0 and not spawning and not waiting_for_pick and get_tree().get_nodes_in_group("enemy").is_empty():
		waiting_for_pick = true
		Events.wave_cleared.emit(wave)
		if wave >= final_wave:
			RunState.end_run(true)
		elif wave == final_wave -1:
			_fake_victory()
		else:
			upgrade_menu.open()


func _start_next_wave() -> void:
	waiting_for_pick = false
	spawning = true
	wave += 1
	RunState.wave = wave
	Events.wave_started.emit(wave)
	var cap := final_max_enemies if wave >= final_wave else max_enemies
	for data in _build_wave(wave):
		while get_tree().get_nodes_in_group("enemy").size() >= cap:
			await get_tree().create_timer(0.3, false).timeout
		_spawn(data)
		await get_tree().create_timer(spawn_interval, false).timeout
	spawning = false


func _build_wave(n : int) -> Array[EnemyData]:
	var list : Array[EnemyData] = []
	for entry in entries:
		var count := entry.count_for(n)
		if n >= final_wave:  # wave 11: everything spawns
			count = maxi(count, maxi(entry.base_count, 3))
		for i in count:
			list.append(entry.enemy)
	list.shuffle()
	return list


func _spawn(data : EnemyData) -> void:
	var enemy := enemy_scene.instantiate() as Enemy
	enemy.data = data
	enemy.setup(data)
	enemy.global_position = _random_spawn_point()
	enemies_root.add_child(enemy)
	Audio.play("spawn", randf_range(0.9, 1.2), -16.0, enemy.global_position)


func _random_spawn_point() -> Vector2:
	var player := get_tree().get_first_node_in_group("player") as Player
	var rect := arena_bounds.get_global_rect()
	var bumpers := get_tree().get_nodes_in_group("bumpers")
	for i in 20:
		var p  := Vector2(
			randf_range(rect.position.x, rect.end.x),
			randf_range(rect.position.y, rect.end.y)
		)
		if player != null and p.distance_to(player.global_position) < min_spawning_distance:
			continue
		if not _is_clear_of_bumpers(p, bumpers):
			continue
		var near_pocket := false
		for pocket in get_tree().get_nodes_in_group("pocket"):
			if p.distance_to((pocket as Node2D).global_position) < pocket_clearance:
				near_pocket = true
		if near_pocket:
			continue
			
		return p
	return rect.get_center()


func _is_clear_of_bumpers(p: Vector2, bumpers: Array[Node]) -> bool:
	for bumper in bumpers:
		var node := bumper as Node2D
		if node != null and p.distance_to(node.global_position) < bumper_clearance:
			return false
	return true


func _fake_victory() -> void:
	for i in tease_lines.size():
		Audio.play(["fanfare", "scratch", "eleven"][mini(i, 2)])
		RunState.banner(tease_lines[i], tease_hold_times[i], tease_colors[i])
		if i == tease_lines.size() - 1:
			Crank.lock_overdrive()
		await get_tree().create_timer(tease_hold_times[i], false).timeout
	_start_next_wave()
