class_name GameFeel
extends Resource
## One place for every "juice" value: hit-stop, camera shake and hit flash
## (M2 2.6). Tweak the .tres, not code.

@export_group("Hit-stop")
## Real-time seconds the game is slowed on a hit.
@export var hit_stop_duration: float = 0.05
## Engine.time_scale during hit-stop (near 0 = frozen).
@export var hit_stop_time_scale: float = 0.05

@export_group("Camera shake")
## Shake size in world pixels (the camera zoom makes it bigger on screen).
@export var shake_strength: float = 2.0
@export var shake_duration: float = 0.18
@export var ultimate_shake_multiplier: float = 2.2

@export_group("Hit flash")
@export var hit_flash_duration: float = 0.14
## Over-bright white so the flash reads even on light colours.
@export var hit_flash_brightness: float = 2.5
