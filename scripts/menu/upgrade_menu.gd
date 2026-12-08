extends CanvasLayer

signal picked()
@export var pool : Array[UpgradeData]
@export var card_scene : PackedScene
@onready var choices : HBoxContainer = $Control/Choices


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  


func open() -> void:
	visible = true
	var options := pool.duplicate()
	options.shuffle()
	for upgrade in options.slice(0, 3):
		var card := card_scene.instantiate() as UpgradeCard
		choices.add_child(card)
		card._setup(upgrade)
		card.chosen.connect(_on_picked)


func _on_picked(upgrade : UpgradeData) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	player.apply_upgrade(upgrade)
	for child in choices.get_children():
		child.queue_free()
	hide()
	get_tree().paused = false
	picked.emit()
