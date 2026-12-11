class_name EndMenu
extends CanvasLayer

func _ready() -> void:
	Music.play_menu()
	process_mode = Node.PROCESS_MODE_ALWAYS
	%Score.text = "Score: " + str(RunState.score)
	%Chain.text = "MaxChains: " + str(RunState.max_chain)
	%Knockouts.text = "Knockouts: " + str(RunState.knockouts)
	%Wave.text = "Wave reached: " + str(RunState.wave)
	%RetryButton.text = "RETRY WAVE %d" % RunState.wave
	%RetryButton.pressed.connect(func(): RunState.restart(true))
	%NewRunButton.pressed.connect(func(): RunState.restart(false))
	%TitleButton.pressed.connect(RunState.go_to_title)
	(%RetryButton if %RetryButton.visible else %NewRunButton).grab_focus()
