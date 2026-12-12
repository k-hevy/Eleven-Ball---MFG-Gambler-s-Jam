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
	%RetryButton.text = "RETRY WAVE %d" % RunState.wave
	%RetryButton.pressed.connect(func(): RunState.restart(true))
	%NewRunButton.pressed.connect(func(): RunState.restart(false))
	%TitleButton.pressed.connect(RunState.go_to_title)
	(%RetryButton if %RetryButton.visible else %NewRunButton).grab_focus()
	await get_tree().create_timer(1.2, true).timeout
	Music.play_menu()
	
