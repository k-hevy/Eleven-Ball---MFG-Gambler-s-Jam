class_name OverdriveFX
extends CanvasLayer

const EDGE_SHADER := preload("res://shaders/edge_strobe.gdshader")

@export var banner_font : Font
@export var glow_color := Color(1.6, 1.2, 0.7)
@export var glow_speed := 6.0
@export var edge_color := Color("ff2a1a")
@export var edge_strobe_speed := 8.0
@export var banner_text := "OVERDRIVE!"
@export var banner_color := Color("ff3b3b")
@export var banner_time := 1.2
@export var fade_in := 0.15
@export var fade_out := 0.4

@export_range(0.5, 1.4) var edge_start := 0.5
@export_range(0.0, 1.0) var edge_max_alpha := 0.5

@onready var edges : ColorRect = $Edges

var _player : Player
var _mat : ShaderMaterial
var _tween : Tween
var _t := 0.0

func _ready() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = EDGE_SHADER
	_mat.set_shader_parameter("edge_color", edge_color)
	_mat.set_shader_parameter("strobe_speed", edge_strobe_speed)
	_mat.set_shader_parameter("intensity", 0.0)
	_mat.set_shader_parameter("edge_start", edge_start)
	_mat.set_shader_parameter("max_alpha", edge_max_alpha)
	edges.material = _mat
	set_process(false)
	_player = get_tree().get_first_node_in_group("player") as Player
	Crank.overdrive_started.connect(_on_started)
	Crank.overdrive_ended.connect(_on_ended)


func _process(delta: float) -> void:
	_t += delta
	if _player:
		var k := 0.5 + 0.5 * sin(_t * glow_speed)
		_player.modulate = Color.WHITE.lerp(glow_color, k)


func _on_started() -> void:
	_t = 0.0
	set_process(true)
	_fade_edges(1.0, fade_in)
	if not Crank.permanent:
		RunState.banner(banner_text,  banner_time, banner_color, banner_font)


func _on_ended() -> void:
	set_process(false)
	if _player:
		_player.modulate = Color.WHITE
	_fade_edges(0.0, fade_out)


func _fade_edges(target: float, time: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(func(v): _mat.set_shader_parameter("intensity", v), _mat.get_shader_parameter("intensity"), target, time)
