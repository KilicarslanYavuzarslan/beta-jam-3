class_name CivilianStats
extends Resource
## Tunable numbers for a Civilian. Data only: runtime state lives on the
## Civilian node, never in this Resource.

@export_group("Health and hits")
## Tap throws do 1 damage, charged throws 2: two taps or one charged hit down a civilian.
@export var max_health: int = 2
## Seconds a hit civilian is frozen before it runs again.
@export var stun_duration: float = 0.65
## Hits of at least this damage (charged throw, ultimate) also knock back.
@export var heavy_hit_damage_threshold: int = 2
@export var knockback_speed: float = 175.0
@export var knockback_damping: float = 950.0

@export_group("Movement")
@export var wander_speed: float = 36.0
@export var flee_speed: float = 100.0
@export var acceleration: float = 420.0
@export var deceleration: float = 600.0

@export_group("Awareness")
## The player closer than this makes a civilian start fleeing.
@export var sight_range: float = 130.0
## A fleeing civilian calms down once the player is farther than this.
@export var safe_distance: float = 190.0

@export_group("Panic")
## A snowball landing or hitting something closer than this makes a civilian panic.
@export var hearing_range: float = 170.0
## Speed while running away in panic.
@export var panic_speed: float = 115.0
## Seconds of panic before the civilian is gone (it also leaves as soon as it is off screen).
@export var panic_duration: float = 2.5
## Fade-out when a panicking civilian leaves the level in view.
@export var escape_fade_duration: float = 0.5

@export_group("Timers")
@export var idle_duration_min: float = 0.8
@export var idle_duration_max: float = 2.0
@export var wander_duration_min: float = 1.0
@export var wander_duration_max: float = 2.4
