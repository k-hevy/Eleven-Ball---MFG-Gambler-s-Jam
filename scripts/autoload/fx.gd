extends Node
# Listens to game events and spawns particle bursts. Look is edited in fx_burst.tscn.

const BURST := preload("res://scenes/fx_burst.tscn")

const SMOKE_TINT := Color(0.55, 0.58, 0.65, 0.8)

const HIT_LOW := Color("ffe34cff")
const HIT_HIGH := Color("ff3b1f")
const FALL := Color("66ccff")
const WALL := Color("ffffffff")
const BUMPER := Color("ffffffff")
const BLAST := Color("e35620ff")
const HURT := Color("ff584dff")


const SMOKE := preload("res://scenes/fx_smoke.tscn")

func smoke(pos: Vector2) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var s := SMOKE.instantiate()
	s.process_mode = Node.PROCESS_MODE_ALWAYS
	scene.add_child(s)
	s.global_position = pos
	
func _ready() -> void:
	Events.enemy_hit.connect(func(pos, s): burst(pos, HIT_LOW.lerp(HIT_HIGH, Crank.normalized()), 0.5 + s * 1.5))
	Events.enemy_fell.connect(func(pos): burst(pos, FALL, 1.5))
	Events.player_fell.connect(_on_player_fell)
	Events.wall_hit.connect(func(pos, s): burst(pos, WALL, 0.4 + s))
	Events.bumper_hit.connect(func(pos): burst(pos, BUMPER, 1.0))
	Events.explosion.connect(func(pos, r): burst(pos, BLAST, clampf(r / 100.0, 1.5, 4.0)))
	Events.player_hurt.connect(func(pos, s): burst(pos, HURT, 1.0 + s))


func burst(pos: Vector2, tint: Color, amount_scale := 1.0, fx_scene: PackedScene = BURST) -> void:
	var root := get_tree().current_scene
	if root == null or fx_scene == null:
		return
	var b := fx_scene.instantiate()
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(b)
	if b.has_method("play"):
		b.play(pos, tint, amount_scale)
	else:
		b.global_position = pos

func _on_player_fell(pos: Vector2) -> void:
	burst(pos, FALL, 1.5)
	burst(pos, SMOKE_TINT, 1.0, SMOKE)
