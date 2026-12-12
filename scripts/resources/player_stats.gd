class_name PlayerStats
extends Resource
## Tunable player numbers. Data only: runtime state (current velocity,
## cooldown timers) lives on the Player node, never in this Resource.

@export_group("Movement")
## Top speed in world pixels per second.
@export var max_speed: float = 120.0
## How fast velocity rises toward the input direction (px/s^2).
@export var acceleration: float = 1000.0
## How fast velocity drops to zero when no key is held (px/s^2).
@export var deceleration: float = 1400.0
## Share of max_speed kept while charging a big throw (0.4 = 40% speed).
@export_range(0.0, 1.0, 0.05) var charge_speed_multiplier: float = 0.4

## Speed factor while Snow Fever is active (1.35 = 35% faster).
@export_range(1.0, 2.0, 0.05) var snow_fever_speed_multiplier: float = 1.35

@export_group("Dash")
## Fixed dash length in world pixels (shorter only if a wall is in the way).
@export var dash_distance: float = 80.0
@export var dash_speed: float = 520.0
## Seconds from the start of a dash until the next one is allowed.
@export var dash_cooldown: float = 3.0
