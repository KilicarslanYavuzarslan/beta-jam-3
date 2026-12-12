class_name CivilianStats
extends Resource
## Tunable numbers for a Civilian. Data only: runtime state lives on the
## Civilian node, never in this Resource.

@export_group("Movement")
@export var wander_speed: float = 36.0
@export var flee_speed: float = 82.0
@export var acceleration: float = 420.0
@export var deceleration: float = 600.0
@export var sight_range: float = 130.0
@export var safe_distance: float = 190.0

@export_group("Timers & Reactions")
@export var idle_duration_min: float = 0.8
@export var idle_duration_max: float = 2.0
@export var wander_duration_min: float = 1.0
@export var wander_duration_max: float = 2.4
@export var stun_duration: float = 0.65
@export var knockback_speed: float = 175.0
@export var knockback_damping: float = 950.0
@export var heavy_hit_damage_threshold: int = 2
@export var down_duration: float = 2.5
