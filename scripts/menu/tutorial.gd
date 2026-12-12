extends CanvasLayer

@onready var pages: TabContainer = %Pages
@onready var next: Button = %NextButton
@onready var back: Button = %BackButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in find_children("*", "Button"):
		b.mouse_entered.connect(func(): Audio.play("ui_hover", 1.0, -8.0))
		b.pressed.connect(func(): Audio.play("ui_click"))
	if RunState.tutorial_seen:
		queue_free()
		return
	get_tree().paused = true
	next.pressed.connect(_next)
	back.pressed.connect(func(): _go(pages.current_tab - 1))
	%SkipButton.pressed.connect(_close)
	_go(0)

func _go(i: int) -> void:
	pages.current_tab = clampi(i, 0, pages.get_tab_count() - 1)
	back.visible = pages.current_tab > 0
	next.text = "START" if pages.current_tab == pages.get_tab_count() - 1 else "NEXT"

func _next() -> void:
	if pages.current_tab == pages.get_tab_count() - 1:
		_close()
	else:
		_go(pages.current_tab + 1)

func _close() -> void:
	RunState.tutorial_seen = true
	get_tree().paused = false
	queue_free()
