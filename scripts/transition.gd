extends CanvasLayer

func _ready() -> void:
	$ColorRect.modulate.a = 0.0


func change_scene(path: String) -> void:
	$AnimationPlayer.play("fade_out")
	await $AnimationPlayer.animation_finished
	get_tree().change_scene_to_file(path)
	get_tree().paused = false
	Engine.time_scale = 1.0
	$AnimationPlayer.play("fade_in")

func reload() -> void:
	$AnimationPlayer.play("fade_out")
	await $AnimationPlayer.animation_finished
	get_tree().reload_current_scene()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = false
	Engine.time_scale = 1.0
	$AnimationPlayer.play("fade_in")


func fade_out() -> void:
	$AnimationPlayer.play("fade_out")
	await $AnimationPlayer.animation_finished

func fade_in() -> void:
	$AnimationPlayer.play("fade_in")
	await $AnimationPlayer.animation_finished
