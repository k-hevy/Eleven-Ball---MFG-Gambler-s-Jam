class_name EnemyData
extends Resource

enum Special { NONE, SPLIT, EXPLODE }

@export var display_name := "Grunt"
@export var color := Color.WHITE
@export var radius := 16.0

@export_group("behavior")
@export var stun_time = 1.0
@export var max_walk_speed := 120.0   # keep below LAUNCHED_SPEED (250)

@export_group("physics")
@export var mass := 0.5
@export var walk_force := 400.0
@export var linear_damp := 1.5

@export_group("Crank")
@export var crank_per_hit := 0.5

@export_group("Special")
@export var special := Special.NONE
@export var split_speed := 500.0         # SPLIT: min speed to split
@export var split_scene: EnemyData       # SPLIT: what it splits into
