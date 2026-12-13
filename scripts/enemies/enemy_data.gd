class_name EnemyData
extends Resource


@export_group("textures")
@export var body_texture: Texture2D
@export var eyes_idle: Texture2D
@export var eyes_angry: Texture2D
@export var eyes_hurt: Texture2D


@export var eyes_alert: Texture2D   # charger windup / bomber lit
@export var eyes_dead: Texture2D    # falling into a pocket


@export var behavior : EnemyBehavior

@export var display_name := "Grunt"
@export var color := Color.WHITE
@export var radius := 16.0
@export var points := 100

@export_group("behavior")
@export var stun_time = 1.0
@export var max_walk_speed := 120.0   # keep below LAUNCHED_SPEED (250)
@export var weave_angle := 35.0    # degrees; 0 = straight line
@export var weave_speed := 2.5
@export var detection_range := 0.0   # 0 = always chases; otherwise wanders until you get this close
@export var bumper_avoid := 0.0      # 0 = ignores bumpers, 1 = steers around them

@export_group("physics")
@export var mass := 0.5
@export var walk_force := 400.0
@export var linear_damp := 1.5

@export_group("Crank")
@export var crank_per_hit := 0.5



func eye_set() -> Dictionary:
	return {&"idle": eyes_idle, &"angry": eyes_angry, &"hurt": eyes_hurt, &"alert": eyes_alert, &"dead": eyes_dead}
