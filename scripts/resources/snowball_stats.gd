class_name SnowballStats
extends Resource
## Data for one kind of throw. The tap throw and (in 1.6) the charged throw
## are two .tres files of this same class. Data only: flight progress lives
## on each Snowball node.

## Flight speed along the ground, in world pixels per second.
@export var speed: float = 280.0
## The ball lands at the cursor, but never closer than this...
@export var min_range: float = 24.0
## ...and never farther than this.
@export var max_range: float = 200.0
## Height of the visual arc at the middle of the flight (pixels, visual only).
@export var arc_peak_height: float = 12.0
## Seconds before the next throw is allowed.
@export var throw_cooldown: float = 0.25
## Scale of the whole snowball (ball, shadow and hit area).
@export var size_scale: float = 1.0
## Damage dealt to whatever it hits.
@export var damage: int = 1
## Tray slots this throw uses.
@export var ammo_cost: int = 1

@export_group("Charge (only used by the charged throw)")
## Seconds the button must be held before charging starts (the player slows
## down and the ball appears). Releasing earlier gives the tap throw.
@export var charge_start_delay: float = 0.25
## Seconds from the start of charging until the indicator is full.
@export var charge_time: float = 0.8
