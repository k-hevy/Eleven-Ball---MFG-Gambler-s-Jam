class_name StatModifiers
extends Node2D

signal applied(upgrade: UpgradeData, stacks: int)

@onready var player : Player = get_parent() as Player
var _stacks := {}   # UpgradeData -> int


func stacks_of(u: UpgradeData) -> int:
	return _stacks.get(u, 0)


func can_offer(u: UpgradeData) -> bool:
	return u.max_stacks <= 0 or stacks_of(u) < u.max_stacks


func apply(u: UpgradeData) -> void:
	if not can_offer(u):
		return
	_stacks[u] = stacks_of(u) + 1
	match u.stat:
		UpgradeData.Stat.MAX_HEARTS:
			player.health.add_max(int(u.amount))
		UpgradeData.Stat.MOVE_FORCE:
			player.move_force *= u.amount
			player.max_walk_speed *= u.amount
		UpgradeData.Stat.DASH_COOLDOWN:
			player.dash_cooldown *= 1.0 - u.amount
		UpgradeData.Stat.KNOCKBACK:
			player.power_multiplier *= 1.0 + u.amount
		UpgradeData.Stat.COMBO_WINDOW:
			Crank.bonus_combo_window += u.amount
		UpgradeData.Stat.COMBO_GAIN:
			Crank.gain_multiplier *= 1.0 + u.amount
		UpgradeData.Stat.OVERDRIVE_TIME:
			Crank.bonus_overdrive_time += u.amount
		UpgradeData.Stat.CHARGE_TIME:
			player.charge_time *= 1.0 - u.amount
	applied.emit(u, _stacks[u])
