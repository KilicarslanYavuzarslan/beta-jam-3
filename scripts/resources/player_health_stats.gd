class_name PlayerHealthStats
extends Resource
## Tunable numbers for the player's health, invulnerability and death. Data
## only: the current health lives on the player's Health node.

@export_group("Health")
@export var max_health: int = 5

@export_group("Regeneration")
## Seconds without being hit before health starts coming back (0 = never).
@export var regen_delay: float = 5.0
## Seconds between each point regained once it has started.
@export var regen_interval: float = 2.5

@export_group("Invulnerability")
## Seconds after a hit during which the player cannot be hit again.
@export var hit_invulnerable_duration: float = 1.0
## Seconds between the two blink states while invulnerable after a hit.
@export var blink_interval: float = 0.08
@export_range(0.0, 1.0, 0.05) var blink_alpha: float = 0.3
## Turn the dash i-frames on or off.
@export var dash_grants_iframes: bool = true
## Extra invulnerable time after the dash ends.
@export var dash_iframes_after: float = 0.1

@export_group("Death")
## Seconds to fade to black before the level restarts.
@export var death_fade_duration: float = 0.8
## Seconds the "you lost" screen takes to fade in over the black.
@export var lost_screen_fade_duration: float = 0.6
