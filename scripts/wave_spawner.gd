extends Node2D

signal wave_started(number : int)
signal wave_cleared(number : int)

@export var upgrade_menu : CanvasLayer
@export var arena_bounds: ReferenceRect
@export var enemies_root : Node2D
@export var enemy_scene : PackedScene
@export var grunt : EnemyData
@export var heavy : EnemyData
@export var min_spawning_distance := 250.0
@export var max_enemies := 25
@export var spawn_interval := 0.15
@export var between_waves := 1.5


var wave := 0
var spawning := false
var waiting_for_pick := false


func _ready() -> void:
	upgrade_menu.picked.connect(_start_next_wave)
	await get_tree().create_timer(1.0).timeout
	_start_next_wave()


func _process(_delta: float) -> void:
	if wave > 0 and not spawning and not waiting_for_pick and get_tree().get_nodes_in_group("enemy").is_empty():
		waiting_for_pick = true
		wave_cleared.emit(wave)
		upgrade_menu.open()


func _start_next_wave() -> void:
	waiting_for_pick = false
	spawning = true
	wave += 1
	wave_started.emit(wave)
	
	for data in _build_wave(wave):
		while get_tree().get_nodes_in_group("enemy").size() >= max_enemies:
			await get_tree().create_timer(0.3).timeout
		_spawn(data)
		await get_tree().create_timer(spawn_interval).timeout
	
	spawning = false


func _build_wave(n : int) -> Array[EnemyData]:
	var list :  Array[EnemyData] = []
	for i in 1 + n * 1:
		list.append(grunt)
	if n >= 3:
		for i in n-2:
			list.append(heavy)
	list.shuffle()
	return list


func _spawn(data : EnemyData) -> void:
	var enemy := enemy_scene.instantiate() as Enemy
	enemy.data = data
	enemy.global_position = _random_spawn_point()
	enemies_root.add_child(enemy)


func _random_spawn_point() -> Vector2:
	var player := get_tree().get_first_node_in_group("player") as Player
	var rect := arena_bounds.get_global_rect()
	for i in 20:
		var p  := Vector2(
			randf_range(rect.position.x, rect.end.x),
			randf_range(rect.position.y, rect.end.y)
		)
		if player == null or p.distance_to(player.global_position) >= min_spawning_distance:
			return p
	return rect.get_center()
