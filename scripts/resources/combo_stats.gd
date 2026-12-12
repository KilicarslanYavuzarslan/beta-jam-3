class_name ComboStats
extends Resource
## Tuning for the combo bar and Snow Fever. Data only: the bar value and
## streak live on ComboManager.

@export_group("Bar")
## How much one hit fills the bar (0..1). 0.2 means five hits fill it (one per snowball picture).
@export_range(0.05, 1.0, 0.01) var bar_per_hit: float = 0.2
## Seconds after the last hit before the bar starts to drain.
@export var bar_decay_delay: float = 3.0
## Seconds a full bar needs to drain to empty.
@export var bar_decay_time: float = 10.0

@export_group("Streak and Snow Fever")
## Consecutive hits needed to start Snow Fever.
@export var fever_streak: int = 5
## Seconds without a hit before the streak resets.
@export var streak_timeout: float = 3.0
@export var fever_duration: float = 6.0
## Seconds added to a running fever per extra hit (never above fever_duration).
@export var fever_hit_bonus: float = 1.0
## Speed factor sent to the music layer during fever (placeholder for M6).
@export var fever_music_speed: float = 1.15
