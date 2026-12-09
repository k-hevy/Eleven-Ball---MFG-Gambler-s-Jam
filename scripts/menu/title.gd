extends Control


func _ready() -> void:
	if OS.has_feature("web"):
		$VBox/QuitButton.hide()
	for b in find_children("*", "Button"):
		b.mouse_entered.connect(func(): Audio.play("ui_hover", 1.0, -8.0))
		b.pressed.connect(func(): Audio.play("ui_click"))


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/arena.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
