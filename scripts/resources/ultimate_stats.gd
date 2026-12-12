class_name UltimateStats
extends Resource
## Data for the right-click ultimate: a giant snowball that explodes into a
## circle on landing. The flight itself reuses a normal SnowballStats.

## Flight data of the giant ball (speed, arc, size). Damage here is unused:
## the circle deals `aoe_damage`.
@export var ball: SnowballStats
@export var min_range: float = 16.0
@export var max_range: float = 220.0
@export var aoe_radius: float = 68.0
## 2 or more also knocks civilians back (see CivilianStats).
@export var aoe_damage: int = 5
## Safety cap on how many hurtboxes one blast can hit.
@export var max_targets: int = 32
## Physics layers the blast hits: civilian (2) and fighter (4).
@export_flags_2d_physics var target_mask: int = 6
@export var ring_color: Color = Color(0.75, 0.92, 1.0, 0.55)
@export var ring_fade_time: float = 0.35
