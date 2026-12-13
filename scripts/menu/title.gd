extends Control


func _ready() -> void:
	$ColorRect.modulate.a = 0.0
	%Subtitle2.text = "Best Run: " + str(RunState.best_score)
	if OS.has_feature("web"):
		$VBox/QuitButton.hide()
	for b in find_children("*", "Button"):
		b.mouse_entered.connect(func(): Audio.play("ui_hover", 1.0, -8.0))
		b.pressed.connect(func(): Audio.play("ui_click"))
	Music.play_menu()


func _on_start_button_pressed() -> void:
	Transition.change_scene("res://scenes/arena.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
