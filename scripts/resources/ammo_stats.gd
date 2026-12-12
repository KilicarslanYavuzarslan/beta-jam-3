class_name AmmoStats
extends Resource
## Tray size and reload time. Data only: the current ammo count lives on
## the PlayerAmmo node.

@export var max_ammo: int = 6
## Seconds a reload takes. Moving and dashing stay allowed meanwhile.
@export var reload_time: float = 1.2
