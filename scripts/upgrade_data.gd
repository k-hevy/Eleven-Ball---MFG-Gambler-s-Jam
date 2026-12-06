class_name  UpgradeData
extends Resource

enum Stat { MAX_HEARTS, MOVE_FORCE, DASH_COOLDOWN, KNOCKBACK }

@export var title := "" 
@export_multiline var description := ""
@export var stat : Stat
@export var amount := 0.0
