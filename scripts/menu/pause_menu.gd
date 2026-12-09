extends CanvasLayer

@onready var root : Control = $Control
@onready var slider : HSlider = $Control/VBoxContainer/Slider


func _ready() -> void:
	var bus := AudioServer.get_bus_index("SFX")
	if bus != -1:
		slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus))
	else:
		slider.get_parent().get_node("VolumeLabel").hide()
		slider.hide()
	for b in find_children("*", "Button"):
		b.mouse_entered.connect(func(): Audio.play("ui_hover", 1.0, -8.0))
		b.pressed.connect(func(): Audio.play("ui_click"))


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if root.visible:
		_close()
	elif not get_tree().paused and not RunState.ended:
		_open()


func _open() -> void:
	Audio.play("pause")
	root.show()
	get_tree().paused = true


func _close() -> void:
	Audio.play("unpause")
	root.hide()
	get_tree().paused = false


func _on_resume_button_pressed() -> void:
	_close()


func _on_restart_button_pressed() -> void:
	root.hide()
	RunState.restart()


func _on_title_button_pressed() -> void:
	root.hide()
	RunState.go_to_title()


func _on_volume_slider_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("SFX")
	if bus != -1:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, 0.0001)))
