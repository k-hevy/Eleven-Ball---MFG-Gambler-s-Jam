extends CanvasLayer


@onready var bar : ProgressBar = $Control/VBoxContainer/ProgressBar
@onready var crank_label : Label = $Control/VBoxContainer/CrankLabel
@onready var score_label : Label = $Control/VBoxContainer/ScoreLabel
@onready var hint_label : Label = $Control/VBoxContainer/HintLabel
@onready var heart_label : HealthBar = $Control/VBoxContainer/Hearts

var display_value := 0.0  # smoothed, so the bar doesn't jump

func _ready() -> void:
	RunState.run_ended.connect(func(_victory): hide())
	Crank.changed.connect(on_crank_changed)
	RunState.score_changed.connect(_on_score_changed)
	_on_score_changed(0)
	on_crank_changed(Crank.value)
	
	
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.health.changed.connect(_update_hearts)
		_update_hearts(player.health.hearts, player.health.max_hearts)


func _process(delta: float) -> void:
	var target := Crank.overdrive_ratio() if Crank.overdrive else Crank.normalized()
	display_value = lerp(display_value, target, 10.0 * delta)
	bar.value = display_value * 100.0
	
	crank_label.text = ("OVERDRIVE ") if Crank.overdrive else "CRANK LEVEL"


func on_crank_changed(_value: float) -> void:
	crank_label.pivot_offset = crank_label.size / 2.0
	var tween := create_tween()
	crank_label.scale = Vector2.ONE * 1.3
	tween.tween_property(crank_label, "scale", Vector2.ONE, 0.15)



func _update_hearts(hearts: int, max_health : int) -> void:
	heart_label.set_health(hearts, max_health)



func _on_score_changed(score : int) -> void:
	score_label.text = "Score: " + str(score)


func _on_timer_timeout() -> void:
	hint_label.modulate.a = 0.0 if hint_label.modulate.a > 0.5 else 1.0

	if hint_label.visible == false:
		hint_label.visible = true
	else:
		hint_label.visible = false
