class_name Health
extends Node
## Hit points for anything that can be damaged. Knows nothing about what
## owns it; the owner listens to the signals and decides what dying means.

signal health_changed(current: int, maximum: int)
signal health_depleted

@export var max_health: int = 3

var current: int


func _ready() -> void:
	current = max_health


func take_damage(amount: int) -> void:
	if current == 0:
		return
	current = maxi(current - amount, 0)
	health_changed.emit(current, max_health)
	if current == 0:
		health_depleted.emit()


## Gives back up to `amount` points, never above the maximum.
func heal(amount: int) -> void:
	if current == 0 or current == max_health:
		return
	current = mini(current + amount, max_health)
	health_changed.emit(current, max_health)


func restore() -> void:
	current = max_health
	health_changed.emit(current, max_health)
