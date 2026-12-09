class_name CrankConfig
extends Resource

@export var combo_window := 5.0      # seconds before the dial starts dropping
@export var decay_interval := 1.0    # seconds per step once it's dropping
@export var overdrive_time := 7.0
@export var overdrive_resume := 7.0  # dial value after Overdrive ends
