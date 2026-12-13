class_name EndMenu
extends CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in find_children("*", "Button"):
		b.mouse_entered.connect(func(): Audio.play("ui_hover", 1.0, -8.0))
		b.pressed.connect(func(): Audio.play("ui_click"))
	%Score.text = "Score: " + str(RunState.score)
	%Chain.text = "MaxChains: " + str(RunState.max_chain)
	%Knockouts.text = "Knockouts: " + str(RunState.knockouts)
	%Wave.text = "Wave reached: " + str(RunState.wave)
	_add_best_label()
	%RetryButton.text = "RETRY WAVE %d" % RunState.wave
	%RetryButton.pressed.connect(func(): RunState.restart(true))
	%NewRunButton.pressed.connect(func(): RunState.restart(false))
	%TitleButton.pressed.connect(RunState.go_to_title)
	(%RetryButton if %RetryButton.visible else %NewRunButton).grab_focus()
	await get_tree().create_timer(1.2, true).timeout
	Music.play_menu()


func _add_best_label() -> void:
	var stats := %Score.get_parent()           # the grid holding the four stats
	var vbox := stats.get_parent()
	var best := Label.new()
	best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best.add_theme_font_size_override("font_size", 32)
	if RunState.new_best:
		best.text = "NEW BEST!"
		best.add_theme_color_override("font_color", Color("ffd34d"))
		var tw := create_tween().set_loops()    # gentle pulse
		tw.tween_property(best, "modulate:a", 0.4, 0.5)
		tw.tween_property(best, "modulate:a", 1.0, 0.5)
	else:
		best.text = "Best: " + str(RunState.best_score)
	vbox.add_child(best)
	vbox.move_child(best, stats.get_index() + 1)
