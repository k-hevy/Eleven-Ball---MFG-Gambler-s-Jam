# upgrade_card.gd
class_name UpgradeCard
extends Control

signal chosen(upgrade: UpgradeData)

@export var frames: Array[Texture2D]   # your 4 variations

@onready var frame: TextureRect = $Frame
@onready var icon: TextureRect = $Icon
@onready var title: Label = $Title
@onready var desc: Label = $Description

var upgrade: UpgradeData

func _ready() -> void:
	pivot_offset = size / 2.0
	mouse_entered.connect(func(): create_tween().tween_property(self, "scale", Vector2(1.06, 1.06), 0.08); Audio.play("ui_hover", 1.0, -8.0))
	mouse_exited.connect(func(): create_tween().tween_property(self, "scale", Vector2.ONE, 0.08); Audio.play("ui_hover", 1.0, -8.0))

func setup(u: UpgradeData, stacks: int) -> void:
	upgrade = u
	# frame follows how many times it's been taken: 0 stacks = frame 0, etc.
	frame.texture = frames[clampi(stacks, 0, frames.size() - 1)]
	icon.texture = u.icon
	title.text = u.title
	desc.text = u.description

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		chosen.emit(upgrade)
