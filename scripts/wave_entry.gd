class_name WaveEntry
extends Resource

@export var enemy : EnemyData
@export var first_wave := 1
@export var last_wave := 0        # 0 = never stops
@export var base_count := 1       # count on first_wave
@export var per_wave := 1.0       # extra enemies each wave after tha

func count_for(n : int) -> int:
	if n < first_wave or (last_wave > 0 and n > last_wave):
		return 0
	return base_count + int(per_wave * (n - first_wave))
