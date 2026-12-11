class_name UpgradeData
extends Resource

enum Stat { MAX_HEARTS, MOVE_FORCE, DASH_COOLDOWN, KNOCKBACK, COMBO_WINDOW, COMBO_GAIN, OVERDRIVE_TIME, CHARGE_TIME }

@export var icon: Texture2D
@export var title := ""
@export_multiline var description := ""
@export var stat : Stat
@export var amount := 0.0
@export var max_stacks := 0   # 0 = unlimited
