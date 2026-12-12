extends CanvasLayer

signal picked()

@export var pool : Array[UpgradeData]
@export var card_scene : PackedScene
@export var choices_count := 3

@onready var choices : HBoxContainer = $Control/CenterContainer/Choices


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func open() -> void:
	
	var player := get_tree().get_first_node_in_group("player") as Player
	player.reset_after_menu()
	var options := pool.filter(func(u): return player.stats.can_offer(u))
	if options.is_empty():
		picked.emit()
		return
	visible = true
	get_tree().paused = true
	Audio.play("upgrade_open")
	visible = true
	options.shuffle()
	for upgrade in options.slice(0, choices_count):
		var card := card_scene.instantiate() as UpgradeCard
		choices.add_child(card)
		card.setup(upgrade, player.stats.stacks_of(upgrade))
		card.chosen.connect(_on_picked)


func _on_picked(upgrade: UpgradeData) -> void:
	RunState.picked_upgrades.append(upgrade)
	var player := get_tree().get_first_node_in_group("player") as Player
	player.stats.apply(upgrade)
	for child in choices.get_children():
		child.queue_free()
	hide()
	get_tree().paused = false
	player.reset_after_menu()
	picked.emit()
	Audio.play("upgrade")
