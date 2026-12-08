class_name UpgradeCard
extends Button

signal chosen(upgrade : UpgradeData)
var upgrade: UpgradeData

@onready var title_label : Label = $VBoxContainer/Title
@onready var description_label : Label = $VBoxContainer/Description

func _ready() -> void:
	pressed.connect(func(): chosen.emit(upgrade))  


func _setup(data : UpgradeData) -> void:
	upgrade = data
	title_label.text = data.title
	description_label.text = data.description
