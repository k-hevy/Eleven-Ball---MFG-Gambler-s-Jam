class_name UpgradeCard
extends Button

signal chosen(upgrade : UpgradeData)
var upgrade : UpgradeData

@onready var title_label : Label = $VBoxContainer/Title
@onready var description_label : Label = $VBoxContainer/Description

func _ready() -> void:
	mouse_entered.connect(func(): Audio.play("ui_hover", 1.0, -8.0))
	pressed.connect(func(): chosen.emit(upgrade); Audio.play("ui_click"))  


func _setup(data : UpgradeData, stacks := 0) -> void:
	upgrade = data
	title_label.text = data.title
	if data.max_stacks > 0:
		title_label.text += "  (%d/%d)" % [stacks + 1, data.max_stacks]
	description_label.text = data.description
