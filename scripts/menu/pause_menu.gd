extends CanvasLayer

@onready var root : Control = $Control
@onready var vfx_slider : HSlider = $Control/VBoxContainer/SfxSlider
@onready var music_slider : HSlider = $Control/VBoxContainer/MusicSlider


func _ready() -> void:
	music_slider.value_changed.connect(_on_music_slider_value_changed)
	visible = false
	_setup_bus_slider("SFX", vfx_slider)
	_setup_bus_slider("Music", music_slider)
	for b in find_children("*", "Button"):
		b.mouse_entered.connect(func(): Audio.play("ui_hover", 1.0, -8.0))
		b.pressed.connect(func(): Audio.play("ui_click"))


func _setup_bus_slider(bus_name: String, slider: HSlider) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus != -1:
		slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus))
	else:
		var label := slider.get_parent().get_node_or_null("VolumeLabel")
		if label:
			label.hide()
		slider.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if root.visible:
		_close()
	elif not get_tree().paused and not RunState.ended:
		_open()


func _open() -> void:
	visible = true
	Audio.play("pause")
	root.show()
	get_tree().paused = true


func _close() -> void:
	visible = false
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


func _on_music_slider_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Music")
	if bus != -1:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, 0.0001)))
